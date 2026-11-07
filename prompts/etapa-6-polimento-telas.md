# Tarefa: aplicar a identidade visual "Amanhecer" às telas

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- A identidade visual já está pronta em `lib/core/theme/app_colors.dart` e `lib/core/theme/app_theme.dart`: cores, fontes Fraunces e Inter, cartões, botões, campos e navegação. O logotipo está em `assets/images/brand_mark.png`.
- A direção é quente e humana, nada clínica: fala do que a pessoa está construindo, sem cobrança e sem tom de alerta.
- As telas nunca acessam o Firebase, e esta tarefa não muda dados, regras de negócio nem navegação.

Leia antes de começar: os dois arquivos de tema, `lib/core/widgets/`, `lib/features/auth/presentation/`, `lib/features/dashboard/presentation/`, `lib/features/consumption/presentation/`, `lib/features/relapses/presentation/`, `lib/features/profile/presentation/`, `lib/features/assistant/presentation/` e os testes em `test/`.

## Objetivo

Trocar a aparência genérica das telas, usando somente o tema existente e componentes compartilhados.

## Arquivos que podem ser alterados

Criar:

- `lib/core/widgets/brand_mark.dart`
- `lib/core/widgets/empty_state.dart`
- `lib/core/widgets/error_state.dart`
- `lib/core/widgets/page_content.dart`
- `lib/features/dashboard/presentation/week_progress_chart.dart`
- `test/core/widgets/shared_widgets_test.dart`
- `test/features/dashboard/presentation/dashboard_layout_test.dart`

Alterar:

- `lib/core/widgets/loading_page.dart`, `placeholder_page.dart`, `session_error_page.dart`, `app_shell.dart`
- `lib/features/auth/presentation/login_page.dart`, `register_page.dart`, `forgot_password_page.dart`
- `lib/features/dashboard/presentation/dashboard_page.dart`
- `lib/features/consumption/presentation/daily_logs_tab.dart`
- `lib/features/relapses/presentation/relapses_tab.dart`
- `lib/features/profile/presentation/profile_page.dart`, `profile_form_page.dart`
- `test/helpers/test_app.dart` (somente para aceitar um relógio mutável)
- os testes existentes de widget, somente quando quebrarem por causa de textos ou tipos de botão definidos aqui, mantendo o que cada um verifica

Não altere nenhum outro arquivo. Em especial, não toque em `lib/core/theme/`, `pubspec.yaml`, `assets/`, `tool/`, `android/`, `web/`, repositórios, conversores, `domain/`, providers, controllers, rotas, `firestore.rules`, `CLAUDE.md` nem `prompts/`. Não adicione dependências.

## Regras de estilo

- **Cores:** sempre de `Theme.of(context).colorScheme`. Nenhum `Color(0x...)` ou `Colors.*` nas telas, exceto `Colors.transparent`.
- **Texto:** sempre de `Theme.of(context).textTheme`. Use `copyWith` só para cor.
- **Pesos:** só 400, 500 e 600. Remova qualquer `FontWeight.w700`, porque esse peso não está no app.
- **Cantos e botões:** não redefina o que o tema já define. Remova sobrescritas.
- **Tamanhos:** nada de altura fixa em contêiner com texto. O layout precisa aguentar fonte do sistema aumentada.
- **Largura:** formulários com no máximo 420, páginas com no máximo 720.
- **Cor de recaída:** nunca use `colorScheme.error` para falar de recaídas ou consumo.

## Requisitos

### Componentes compartilhados

