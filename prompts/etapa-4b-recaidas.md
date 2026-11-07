# Tarefa: CRUD de recaídas e sugestão a partir do registro diário

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Fluxo da arquitetura: telas → providers/controllers → repositórios → Firebase. As telas nunca acessam o Firebase. Arquivos em `domain/` são Dart puro.
- O registro diário já funciona. Siga `lib/features/consumption/` como modelo para repositório, providers, controller, lista e formulário.
- `Relapse` e `RelapseMapper` já existem. O documento fica em `users/{uid}/relapses/{id}`. `toFirestore` não inclui `createdAt` nem `updatedAt`, e omite campos nulos.
- As regras em `firestore.rules` exigem `cigarettesSmoked` de 1 a 200, `trigger` com até 100 caracteres, `note` com até 500, `createdAt` e `updatedAt` com a hora do servidor na criação, e `createdAt` inalterado na atualização.
- Regra de negócio já decidida: somente uma recaída registrada explicitamente zera a contagem de dias sem fumar. Um registro diário com consumo não zera; o app apenas sugere registrar uma recaída.

Leia antes de começar: `lib/features/consumption/`, `lib/features/relapses/`, `lib/features/profile/data/firestore_profile_repository.dart`, `lib/core/router/`, `lib/core/widgets/`, `lib/core/errors/` e `test/helpers/`.

## Objetivo

1. Centralizar o tratamento de erros do Firestore.
2. Criar, listar, editar e excluir recaídas, em uma segunda aba interna de Registros.
3. Sugerir o registro de uma recaída depois de salvar um registro diário com consumo.

Esta tarefa não inclui dashboard, cálculo de dias sem fumar, gráficos nem conquistas.

## Arquivos que podem ser alterados

Alterar:

- `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`
- `lib/features/consumption/presentation/consumption_page.dart`
- `lib/features/consumption/presentation/daily_log_form_page.dart`
- `lib/features/consumption/data/firestore_daily_log_repository.dart`
- `lib/features/profile/data/firestore_profile_repository.dart`
- `test/helpers/test_app.dart`
- `test/features/consumption/presentation/consumption_flow_test.dart`

Criar:

- `lib/core/data/firestore_guard.dart`
- `lib/features/consumption/presentation/daily_logs_tab.dart`
- `lib/features/relapses/domain/relapse_repository.dart`
- `lib/features/relapses/domain/relapse_validators.dart`
- `lib/features/relapses/domain/relapse_suggestion.dart`
- `lib/features/relapses/data/firestore_relapse_repository.dart`
- `lib/features/relapses/presentation/relapse_providers.dart`
- `lib/features/relapses/presentation/relapse_controller.dart`
- `lib/features/relapses/presentation/relapses_tab.dart`
- `lib/features/relapses/presentation/relapse_form_page.dart`
- `test/helpers/fake_relapse_repository.dart`
- `test/core/data/firestore_guard_test.dart`
- `test/features/relapses/domain/relapse_validators_test.dart`
- `test/features/relapses/domain/relapse_suggestion_test.dart`
- `test/features/relapses/presentation/relapses_flow_test.dart`

Não altere nenhum outro arquivo. Em especial, não toque em `firestore.rules`, `firestore-tests/`, `firebase.json`, `android/`, `web/`, `lib/main.dart`, nos conversores existentes, em `CLAUDE.md` nem em `prompts/`. Não adicione dependências.

## Requisitos

### `lib/core/data/firestore_guard.dart`

```dart
Future<T> guardFirestore<T>(
  Future<T> Function() action, {
  required String invalidDataMessage,
});

Stream<T> guardFirestoreStream<T>(
  Stream<T> source, {
  required String invalidDataMessage,
});
```

Ambas convertem `FirebaseException` em `firestoreFailureFromCode(e.code)` e `FormatException` em `AppFailure(invalidDataMessage)`.

**Atenção:** implemente `guardFirestoreStream` com `await for` dentro de `try`. Não use `yield*`: erros repassados por `yield*` não são capturados pelo `try` e chegariam à tela sem conversão.

Use essas funções em `FirestoreProfileRepository`, `FirestoreDailyLogRepository` e no novo repositório, removendo os `try` repetidos, sem mudar o comportamento nem as mensagens. Remova também o comentário sobre `yield*` que existe em `firestore_daily_log_repository.dart`.

### `relapse_repository.dart`

```dart
abstract class RelapseRepository {
  Stream<List<Relapse>> watchRelapses(String uid);
  Future<void> createRelapse(String uid, Relapse relapse);
  Future<void> updateRelapse(String uid, Relapse relapse);
  Future<void> deleteRelapse(String uid, String id);
}
```

### `firestore_relapse_repository.dart`

