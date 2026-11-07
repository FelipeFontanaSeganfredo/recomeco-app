# Tarefa: tela de configurações com seletor de aparência

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Fluxo da arquitetura: telas → providers/controllers → repositórios. Arquivos em `domain/` são Dart puro.
- O app já tem temas claro e escuro em `lib/core/theme/`, mas hoje `lib/app.dart` usa sempre `ThemeMode.system`.
- Estilo obrigatório: cores só de `Theme.of(context).colorScheme` e textos só de `Theme.of(context).textTheme`. Pesos só 400, 500 e 600. Nada de altura fixa em contêiner com texto.

Leia antes de começar: `lib/main.dart`, `lib/app.dart`, `lib/core/router/`, `lib/core/widgets/page_content.dart`, `lib/features/profile/presentation/profile_page.dart` e `test/helpers/test_app.dart`.

## Objetivo

Permitir escolher a aparência do app entre Sistema, Claro e Escuro, numa tela de Configurações aberta a partir da aba Perfil. A escolha vale imediatamente, em todas as telas, e continua valendo depois de reabrir o app.

A escolha fica salva no próprio aparelho, sem passar pelo Firestore.

## Arquivos que podem ser alterados

Alterar:

- `pubspec.yaml` e `pubspec.lock`
- `lib/main.dart`, `lib/app.dart`
- `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`
- `lib/features/profile/presentation/profile_page.dart`
- `test/helpers/test_app.dart`

Criar:

- `lib/features/settings/domain/app_theme_preference.dart`
- `lib/features/settings/domain/theme_preference_repository.dart`
- `lib/features/settings/data/shared_preferences_theme_repository.dart`
- `lib/features/settings/presentation/theme_preference_controller.dart`
- `lib/features/settings/presentation/appearance_selector.dart`
- `lib/features/settings/presentation/settings_page.dart`
- `test/helpers/fake_theme_preference_repository.dart`
- `test/features/settings/data/shared_preferences_theme_repository_test.dart`
- `test/features/settings/presentation/settings_flow_test.dart`

Não altere nenhum outro arquivo. Em especial, não toque em `lib/core/theme/`, `firestore.rules`, `firestore-tests/`, `firebase.json`, `android/`, `web/`, `CLAUDE.md` nem `prompts/`.

## Dependência

Adicione somente:

```bash
flutter pub add shared_preferences
```

## Requisitos

### Domínio

`app_theme_preference.dart`: `enum AppThemePreference { system, light, dark }`, em Dart puro.

`theme_preference_repository.dart`:

```dart
abstract class ThemePreferenceRepository {
  AppThemePreference load();
  Future<void> save(AppThemePreference preference);
}
```

### `shared_preferences_theme_repository.dart`

`SharedPreferencesThemeRepository implements ThemePreferenceRepository`, recebendo `SharedPreferences` no construtor.

- Chave: `theme_preference`. Valor: o `name` do enum.
- `load` devolve `AppThemePreference.system` quando a chave não existir ou tiver valor desconhecido.

### `theme_preference_controller.dart`

- `themePreferenceRepositoryProvider`: `Provider<ThemePreferenceRepository>` cujo corpo lança `UnimplementedError`. Ele é sempre substituído em `main.dart` e nos testes.
- `ThemePreferenceController extends Notifier<AppThemePreference>`, exposto por `themePreferenceProvider`:
  - `build()` devolve `repository.load()`.
  - `select(AppThemePreference preference)` atualiza o estado **antes** de salvar, para a tela mudar na hora, e depois chama `save`. Se salvar falhar, mantenha a escolha na sessão atual, sem mostrar erro.

### `main.dart` e `app.dart`

Em `main.dart`, depois de inicializar o Firebase e antes de `runApp`, chame `await SharedPreferences.getInstance()` e substitua o provider no `ProviderScope`:

```dart
runApp(
  ProviderScope(
    overrides: [
      themePreferenceRepositoryProvider.overrideWithValue(
        SharedPreferencesThemeRepository(preferences),
      ),
    ],
    child: const RecomecoApp(),
  ),
);
```

Em `app.dart`, use `ref.watch(themePreferenceProvider)` e converta para `ThemeMode` no `themeMode` do `MaterialApp.router`.

### Rotas