- `BrandMark({double size = 96})`: `Image.asset('assets/images/brand_mark.png', width: size, height: size)`, com `semanticLabel: 'Recomeço'`.
- `PageContent({required Widget child, double maxWidth = 720})`: `SingleChildScrollView` com `padding` horizontal de 20 e vertical de 16, conteúdo centralizado e limitado a `maxWidth`.
- `EmptyState({required IconData icon, required String message})`: conteúdo centralizado, ícone de tamanho 48 em `onSurfaceVariant`, e a mensagem em `bodyLarge` e `onSurfaceVariant`, centralizada.
- `ErrorState({required String message, required VoidCallback onRetry})`: ícone `Icons.cloud_off_outlined`, a mensagem, e `OutlinedButton` "Tentar novamente".

Substitua pelos novos componentes os estados de erro e vazios repetidos em `DashboardPage`, `DailyLogsTab` e `RelapsesTab`. **Mantenha os textos atuais dos estados vazios.**

### Carregamento, provisório e erro de sessão

- `LoadingPage`: `BrandMark` acima do `CircularProgressIndicator`, centralizados.
- `PlaceholderPage`: `AppBar` com o título e `EmptyState` com `Icons.hourglass_empty` e o texto atual.
- `SessionErrorPage`: use `ErrorState` e mantenha "Sair", como `TextButton`, abaixo dele.

### Login, cadastro e recuperação

- **Login:** no topo, `BrandMark`, "Recomeço" em `displaySmall` e, abaixo, `Cada dia é um novo começo.` em `bodyLarge` e `onSurfaceVariant`.
- "Entrar" e os demais botões principais ocupam a largura toda, sem mudar textos nem comportamento.

### Dashboard

`AppBar` continua com "Início".

**Saudação:** `Bom dia, <nome>`, `Boa tarde, <nome>` ou `Boa noite, <nome>`, em `headlineSmall`. Use `ref.watch(clockProvider)()`. Bom dia vai de 5h a 11h59, boa tarde de 12h a 17h59, e boa noite no restante.

**Cartão de destaque**, com `Card` e `color: colorScheme.primary`, texto centralizado:

- O número em `displayLarge`, na cor `onPrimary`.
- Rótulo em `titleLarge`, `onPrimary`: `1 dia de recomeço` ou `N dias de recomeço`. Com 0 dias: `Hoje é um novo começo`, e nesse caso não mostre o número 0 grande.
- `Desde <data>` em `bodyMedium`, `onPrimary`.

**Cartões de métricas:** continue com a lógica de duas colunas e empilhamento. Rótulo em `labelLarge` e `onSurfaceVariant`, valor em `headlineSmall`. Rótulos: `Cigarros evitados` e `Economia`.

**Recaídas:** mantenha a regra atual, como uma linha simples de `bodyMedium` e `onSurfaceVariant`, sem `Card`.

**Últimos 7 dias:** `Card` com o título em `titleMedium` e `WeekProgressChart`.

`WeekProgressChart({required List<DayProgress> days, required int cigarettesPerDay})` usa barras verticais, uma coluna para cada dia, com `Expanded`, e nada de pacote externo. Cada coluna tem, de cima para baixo:

1. O valor em `labelMedium`, ou `—` quando `cigarettes` for nulo.
2. A área da barra, com altura total de 72. A altura da barra é `72 × (cigarros / cigarettesPerDay)`, limitada a 72 e com mínimo de 4. Dia nulo não tem barra, apenas uma marca de 4 de altura na cor `surfaceContainerHighest`.
3. A inicial do dia da semana em `labelSmall`: D, S, T, Q, Q, S, S, de domingo a sábado.

A barra de hoje, a última da lista, usa `primary`. As outras usam `tertiary`. Cantos de raio 4.

Cada coluna tem `Semantics` com `label` como `05/03: 5 cigarros`, `05/03: 1 cigarro` ou `05/03: sem registro`, usando `formatCompactDate`, e `ExcludeSemantics` nos filhos.

**Nota final:** `Dias sem registro contam como dias sem cigarros.` em `bodySmall` e `onSurfaceVariant`.

