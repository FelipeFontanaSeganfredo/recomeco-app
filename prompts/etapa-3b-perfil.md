# Tarefa: perfil do usuário e configuração inicial

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Fluxo da arquitetura: telas → providers/controllers → repositórios → Firebase. As telas nunca acessam o Firebase. Arquivos em `domain/` são Dart puro.
- A autenticação já funciona. Leia antes de começar: `lib/core/router/`, `lib/features/auth/`, `lib/features/profile/`, `lib/core/data/firestore_fields.dart`, `firestore.rules` e os testes em `test/`.
- `UserProfile` e `UserProfileMapper` já existem. `toFirestore` não inclui `createdAt` nem `updatedAt`: o repositório precisa preenchê-los.
- As regras exigem `createdAt == request.time` e `updatedAt == request.time` na criação, e `updatedAt == request.time` com `createdAt` inalterado na atualização. Por isso, use sempre `FieldValue.serverTimestamp()`.

## Objetivo

Criar o documento `users/{uid}` no primeiro acesso, exigir a configuração inicial antes de liberar as abas, e permitir ver e editar o perfil.

Esta tarefa não inclui dashboard, registros, recaídas, exclusão de conta nem Gemini.

## Arquivos que podem ser alterados

Alterar:

- `lib/core/router/app_redirect.dart`, `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`
- `lib/features/auth/presentation/auth_providers.dart`
- `lib/features/auth/presentation/login_page.dart`, `register_page.dart`, `forgot_password_page.dart`
- `lib/features/profile/domain/user_profile.dart`
- `lib/features/profile/presentation/profile_page.dart`
- `test/app_navigation_test.dart`, `test/core/router/app_redirect_test.dart`, `test/features/auth/presentation/auth_flow_test.dart`

Criar:

- `lib/core/errors/firestore_failure.dart`
- `lib/core/router/app_session_provider.dart`
- `lib/core/widgets/async_error_listener.dart`
- `lib/core/widgets/form_page_layout.dart`
- `lib/core/widgets/submit_button.dart`
- `lib/core/widgets/session_error_page.dart`
- `lib/features/profile/domain/profile_repository.dart`
- `lib/features/profile/domain/profile_validators.dart`
- `lib/features/profile/data/firestore_profile_repository.dart`
- `lib/features/profile/presentation/profile_providers.dart`
- `lib/features/profile/presentation/profile_controller.dart`
- `lib/features/profile/presentation/profile_form_page.dart`
- `test/helpers/fake_profile_repository.dart`
- `test/helpers/test_app.dart`
- `test/core/errors/firestore_failure_test.dart`
- `test/features/profile/domain/profile_validators_test.dart`
- `test/features/profile/domain/user_profile_test.dart`
- `test/features/profile/presentation/profile_flow_test.dart`

Excluir:

- `lib/features/auth/presentation/auth_form_layout.dart`

Não altere nenhum outro arquivo. Em especial, não toque em `firestore.rules`, `firestore-tests/`, `firebase.json`, `android/`, `web/`, `lib/main.dart`, `lib/app.dart`, `user_profile_mapper.dart`, `CLAUDE.md` nem em `prompts/`. Não adicione dependências.

## Requisitos

### Reorganização dos widgets compartilhados

Separe o conteúdo de `auth_form_layout.dart`, que será excluído:

| Hoje | Destino |
|---|---|
| `AuthFormLayout` | `FormPageLayout` em `core/widgets/form_page_layout.dart` |
| `AuthSubmitButton` | `SubmitButton` em `core/widgets/submit_button.dart` |
| `authErrorMessage` e `listenAuthErrors` | `async_error_listener.dart` |

Em `async_error_listener.dart`, crie:

- `String errorMessageFor(Object error)`: a mensagem de `AppFailure` ou `Não foi possível concluir a operação. Tente novamente.`
- `void listenAsyncErrors(BuildContext context, WidgetRef ref, ProviderListenable<AsyncValue<void>> provider)`: com o mesmo comportamento atual, para qualquer provider

Atualize as telas de login, cadastro, recuperação de senha e perfil.

### `lib/core/errors/firestore_failure.dart`

Dart puro: `AppFailure firestoreFailureFromCode(String code)`.

| Código | Mensagem |
|---|---|
| `permission-denied` | Você não tem permissão para acessar estes dados. |
| `unavailable`, `deadline-exceeded` | Sem conexão com o servidor. Verifique sua internet e tente novamente. |
| qualquer outro | Não foi possível acessar seus dados. Tente novamente. |

### `UserProfile`

Acrescente o getter `bool get isOnboardingComplete`, verdadeiro apenas quando `quitDate`, `cigarettesPerDay`, `cigarettesPerPack` e `pricePerPack` não são nulos.