Acrescente `AppRoutes.settings = '/perfil/configuracoes'` e, em `app_router.dart`, a sub-rota `configuracoes` de `/perfil`, com `SettingsPage`. Abra com `context.push`.

### `ProfilePage`

Acrescente em `actions` do `AppBar` um `IconButton` com `Icons.settings_outlined` e `tooltip: 'Configurações'`, que abre a nova tela. Nada mais muda nessa página.

### `SettingsPage`

`AppBar` "Configurações" e, em `PageContent`:

- `Aparência` em `titleMedium`
- `Escolha como o Recomeço aparece neste aparelho.` em `bodyMedium` e `onSurfaceVariant`
- `AppearanceSelector`

Sem outros itens: não crie opções que não funcionem.

### `AppearanceSelector`

Seletor próprio, sem `SegmentedButton`, `Switch` nem pacote externo. É um `ConsumerWidget`.

- **Fundo:** contêiner com `surfaceContainerHigh`, cantos de raio `AppTheme.controlRadius` e `padding` de 4.
- **Opções:** uma `Row` com `IntrinsicHeight`, com 3 opções iguais, usando `Expanded`:

| Opção | Ícone | Preferência |
|---|---|---|
| Sistema | `Icons.brightness_auto_outlined` | `system` |
| Claro | `Icons.light_mode_outlined` | `light` |
| Escuro | `Icons.dark_mode_outlined` | `dark` |

- **Cada opção:** `InkWell` sobre `AnimatedContainer` de 200 ms, com ícone acima do rótulo, rótulo em `labelLarge`, e cantos de raio `AppTheme.controlRadius - 4`, com `padding` vertical de 12.
- **Selecionada:** fundo `primary`, ícone e rótulo em `onPrimary`.
- **Não selecionada:** fundo transparente, ícone e rótulo em `onSurfaceVariant`.
- **Texto:** o rótulo pode quebrar linha se a fonte estiver aumentada, e é centralizado.
- **Acessibilidade:** cada opção tem `Semantics` com `button: true`, `selected`, e `label` com o nome da opção; use `ExcludeSemantics` nos filhos visuais.

### Testes

`FakeThemePreferenceRepository`, em memória: aceita um valor inicial, registra o que foi salvo e permite configurar `save` para falhar.

Em `pumpTestApp`, acrescente o parâmetro opcional `AppThemePreference themePreference = AppThemePreference.system`, a substituição do provider e o repositório falso em `TestRepositories`.

Teste do repositório, com `SharedPreferences.setMockInitialValues`:

- sem valor salvo, devolve `system`
- valor desconhecido devolve `system`
- salvar e carregar de novo devolve a mesma preferência, para as três opções

Teste do fluxo:

- a aba Perfil tem o botão de configurações, que abre a tela
- as três opções aparecem, e a preferência atual está marcada como selecionada
- escolher Escuro muda o `MaterialApp` para `ThemeMode.dark` e salva `dark`; escolher Claro muda para `ThemeMode.light` e salva `light`
- começar com a preferência `dark` já abre o app com `ThemeMode.dark`
- falha ao salvar mantém a escolha na sessão, sem exceção
- com tela de 320×640 e `textScaler: TextScaler.linear(1.5)`, a tela não gera overflow, confirmado com `tester.takeException()` igual a `null`

Os testes existentes devem continuar passando sem perder o que verificam.

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Apenas `shared_preferences_theme_repository.dart` e `main.dart` podem importar `shared_preferences`, além do teste do repositório.
- Sem dados fictícios, TODOs ou funcionalidades fora desta especificação.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] A aparência muda imediatamente em todas as telas.
- [ ] A escolha continua valendo depois de reiniciar o app.
- [ ] Sem preferência salva, o app segue o tema do sistema, como hoje.
- [ ] Apenas os arquivos listados foram criados ou alterados.

## Verificações esperadas

Rode, a partir de `recomeco/`, nesta ordem:

```bash
dart format lib test
flutter analyze
flutter test --timeout 60s
flutter build web --debug
```

Use sempre `--timeout 60s`. Se um teste travar ou o comando passar de 5 minutos sem terminar, interrompa o comando, não insista, e relate qual teste travou.

`flutter analyze` deve terminar sem nenhum problema, e os testes e o build devem passar.

## Ao terminar

Informe:

1. Os arquivos criados e alterados.
2. O resultado de cada verificação.
3. Qualquer desvio desta especificação e o motivo.