**Virada do dia:** `DashboardPage` passa a ser `ConsumerStatefulWidget`, cria um `AppLifecycleListener` em `initState`, descartado em `dispose`, e no `onResume` chama `ref.invalidate(progressSummaryProvider)`. Assim, ao voltar ao app no dia seguinte, a contagem é atualizada.

### Listas de registros e recaídas

Em cada item, acrescente como `leading` um `CircleAvatar` com `backgroundColor: colorScheme.secondaryContainer`, mostrando a quantidade de cigarros em `labelLarge` e `onSecondaryContainer`, e como `trailing` um `Icons.chevron_right` em `onSurfaceVariant`. Separe os itens com `Divider`, sem `Card`. Mantenha títulos e subtítulos.

Ícones dos estados vazios: `Icons.edit_note` em Diário e `Icons.spa_outlined` em Recaídas.

### Perfil

- **Cabeçalho:** `CircleAvatar` de raio 40 com a inicial do nome em maiúscula, `displaySmall` e cores de `primaryContainer`, e abaixo o nome em `headlineSmall` e o e-mail em `bodyMedium` e `onSurfaceVariant`, centralizados.
- **Dados:** um `Card` com uma linha para cada dado, com ícone, rótulo em `bodyMedium` e `onSurfaceVariant`, e valor em `titleSmall` alinhado à direita, separadas por `Divider`. Ícones: `Icons.event_available_outlined` para data de parada, `Icons.smoke_free` para cigarros por dia, `Icons.inventory_2_outlined` para cigarros por maço e `Icons.payments_outlined` para preço do maço. Nome e e-mail não se repetem aqui.
- **Botões:** "Editar perfil" passa a ser `FilledButton.icon`, e "Sair" passa a ser `OutlinedButton`, ambos com a largura toda.

### Configuração inicial

No modo `onboarding` de `ProfileFormPage`, acima do formulário:

- `BrandMark` de tamanho 72
- `Vamos preparar o seu recomeço` em `headlineSmall`
- `Com estes dados, calculamos seu progresso e sua economia. Você pode alterá-los depois no perfil.` em `bodyMedium` e `onSurfaceVariant`

Mantenha o `AppBar`. O modo `edit` não muda.

### Testes

Em `test_app.dart`, acrescente o parâmetro opcional `DateTime Function()? clock`, com prioridade sobre `now`.

Em `shared_widgets_test.dart`, cubra `BrandMark`, `EmptyState`, `ErrorState` (chamando `onRetry`) e `PageContent`.

Em `dashboard_layout_test.dart`, cubra:

- as três saudações, pelos limites 4h59, 5h, 11h59, 12h, 17h59 e 18h
- `1 dia de recomeço`, `N dias de recomeço` e `Hoje é um novo começo`, sem o número 0 grande
- `WeekProgressChart`: valores, `—`, iniciais corretas e rótulos de `Semantics`, no singular e no plural
- voltar ao app em outro dia atualiza a contagem: mude o relógio e chame `tester.binding.handleAppLifecycleStateChanged`, passando por `AppLifecycleState.paused` e depois `AppLifecycleState.resumed`
- **sem estouro de layout:** com tela de 320×640 (`tester.view.physicalSize`, restaurando no `addTearDown`) e `MediaQuery` com `textScaler: TextScaler.linear(1.5)`, as telas de Início e Perfil não geram exceção de overflow, confirmado com `tester.takeException()` igual a `null`

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Sem dados fictícios, TODOs ou funcionalidades fora desta especificação.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Uma busca por `Color(0x` e por `FontWeight.w700` em `lib/features` e `lib/core/widgets` não encontra nada.
- [ ] O comportamento de navegação, formulários e dados continua igual.
- [ ] O app funciona em tema claro e escuro, sem cor fixa.
- [ ] Apenas os arquivos permitidos foram criados ou alterados.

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
2. Os testes existentes que precisaram mudar e o motivo.
3. O resultado de cada verificação.
4. Qualquer desvio desta especificação e o motivo.