### `profile_repository.dart`

```dart
abstract class ProfileRepository {
  Stream<UserProfile?> watchProfile(String uid);
  Future<void> ensureProfile(AppUser user);
  Future<void> updateProfile(UserProfile profile);
}
```

Falhas são `AppFailure`. Neste mesmo arquivo, crie a função pura `String defaultDisplayName(AppUser user)`: o `displayName` sem espaços nas pontas, se não estiver vazio; senão, a parte do e-mail antes do `@`; senão, `Usuário`. O resultado tem no máximo 100 caracteres.

### `firestore_profile_repository.dart`

`FirestoreProfileRepository implements ProfileRepository`, recebendo `FirebaseFirestore` no construtor.

- `watchProfile`: observa `users/{uid}`. Documento inexistente vira `null`. Use `UserProfileMapper.fromFirestore`.
- `ensureProfile`: lê o documento. Se ele não existir, grava com `set` o `displayName` de `defaultDisplayName`, o `email` do usuário, e `createdAt` e `updatedAt` com `FieldValue.serverTimestamp()`. Se existir, não faz nada.
- `updateProfile`: usa `update` com o mapa de `UserProfileMapper.toFirestore` e `updatedAt` com `FieldValue.serverTimestamp()`. Não envia `createdAt`.
- Converta `FirebaseException` em `firestoreFailureFromCode(e.code)`, inclusive nos erros do stream. `FormatException` vira `AppFailure` com `Os dados do seu perfil estão inválidos.`

### `profile_providers.dart`

- `profileRepositoryProvider`: `Provider<ProfileRepository>` com `FirestoreProfileRepository(FirebaseFirestore.instance)`.
- `currentProfileProvider`: `StreamProvider<UserProfile?>` com `retry: (retryCount, error) => null`, para o erro aparecer imediatamente. O corpo é uma função `async*` que:
  1. lê o usuário com `ref.watch(authStateProvider.selectAsync(...))` ou `ref.watch(authStateProvider.select((state) => state.value))`, reagindo a mudanças de usuário;
  2. sem usuário, emite `null` e termina;
  3. com usuário, aguarda `ensureProfile` e depois repassa `watchProfile(user.uid)`.

### `app_redirect.dart` e `app_session_provider.dart`

Altere o enum para `{ loading, signedOut, needsOnboarding, ready, profileError }`. Acrescente em `AppRoutes`: `onboarding = '/configuracao'`, `profileEdit = '/perfil/editar'` e `sessionError = '/erro'`.

| Estado | Local atual | Resultado |
|---|---|---|
| `loading` | `/carregando` | `null` |
| `loading` | qualquer outro | `/carregando` |
| `signedOut` | `/login`, `/cadastro`, `/recuperar-senha` | `null` |
| `signedOut` | qualquer outro | `/login` |
| `needsOnboarding` | `/configuracao` | `null` |
| `needsOnboarding` | qualquer outro | `/configuracao` |
| `profileError` | `/erro` | `null` |
| `profileError` | qualquer outro | `/erro` |
| `ready` | `/login`, `/cadastro`, `/recuperar-senha`, `/carregando`, `/configuracao`, `/erro` | `/inicio` |
| `ready` | qualquer outro | `null` |

Mova `appSessionStatusProvider` de `auth_providers.dart` para `app_session_provider.dart`, com esta lógica:

1. Autenticação carregando: `loading`.
2. Erro na autenticação ou sem usuário: `signedOut`.
3. Com usuário, consulte `currentProfileProvider`:
   - carregando, inclusive durante a troca de usuário: `loading`. Use `isLoading` ou `when(skipLoadingOnReload: false, ...)` para nunca aproveitar o perfil do usuário anterior
   - erro: `profileError`
   - `null`: `loading`
   - perfil incompleto: `needsOnboarding`
   - perfil completo: `ready`

`auth_providers.dart` não pode importar a funcionalidade de perfil.

### Rotas

Em `app_router.dart`:

- `/configuracao`: `ProfileFormPage(mode: ProfileFormMode.onboarding)`, fora das abas
- `/erro`: `SessionErrorPage`, fora das abas
- `/perfil/editar`: `ProfileFormPage(mode: ProfileFormMode.edit)`, como sub-rota de `/perfil`

Mantenha o `GoRouter` criado uma única vez.

`SessionErrorPage`: mostra a mensagem do erro de `currentProfileProvider`, um botão "Tentar novamente", que chama `ref.invalidate(currentProfileProvider)`, e um botão "Sair".

### `profile_validators.dart`

Funções puras que devolvem `null` quando o valor é válido, ou a mensagem em português:

- `validateDisplayName(String? value)`: de 1 a 100 caracteres, ignorando espaços nas pontas
- `validateCigarettesPerDay(String? value)`: inteiro de 1 a 200
- `validateCigarettesPerPack(String? value)`: inteiro de 1 a 100
- `double? parsePrice(String? value)`: aceita vírgula ou ponto, como `12,50` e `12.50`; devolve `null` se for inválido
- `validatePrice(String? value)`: maior que 0 e no máximo 1000
- `validateQuitDate(DateTime? value, DateTime today)`: obrigatória, e não pode ser posterior a `today`, comparando apenas a data

### `profile_controller.dart`

`ProfileController extends AsyncNotifier<void>`, exposto por `profileControllerProvider`, com `Future<void> save(UserProfile profile)`, usando `AsyncValue.guard`.

### `ProfileFormPage`

`ConsumerStatefulWidget` com o parâmetro `ProfileFormMode mode` (`onboarding` ou `edit`), usando `FormPageLayout`, `SubmitButton` e `listenAsyncErrors`.

| Campo | Observações |
|---|---|
| Como quer ser chamado | Texto |
| Data em que parou de fumar | Somente leitura; abre `showDatePicker` de 01/01/2000 até hoje; exibida com `MaterialLocalizations.of(context).formatCompactDate`; guardada como `DateTime(ano, mês, dia)` |
| Cigarros por dia | Numérico |
| Cigarros por maço | Numérico; no modo `onboarding`, começa com `20` |
| Preço do maço (R$) | Numérico com decimais; aceita vírgula |

- Preencha os campos uma única vez, em `initState`, a partir de `ref.read(currentProfileProvider).value`, para que atualizações do stream não apaguem o que está sendo digitado.
- Mostre o erro de validação da data abaixo do campo.
- Salve com `copyWith` sobre o perfil atual.
- **Modo `onboarding`:** `AppBar` "Configuração inicial", botão "Começar" e um botão "Sair". Não chame navegação ao salvar: o redirecionamento leva a `/inicio` quando o perfil fica completo.
- **Modo `edit`:** `AppBar` "Editar perfil" e botão "Salvar". Depois de salvar sem erro, volte com `context.pop()`.

### `ProfilePage`

Mostre, usando `currentProfileProvider`: nome, e-mail, data de parada, cigarros por dia, cigarros por maço e preço do maço, no formato `R$ 12,50`, sem usar `intl`. Inclua um botão "Editar perfil", que vai para `/perfil/editar`, e o botão "Sair" já existente.

### Testes

`FakeProfileRepository`, em memória: guarda perfis por `uid`; `watchProfile` entrega o valor atual e depois as mudanças daquele `uid`; `ensureProfile` cria o perfil usando `defaultDisplayName`; aceita uma `AppFailure` configurável; registra as chamadas.

`test/helpers/test_app.dart`: função `pumpTestApp(WidgetTester tester, {...})`, que cria os dois repositórios falsos, aplica os `overrides` e devolve os falsos. Inclua um perfil completo de exemplo para os testes. Atualize os testes existentes para usá-la, sem inicializar o Firebase.

Cubra:

- `appRedirect`: todas as linhas da tabela
- `firestoreFailureFromCode`, `defaultDisplayName`, `isOnboardingComplete` e todos os validadores
- usuário novo vai para Configuração inicial, sem abas, e não acessa as abas até concluir
- formulário inválido não chama `updateProfile`
- concluir a configuração grava os valores, inclusive preço com vírgula, e leva à aba Início
- usuário com perfil completo vai direto para a aba Início
- a aba Perfil mostra os dados, e editar salva e volta
- falha ao salvar mostra a mensagem e permanece no formulário
- falha ao carregar o perfil leva à tela de erro, e "Tentar novamente" recupera quando a falha some
- sair e entrar com outro usuário não mostra os dados do anterior
- os testes existentes de login e navegação continuam cobrindo o mesmo comportamento; o cadastro válido agora leva à Configuração inicial

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Apenas `firestore_profile_repository.dart` e `profile_providers.dart` podem importar `cloud_firestore`, além dos arquivos que já o importam.
- Sem dados fictícios na interface, TODOs ou funcionalidades fora desta especificação.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Sem perfil completo, nenhuma aba é acessível.
- [ ] O `createdAt` nunca é enviado em atualizações, e `updatedAt` sempre usa a hora do servidor.
- [ ] Editar um campo não apaga o que está sendo digitado quando o stream atualiza.
- [ ] `auth_form_layout.dart` foi excluído e nada o referencia.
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

1. Os arquivos criados, alterados e excluídos.
2. O resultado de cada verificação.
3. Qualquer desvio desta especificação e o motivo.