`FirestoreRelapseRepository implements RelapseRepository`, recebendo `FirebaseFirestore` no construtor. Mensagem de dados inválidos: `Os dados das suas recaídas estão inválidos.`

- `watchRelapses`: `users/{uid}/relapses`, ordenado por `occurredAt`, do mais recente para o mais antigo.
- `createRelapse`: `add` com `toFirestore`, e `createdAt` e `updatedAt` com `FieldValue.serverTimestamp()`. O `id` do modelo é ignorado na criação.
- `updateRelapse`: `update` com `toFirestore` e `updatedAt` com `FieldValue.serverTimestamp()`, sem `createdAt`. Quando `trigger` ou `note` forem nulos, envie `FieldValue.delete()` nesse campo.
- `deleteRelapse`: exclui o documento.

### `relapse_validators.dart`

Funções puras:

- `validateRelapseCigarettes(String? value)`: obrigatório, inteiro de 1 a 200
- `validateRelapseTrigger(String? value)`: opcional, até 100 caracteres, ignorando espaços nas pontas
- `validateRelapseNote(String? value)`: opcional, até 500 caracteres, ignorando espaços nas pontas
- `validateRelapseDate(DateTime? value, DateTime today, DateTime? quitDate)`: obrigatória; não pode ser posterior a `today` nem anterior a `quitDate`, comparando apenas a data. Mensagem para o segundo caso: `A recaída não pode ser anterior à data em que você parou de fumar.`

### `relapse_suggestion.dart`

Função pura:

```dart
bool shouldSuggestRelapse({
  required String logDate,
  required int cigarettesSmoked,
  required DateTime? quitDate,
  required Iterable<Relapse> relapses,
});
```

Devolve `true` somente quando:

- `cigarettesSmoked` é maior que 0;
- `quitDate` não é nulo, e a data do registro é **estritamente posterior** a `quitDate`, comparando apenas a data;
- nenhuma recaída existente cai na mesma data do registro.

Use `DailyLog.dateFromKey` para interpretar `logDate`.

### Providers e controller

Sigam `daily_log_providers.dart` e `daily_log_controller.dart`:

- `relapseRepositoryProvider`
- `relapsesProvider`: `StreamProvider<List<Relapse>>`, com `retry: (retryCount, error) => null`, reagindo ao `uid`
- `RelapseController`, exposto por `relapseControllerProvider`, com `create`, `save` e `delete(String id)`, e a mesma mensagem de sessão expirada

### Rotas

Acrescente em `AppRoutes`:

- `relapseNew = '/registros/recaidas/nova'`
- `static String relapseEdit(String id) => '/registros/recaidas/$id'`
- `static String relapseNewFromLog({required String date, required int cigarettes})`, que devolve `/registros/recaidas/nova?data=<date>&cigarros=<cigarettes>`

Em `app_router.dart`, adicione como sub-rotas de `/registros`, **antes** de `:date`, nesta ordem:

- `recaidas/nova`: `RelapseFormPage`, lendo `data` e `cigarros` de `state.uri.queryParameters`
- `recaidas/:id`: `RelapseFormPage(id: state.pathParameters['id'])`

### Aba Registros

Mova a lista atual de `ConsumptionPage` para `DailyLogsTab`, em `daily_logs_tab.dart`, sem mudar textos nem comportamento.

`ConsumptionPage` passa a ser um `DefaultTabController` de 2 abas, com `AppBar` "Registros", `TabBar` com "Diário" e "Recaídas", e `TabBarView` com `DailyLogsTab` e `RelapsesTab`.

Cada aba é um `Scaffold` próprio com seu `FloatingActionButton.extended`, usando `heroTag` diferentes:

- `DailyLogsTab`: "Registrar"
- `RelapsesTab`: "Registrar recaída"

### `RelapsesTab`

Mesmos estados de `DailyLogsTab`. Texto do estado vazio: `Nenhuma recaída registrada.`

Em cada `ListTile`:

- Título: a data, com `formatCompactDate`
- Subtítulo: `1 cigarro` ou `N cigarros`, seguido de `Gatilho: X` e da observação, quando houver, separados por ` · `
- Toque: abre a edição

### `RelapseFormPage`

Siga `DailyLogFormPage`. Parâmetros opcionais: `String? id`, `String? initialDate` e `String? initialCigarettes`.

| Campo | Observações |
|---|---|
| Data | Somente leitura; abre `showDatePicker` de `quitDate` (ou 01/01/2000, se nulo) até hoje; guardada como `DateTime(ano, mês, dia)`. Pode ser alterada também na edição |
| Cigarros fumados | Numérico |
| O que motivou (opcional) | Texto |
| Observação | Várias linhas, opcional |

