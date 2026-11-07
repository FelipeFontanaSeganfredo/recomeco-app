# Tarefa: CRUD do registro diário de consumo

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Fluxo da arquitetura: telas → providers/controllers → repositórios → Firebase. As telas nunca acessam o Firebase. Arquivos em `domain/` são Dart puro.
- Autenticação e perfil já funcionam. Use `lib/features/profile/` como referência de estilo: repositório, providers, controller e formulário.
- Leia antes de começar: `lib/features/consumption/`, `lib/features/profile/data/firestore_profile_repository.dart`, `lib/features/profile/presentation/profile_form_page.dart`, `lib/core/router/`, `lib/core/widgets/`, `lib/core/errors/`, `firestore.rules` e `test/helpers/`.
- `DailyLog` e `DailyLogMapper` já existem. O documento fica em `users/{uid}/dailyLogs/{yyyy-MM-dd}`, e o campo `date` é igual ao id. `toFirestore` não inclui `createdAt` nem `updatedAt`, e omite campos nulos.

## Objetivo

Permitir criar, listar, editar e excluir registros diários de cigarros fumados. Este é o CRUD principal exigido no trabalho.

Esta tarefa não inclui recaídas, sugestão de registrar recaída, dashboard, gráficos nem conquistas.

## Arquivos que podem ser alterados

Alterar:

- `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`
- `lib/features/consumption/domain/daily_log.dart`
- `lib/features/consumption/presentation/consumption_page.dart`
- `test/helpers/test_app.dart`

Criar:

- `lib/features/consumption/domain/daily_log_repository.dart`
- `lib/features/consumption/domain/daily_log_validators.dart`
- `lib/features/consumption/data/firestore_daily_log_repository.dart`
- `lib/features/consumption/presentation/daily_log_providers.dart`
- `lib/features/consumption/presentation/daily_log_controller.dart`
- `lib/features/consumption/presentation/daily_log_form_page.dart`
- `test/helpers/fake_daily_log_repository.dart`
- `test/features/consumption/domain/daily_log_validators_test.dart`
- `test/features/consumption/presentation/consumption_flow_test.dart`

Você também pode acrescentar testes a `test/features/consumption/domain/daily_log_test.dart`.

Não altere nenhum outro arquivo. Em especial, não toque em `firestore.rules`, `firestore-tests/`, `firebase.json`, `android/`, `web/`, `lib/main.dart`, `daily_log_mapper.dart`, `CLAUDE.md` nem em `prompts/`. Não adicione dependências.

## Requisitos

### `DailyLog`

Acrescente `static DateTime dateFromKey(String key)`, que devolve a data local (`DateTime(ano, mês, dia)`) a partir do texto `yyyy-MM-dd`, sem depender de fuso horário.

### `daily_log_repository.dart`

```dart
abstract class DailyLogRepository {
  Stream<List<DailyLog>> watchLogs(String uid);
  Future<void> createLog(String uid, DailyLog log);
  Future<void> updateLog(String uid, DailyLog log);
  Future<void> deleteLog(String uid, String date);
}
```

Falhas são `AppFailure`.

### `firestore_daily_log_repository.dart`

`FirestoreDailyLogRepository implements DailyLogRepository`, recebendo `FirebaseFirestore` no construtor.

- `watchLogs`: observa `users/{uid}/dailyLogs` ordenado por `date`, do mais recente para o mais antigo.
- `createLog`: `set` no documento de id `log.date`, com o mapa de `DailyLogMapper.toFirestore`, e `createdAt` e `updatedAt` com `FieldValue.serverTimestamp()`.
- `updateLog`: `update` com o mapa de `toFirestore` e `updatedAt` com `FieldValue.serverTimestamp()`. Não envie `createdAt`.
- **Importante em `updateLog`:** `toFirestore` omite campos nulos, então o `update` manteria o valor antigo. Quando `cravingLevel` ou `note` forem nulos, envie `FieldValue.delete()` nesse campo para removê-lo do documento.
- `deleteLog`: exclui o documento.
- Converta `FirebaseException` em `firestoreFailureFromCode(e.code)`, inclusive nos erros do stream. `FormatException` vira `AppFailure` com `Os dados dos seus registros estão inválidos.`

### `daily_log_validators.dart`

Funções puras que devolvem `null` quando o valor é válido, ou a mensagem em português:

- `validateCigarettesSmoked(String? value)`: obrigatório, inteiro de 0 a 200
- `validateLogNote(String? value)`: opcional, no máximo 500 caracteres, ignorando espaços nas pontas
- `validateLogDate(DateTime? value, DateTime today, Iterable<String> existingDates)`: obrigatória; não pode ser posterior a `today`, comparando apenas a data; e a chave da data não pode estar em `existingDates`, com a mensagem `Já existe um registro nesta data. Abra-o na lista para editar.`

### `daily_log_providers.dart`

- `dailyLogRepositoryProvider`: `Provider<DailyLogRepository>` com `FirestoreDailyLogRepository(FirebaseFirestore.instance)`.
- `dailyLogsProvider`: `StreamProvider<List<DailyLog>>` com `retry: (retryCount, error) => null`. Observe o `uid` com `ref.watch(authStateProvider.select((state) => state.value?.uid))`. Sem usuário, emita lista vazia.

### `daily_log_controller.dart`

