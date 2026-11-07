# Tarefa: autenticação com e-mail/senha e Google

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Já existem: inicialização do Firebase em `lib/main.dart`, `RecomecoApp` em `lib/app.dart`, Riverpod sem geração de código, `go_router` com quatro abas em `lib/core/router/app_router.dart`, e páginas provisórias em `lib/features/`.
- Fluxo da arquitetura: telas → providers/controllers → repositórios → Firebase.
- As telas nunca acessam o Firebase. Arquivos em `domain/` são Dart puro, sem Flutter nem Firebase.
- Leia os arquivos existentes em `lib/core/router/` e `test/app_navigation_test.dart` antes de começar.

## Objetivo

Implementar cadastro, login, login com Google, recuperação de senha, saída e o redirecionamento conforme o estado de login.

Esta tarefa **não** inclui criação de perfil no Firestore, tela de configuração inicial nem edição de perfil. Isso virá em outra etapa.

## Arquivos que podem ser alterados

Alterar:

- `pubspec.yaml` e `pubspec.lock`
- `lib/core/router/app_routes.dart`
- `lib/core/router/app_router.dart`
- `lib/features/profile/presentation/profile_page.dart`
- `test/app_navigation_test.dart`

Criar:

- `lib/core/errors/app_failure.dart`
- `lib/core/router/app_redirect.dart`
- `lib/core/widgets/loading_page.dart`
- `lib/features/auth/domain/app_user.dart`
- `lib/features/auth/domain/auth_repository.dart`
- `lib/features/auth/domain/auth_validators.dart`
- `lib/features/auth/data/auth_failure_mapper.dart`
- `lib/features/auth/data/firebase_auth_repository.dart`
- `lib/features/auth/presentation/auth_providers.dart`
- `lib/features/auth/presentation/auth_controller.dart`
- `lib/features/auth/presentation/auth_form_layout.dart`
- `lib/features/auth/presentation/login_page.dart`
- `lib/features/auth/presentation/register_page.dart`
- `lib/features/auth/presentation/forgot_password_page.dart`
- `test/helpers/fake_auth_repository.dart`
- `test/core/router/app_redirect_test.dart`
- `test/features/auth/domain/auth_validators_test.dart`
- `test/features/auth/data/auth_failure_mapper_test.dart`
- `test/features/auth/presentation/auth_flow_test.dart`

Não altere nenhum outro arquivo. Em especial, não toque em `lib/main.dart`, `lib/app.dart`, `lib/firebase_options.dart`, `firestore.rules`, `firestore-tests/`, `firebase.json`, `android/`, `web/`, `CLAUDE.md`, `prompts/` nem nos modelos e conversores em `domain/` e `data/` de outras funcionalidades.

## Dependência

Adicione somente:

```bash
flutter pub add firebase_auth
```

Não adicione `google_sign_in`: o login com Google usa o próprio `firebase_auth`.

## Requisitos

### `lib/core/errors/app_failure.dart`

`class AppFailure implements Exception` com o campo `final String message` e `toString()` devolvendo a mensagem. Dart puro.

### Domínio de autenticação

`AppUser`: classe imutável com `String uid`, `String? email` e `String? displayName`, além de `==` e `hashCode`.

`AuthRepository`: classe abstrata com:

```dart
Stream<AppUser?> authStateChanges();
Future<void> signInWithEmail({required String email, required String password});
Future<void> registerWithEmail({required String email, required String password});
Future<void> signInWithGoogle();
Future<void> sendPasswordReset({required String email});
Future<void> signOut();
```

Falhas são lançadas como `AppFailure`.

`auth_validators.dart`: funções puras que devolvem `null` quando o valor é válido, ou a mensagem de erro em português:

- `validateEmail(String? value)`: obrigatório, com `@` e domínio com ponto, ignorando espaços nas pontas
- `validatePassword(String? value)`: obrigatório, no mínimo 6 caracteres
- `validatePasswordConfirmation(String? value, String password)`: precisa ser igual à senha