- `AppBar`: "Nova recaída" ou "Editar recaída".
- `quitDate` vem de `ref.read(currentProfileProvider).value?.quitDate`.
- Na criação, use `initialDate` e `initialCigarettes` quando vierem válidos; ignore valores inválidos sem erro. Sem `initialDate`, comece com a data de hoje.
- Na edição, se a recaída não existir mais, mostre `Recaída não encontrada.` e um botão "Voltar".
- Monte a recaída com o construtor de `Relapse`, e não com `copyWith`. Textos vazios viram `null`, e os textos são salvos sem espaços nas pontas.
- Botão "Salvar" e, na edição, "Excluir recaída", com `AlertDialog` de confirmação ("Excluir recaída?", com "Cancelar" e "Excluir"). Volte com `context.pop()` depois de sucesso.
- Depois de criar a recaída a partir de uma sugestão, ela deve aparecer na aba Recaídas.

### Sugestão em `DailyLogFormPage`

Depois de salvar sem erro, antes de voltar para a lista, decida se deve sugerir:

- na criação, sempre verifique;
- na edição, verifique somente se o valor anterior de cigarros era 0.

Para verificar, leia as recaídas com `await ref.read(relapsesProvider.future)` e `quitDate` de `currentProfileProvider`, e chame `shouldSuggestRelapse`. Se a leitura das recaídas falhar, não mostre erro: apenas volte para a lista.

Quando for o caso, mostre um `AlertDialog`, em tom acolhedor:

- Título: `Registrar como recaída?`
- Texto: `Registrar um dia com cigarros não zera sua contagem. Se você considera este dia uma recaída, pode registrá-lo agora.`
- Botões: `Agora não`, que apenas volta para a lista, e `Registrar recaída`, que substitui o formulário por `AppRoutes.relapseNewFromLog(...)` com `context.pushReplacement`

Confira `mounted` depois de cada `await`. O registro diário já está salvo nos dois casos.

### Testes

`FakeRelapseRepository`: em memória, igual ao de registros diários; `createRelapse` gera um `id` quando estiver vazio, e `watchRelapses` ordena do mais recente para o mais antigo.

Em `test_app.dart`, acrescente o repositório falso ao `pumpTestApp`, aos `overrides` e ao `TestRepositories`, com parâmetro de recaídas iniciais.

Ajuste `consumption_flow_test.dart` somente no necessário para o novo layout e para a sugestão: um teste que salve um registro com consumo depois da data de parada precisa responder ao diálogo.

Cubra:

- `guardFirestore` e `guardFirestoreStream`: `FirebaseException` vira a mensagem de `firestoreFailureFromCode`; `FormatException` vira `invalidDataMessage`; e o stream entrega os valores anteriores ao erro. Crie as exceções com `FirebaseException(plugin: 'firestore', code: 'permission-denied')`, sem inicializar o Firebase
- os validadores, inclusive data futura e data anterior à parada
- `shouldSuggestRelapse`: sem consumo, data igual à de parada, data anterior, data posterior, `quitDate` nulo e recaída já existente na data
- lista de recaídas vazia, com dados e com falha ao carregar
- criar, editar, limpar campos opcionais e excluir recaída, com "Cancelar" e "Excluir"
- formulário inválido não chama `createRelapse`
- registro com consumo depois da data de parada mostra a sugestão; "Agora não" volta para a lista sem criar recaída
- "Registrar recaída" abre o formulário preenchido, e salvar cria a recaída
- registro com 0 cigarros, ou com recaída já existente na data, não mostra a sugestão
- editar um registro que já tinha consumo não mostra a sugestão
- registrar consumo não altera `quitDate` nem cria recaída automaticamente
- com outro usuário, as recaídas do anterior não aparecem

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Apenas os repositórios, os arquivos de providers e `firestore_guard.dart` podem importar `cloud_firestore`, além dos conversores que já o importam.
- Sem dados fictícios na interface, TODOs ou funcionalidades fora desta especificação.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Criar, listar, editar e excluir recaídas funcionam pela interface.
- [ ] Salvar um registro diário nunca cria uma recaída sem a confirmação do usuário.
- [ ] Os três repositórios usam `firestore_guard.dart`, e os erros de stream chegam convertidos.
- [ ] A aba Diário mantém o comportamento anterior.
- [ ] Apenas os arquivos listados foram criados ou alterados.

## Verificações esperadas

Rode, a partir de `recomeco/`, nesta ordem:

```bash
dart format lib test
flutter analyze
flutter test
flutter build web --debug
```

`flutter analyze` deve terminar sem nenhum problema, e os testes e o build devem passar.

## Ao terminar

Informe:

1. Os arquivos criados e alterados.
2. O resultado de cada verificação.
3. Qualquer desvio desta especificação e o motivo.
