# Tarefa: fundação do app Recomeço (tema, navegação e estrutura)

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Hoje `lib/main.dart` inicializa o Firebase e ainda mostra o contador do template do Flutter.
- Versões: Flutter 3.47.6 e Dart 3.13.5.
- Arquitetura por funcionalidade: `lib/core/` para o que é compartilhado e `lib/features/<funcionalidade>/{data,domain,presentation}`. Nesta tarefa, só `presentation` será criada.

## Objetivo

Trocar o template pela estrutura de navegação do app: tema, rotas e quatro abas com páginas provisórias. Esta tarefa não inclui nenhuma funcionalidade real.

## Arquivos que podem ser alterados

Alterar:

- `pubspec.yaml` e `pubspec.lock`
- `lib/main.dart`
- `android/app/src/main/AndroidManifest.xml` (somente `android:label`)
- `web/index.html` (somente título e descrição)
- `web/manifest.json` (somente `name`, `short_name`, `description`, `theme_color` e `background_color`)

Criar:

- `lib/app.dart`
- `lib/core/theme/app_theme.dart`
- `lib/core/router/app_routes.dart`
- `lib/core/router/app_router.dart`
- `lib/core/widgets/app_shell.dart`
- `lib/core/widgets/placeholder_page.dart`
- `lib/features/dashboard/presentation/dashboard_page.dart`
- `lib/features/consumption/presentation/consumption_page.dart`
- `lib/features/assistant/presentation/assistant_page.dart`
- `lib/features/profile/presentation/profile_page.dart`
- `test/app_navigation_test.dart`

Excluir:

- `test/widget_test.dart`

Não altere nenhum outro arquivo. Em especial, não toque em `lib/firebase_options.dart`, `firebase.json`, `android/app/google-services.json`, nos arquivos Gradle, em `CLAUDE.md` nem em `prompts/`.

## Requisitos

### Dependências

Adicione somente estas três:

```bash
flutter pub add flutter_riverpod go_router
flutter pub add flutter_localizations --sdk=flutter
```

Não adicione nenhuma outra dependência nem atualize o Flutter.

### `lib/main.dart`

- Mantenha `WidgetsFlutterBinding.ensureInitialized()` e `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
- Depois, chame `runApp(const ProviderScope(child: RecomecoApp()))`.
- Remova todo o código do contador, incluindo `MyApp` e `MyHomePage`.

### `lib/app.dart`

Crie `RecomecoApp`, um `ConsumerWidget` que retorna `MaterialApp.router` com:

- `title: 'Recomeço'` e `debugShowCheckedModeBanner: false`
- `routerConfig` lido de `appRouterProvider`
- tema claro e escuro vindos de `AppTheme`, com `themeMode: ThemeMode.system`
- `locale: Locale('pt', 'BR')`, `supportedLocales: [Locale('pt', 'BR')]` e os delegates `GlobalMaterialLocalizations`, `GlobalWidgetsLocalizations` e `GlobalCupertinoLocalizations`

`RecomecoApp` não pode importar nem usar Firebase.

### `lib/core/theme/app_theme.dart`

Crie a classe `AppTheme` com `static ThemeData get light` e `static ThemeData get dark`, usando `ColorScheme.fromSeed` com a cor `Color(0xFF2E7D6B)` e Material 3.

### Rotas

Em `app_routes.dart`, crie a classe `AppRoutes` com constantes para os caminhos:

- `dashboard = '/inicio'`
- `consumption = '/registros'`
- `assistant = '/assistente'`
- `profile = '/perfil'`

Em `app_router.dart`:

- Crie `final appRouterProvider = Provider<GoRouter>(...)`, sem geração de código.
- Chame `ref.onDispose(router.dispose)`.
- A rota inicial é `AppRoutes.dashboard`.
- Use `StatefulShellRoute.indexedStack` com um ramo para cada rota, de modo que cada aba mantenha seu estado.
- Não implemente redirecionamento por login. Isso virá em outra etapa.

### `lib/core/widgets/app_shell.dart`

Crie `AppShell`, que recebe `StatefulNavigationShell` e mostra um `Scaffold` com o `navigationShell` no corpo e um `NavigationBar` com as abas abaixo, nesta ordem:

| Rótulo | Ícone |
|---|---|
| Início | `Icons.home_outlined` |
| Registros | `Icons.edit_note` |
| Assistente | `Icons.chat_bubble_outline` |
| Perfil | `Icons.person_outline` |

Ao tocar em uma aba, chame `navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex)`.

### Páginas provisórias

`PlaceholderPage` recebe `title` e mostra um `Scaffold` com `AppBar(title: Text(title))` e, centralizado, o texto `Esta área será implementada em breve.`

Crie quatro páginas `StatelessWidget`, cada uma retornando `PlaceholderPage`:

| Classe | Título |
|---|---|
| `DashboardPage` | Início |
| `ConsumptionPage` | Registros |
| `AssistantPage` | Assistente |
| `ProfilePage` | Perfil |

Não invente números, listas, conquistas, mensagens ou qualquer dado de exemplo.

### Nome do app

- `android:label="Recomeço"`
- `web/index.html`: `<title>Recomeço</title>`, `apple-mobile-web-app-title` igual a `Recomeço` e descrição `Apoio para quem deseja parar de fumar.`
- `web/manifest.json`: `name` e `short_name` iguais a `Recomeço`, a mesma descrição, e `theme_color` e `background_color` iguais a `#2E7D6B`
- `pubspec.yaml`: `description` igual a `Apoio para quem deseja parar de fumar.`

### Teste: `test/app_navigation_test.dart`

Monte o app com `ProviderScope(child: RecomecoApp())`, sem inicializar o Firebase, e verifique:

1. O app abre na aba Início, com o `AppBar` mostrando `Início`.
2. Tocar em cada aba mostra o título correspondente no `AppBar`.

Os rótulos da barra e os títulos têm o mesmo texto. Por isso, restrinja as buscas:

- `find.descendant(of: find.byType(NavigationBar), matching: find.text(...))` para tocar nas abas
- `find.descendant(of: find.byType(AppBar), matching: find.text(...))` para conferir os títulos

Use `pumpAndSettle` depois de cada toque.

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Sem lógica de negócio, acesso ao Firebase nas telas, dados fictícios ou TODOs.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] O app abre em `/inicio` com as quatro abas e seus títulos.
- [ ] Trocar de aba funciona e o texto provisório é o único conteúdo das páginas.
- [ ] O Firebase continua sendo inicializado em `main.dart`, e `RecomecoApp` não o referencia.
- [ ] Apenas os arquivos listados foram alterados, criados ou excluídos.
- [ ] Nenhuma referência a `MyApp`, `MyHomePage` ou ao contador permanece.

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