### `auth_failure_mapper.dart`

Sem importar Firebase, para ser testável:

- `AppFailure authFailureFromCode(String code)`
- `bool isCancelledAuthCode(String code)`

| Códigos | Mensagem |
|---|---|
| `invalid-email` | E-mail inválido. |
| `invalid-credential`, `user-not-found`, `wrong-password` | E-mail ou senha incorretos. |
| `user-disabled` | Esta conta foi desativada. |
| `email-already-in-use` | Já existe uma conta com este e-mail. |
| `weak-password` | A senha é muito fraca. Use pelo menos 6 caracteres. |
| `account-exists-with-different-credential` | Este e-mail já está cadastrado com outra forma de login. |
| `operation-not-allowed` | Esta forma de login não está disponível no momento. |
| `network-request-failed` | Sem conexão. Verifique sua internet e tente novamente. |
| `too-many-requests` | Muitas tentativas. Aguarde um pouco e tente novamente. |
| `popup-blocked` | O navegador bloqueou a janela de login. Permita pop-ups e tente novamente. |
| qualquer outro | Não foi possível concluir a operação. Tente novamente. |

`isCancelledAuthCode` devolve `true` para `canceled`, `web-context-canceled`, `popup-closed-by-user` e `cancelled-popup-request`.

### `firebase_auth_repository.dart`

`FirebaseAuthRepository implements AuthRepository`, recebendo `FirebaseAuth` no construtor.

- Remova espaços das pontas do e-mail antes de enviar.
- Converta `FirebaseAuthException` com `authFailureFromCode(e.code)`.
- `signInWithGoogle`: use `GoogleAuthProvider()`, chamando `signInWithPopup` quando `kIsWeb` e `signInWithProvider` nas demais plataformas.
- Se o código for de cancelamento, `signInWithGoogle` termina normalmente, sem lançar erro.
- `sendPasswordReset`: trate `user-not-found` como sucesso, para não revelar quais e-mails têm conta.

### `auth_providers.dart`

- `authRepositoryProvider`: `Provider<AuthRepository>` com `FirebaseAuthRepository(FirebaseAuth.instance)`.
- `authStateProvider`: `StreamProvider<AppUser?>` a partir de `authStateChanges()`.
- `appSessionStatusProvider`: `Provider<AppSessionStatus>` derivado de `authStateProvider`. Carregando vira `loading`; dado nulo ou erro vira `signedOut`; usuário presente vira `signedIn`.

### `auth_controller.dart`

`AuthController extends AsyncNotifier<void>`, exposto por `authControllerProvider`, com um método para cada operação do repositório. Cada método coloca o estado em carregando e usa `AsyncValue.guard`.

### Redirecionamento

Em `app_redirect.dart`, Dart puro, sem importar Flutter nem `go_router`:

- `enum AppSessionStatus { loading, signedOut, signedIn }`
- `String? appRedirect({required AppSessionStatus status, required String location})`

| Estado | Local atual | Resultado |
|---|---|---|
| `loading` | `/carregando` | `null` |
| `loading` | qualquer outro | `/carregando` |
| `signedOut` | `/login`, `/cadastro`, `/recuperar-senha` | `null` |
| `signedOut` | qualquer outro | `/login` |
| `signedIn` | `/login`, `/cadastro`, `/recuperar-senha`, `/carregando` | `/inicio` |
| `signedIn` | qualquer outro | `null` |

Use constantes de `AppRoutes`, acrescentando `loading = '/carregando'`, `login = '/login'`, `register = '/cadastro'` e `forgotPassword = '/recuperar-senha'`. `app_redirect.dart` pode importar `app_routes.dart`.

Em `app_router.dart`:

- A `initialLocation` passa a ser `AppRoutes.loading`.
- Crie um `ValueNotifier<int>`, usado como `refreshListenable`, e incremente-o com `ref.listen(appSessionStatusProvider, ...)`.
- Em `redirect`, leia o estado com `ref.read(appSessionStatusProvider)` e chame `appRedirect` com `state.matchedLocation`.
- Use `ref.read` e `ref.listen`, nunca `ref.watch`: o `GoRouter` não pode ser recriado.
- Descarte o `ValueNotifier` e o roteador em `ref.onDispose`.
- As rotas de login, cadastro, recuperação e carregamento ficam fora do `StatefulShellRoute`, sem barra de abas.

`LoadingPage`: `Scaffold` com `CircularProgressIndicator` centralizado.

### Telas

Textos em português do Brasil. Use `AuthFormLayout` em todas as telas de formulário: `Scaffold` com `AppBar` opcional, conteúdo em `SingleChildScrollView`, centralizado e com largura máxima de 420, para funcionar bem na Web.

Use `Form`, `TextFormField` e os validadores. Durante o carregamento do `authControllerProvider`, desative os botões e mostre um indicador no botão principal. Em caso de erro, mostre `AppFailure.message` em `SnackBar`, usando `ref.listen`. Erros que não sejam `AppFailure` mostram a mensagem genérica. Descarte os controllers no `dispose`.

| Tela | Conteúdo |
|---|---|
| **Login** | Título "Recomeço", campos E-mail e Senha (oculta), botões "Entrar" e "Continuar com Google", e links "Esqueci minha senha" e "Criar conta" |
| **Cadastro** | `AppBar` "Criar conta", campos E-mail, Senha e Confirmar senha, botão "Criar conta" e link "Já tenho conta" |
| **Recuperar senha** | `AppBar` "Recuperar senha", campo E-mail e botão "Enviar link" |

Depois do envio na recuperação de senha, sem erro, mostre na própria tela: `Se houver uma conta com este e-mail, enviamos um link para redefinir a senha.`

Não use imagem nem pacote para o botão do Google; use `Icons.login`.

### `ProfilePage`

Troque o conteúdo provisório por um `ConsumerWidget` com `AppBar` "Perfil", o e-mail do usuário atual e um botão "Sair" que chama o controller. Trate erros como nas outras telas.

### Testes

`test/helpers/fake_auth_repository.dart`: `FakeAuthRepository implements AuthRepository`, em memória.

- Aceita um usuário inicial e permite configurar uma `AppFailure` a ser lançada.
- Registra as chamadas recebidas.
- `authStateChanges()` entrega primeiro o usuário atual e depois as mudanças, usando um `StreamController.broadcast`.

Nos testes de widget, monte o app com `ProviderScope(overrides: [authRepositoryProvider.overrideWithValue(fake)], child: const RecomecoApp())`, sem inicializar o Firebase.

Cubra:

- `appRedirect`: todas as linhas da tabela
- validadores: valores válidos e inválidos
- `authFailureFromCode`: cada código e o caso genérico; `isCancelledAuthCode`
- navegação: mantenha o teste das abas em `test/app_navigation_test.dart`, agora com um usuário logado
- sem usuário, o app abre em Login, e nenhuma aba aparece
- formulário inválido no login não chama o repositório
- login válido leva à aba Início
- falha no login mostra a mensagem em `SnackBar` e permanece na tela
- "Continuar com Google" chama o repositório
- cadastro com senhas diferentes é rejeitado, e cadastro válido leva à aba Início
- recuperação de senha mostra a mensagem de confirmação
- "Sair" na aba Perfil volta para Login

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Nenhuma tela ou controller importa `firebase_auth`. Apenas `firebase_auth_repository.dart` e `auth_providers.dart` podem importar.
- Nenhuma senha em logs.
- Sem dados fictícios, TODOs ou funcionalidades fora desta especificação.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Sem login, nenhuma rota das abas é acessível.
- [ ] Com login, as telas de login e cadastro redirecionam para `/inicio`.
- [ ] Cancelar o login com Google não mostra erro.
- [ ] O `GoRouter` é criado uma única vez.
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