`DailyLogController extends AsyncNotifier<void>`, exposto por `dailyLogControllerProvider`, com `create(DailyLog)`, `save(DailyLog)` e `delete(String date)`, usando `AsyncValue.guard`. O `uid` vem de `authStateProvider`. Sem usuário, lance `AppFailure` com `Sua sessão expirou. Entre novamente.`

### Rotas

Acrescente em `AppRoutes`:

- `consumptionNew = '/registros/novo'`
- `static String consumptionEdit(String date) => '/registros/$date'`

Em `app_router.dart`, adicione como sub-rotas de `/registros`, nesta ordem, com `novo` antes do parâmetro:

- `novo`: `DailyLogFormPage()`
- `:date`: `DailyLogFormPage(date: state.pathParameters['date'])`

Abra as duas com `context.push`.

### `ConsumptionPage`

`ConsumerWidget` com `AppBar` "Registros" e `FloatingActionButton.extended` "Registrar", usando `dailyLogsProvider`:

| Estado | Conteúdo |
|---|---|
| Carregando | `CircularProgressIndicator` centralizado |
| Erro | Mensagem de `errorMessageFor` e botão "Tentar novamente", que invalida `dailyLogsProvider` |
| Vazio | `Nenhum registro ainda. Toque em Registrar para começar.` |
| Com dados | `ListView` com um `ListTile` para cada registro |

Em cada `ListTile`:

- Título: a data, com `MaterialLocalizations.of(context).formatCompactDate(DailyLog.dateFromKey(log.date))`
- Subtítulo: `1 cigarro` ou `N cigarros`, seguido de `Vontade: N/5` e da observação, quando houver
- Toque: abre a edição

Deixe espaço no fim da lista para o botão flutuante não cobrir o último item.

### `DailyLogFormPage`

`ConsumerStatefulWidget` com o parâmetro opcional `String? date`, usando `FormPageLayout`, `SubmitButton` e `listenAsyncErrors`. Sem `date`, é criação; com `date`, é edição.

| Campo | Observações |
|---|---|
| Data | Na criação, somente leitura; abre `showDatePicker` de 01/01/2000 até hoje e começa com a data de hoje. Na edição, apenas exibida, sem poder ser alterada |
| Cigarros fumados | Numérico, usando `FilteringTextInputFormatter.digitsOnly` |
| Vontade de fumar | `DropdownButtonFormField<int?>` com as opções "Não informar" (`null`) e de 1 a 5 |
| Observação | Texto de várias linhas, opcional |

- `AppBar`: "Novo registro" na criação, "Editar registro" na edição.
- Preencha os campos uma única vez, em `initState`, a partir de `ref.read(dailyLogsProvider).value`.
- Na edição, se o registro não existir mais, mostre `Registro não encontrado.` e um botão "Voltar".
- Valide a data com `validateLogDate`, passando as datas já registradas, somente na criação. Mostre o erro abaixo do campo.
- Monte o registro com o construtor de `DailyLog`, e não com `copyWith`, para permitir limpar os campos opcionais. Observação vazia vira `null`, e a observação é salva sem espaços nas pontas.
- Botão "Salvar". Depois de salvar sem erro, volte com `context.pop()`.
- Na edição, inclua um botão "Excluir registro". Ele abre um `AlertDialog` de confirmação ("Excluir registro?", com "Cancelar" e "Excluir"). Depois de excluir sem erro, volte com `context.pop()`.
- Enquanto o controller estiver carregando, desative os botões.

### Testes

`FakeDailyLogRepository`, em memória: guarda registros por `uid`; `watchLogs` entrega a lista atual, do mais recente para o mais antigo, e depois as mudanças; aceita uma `AppFailure` configurável; registra as chamadas.

Em `test_app.dart`, acrescente o repositório falso ao `pumpTestApp`, aos `overrides` e ao `TestRepositories`, com um parâmetro opcional de registros iniciais. Os testes existentes não podem depender do Firebase.

Cubra:

- `validateCigarettesSmoked`, `validateLogNote` e `validateLogDate`, inclusive data futura e data repetida
- `DailyLog.dateFromKey`
- lista vazia mostra a mensagem
- a lista mostra os registros, do mais recente para o mais antigo, com singular e plural corretos
- falha ao carregar mostra a mensagem, e "Tentar novamente" recupera
- formulário inválido não chama `createLog`
- criar registro grava os valores e volta para a lista com o novo item
- criar em data já registrada é rejeitado
- editar altera os valores e volta para a lista
- limpar vontade e observação na edição grava `null` nesses campos
- excluir pede confirmação; "Cancelar" não exclui, e "Excluir" remove o item
- falha ao salvar mostra a mensagem e permanece no formulário
- com outro usuário, os registros do anterior não aparecem

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Apenas `firestore_daily_log_repository.dart` e `daily_log_providers.dart` podem importar `cloud_firestore` nesta funcionalidade, além do que já o importa.
- Sem dados fictícios na interface, TODOs ou funcionalidades fora desta especificação.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Criar, listar, editar e excluir funcionam pela interface.
- [ ] Limpar um campo opcional na edição o remove do documento.
- [ ] Nenhuma tela ou controller acessa o Firebase diretamente.
- [ ] Apenas os arquivos listados foram criados, alterados ou excluídos.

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
