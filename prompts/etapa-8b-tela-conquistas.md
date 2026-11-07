# Tarefa: aba de conquistas com medalhas desenhadas

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- A lógica já está pronta em `lib/features/achievements/`:
  - `achievementCatalog`, `achievementById` e as classes `Achievement`, `AchievementProgress`, `AchievementTier`, `AchievementCategory` e `AchievementSymbol`
  - os providers `achievementProgressProvider`, `achievementInputsProvider` e `unlockedAchievementsProvider`
  - `achievementSyncProvider`, com `sync()`, `clearCelebrations()` e o estado com as conquistas desbloqueadas nesta sessão
- As cores das medalhas já estão no tema, em `lib/core/theme/badge_palette.dart`. Use `BadgePalette.of(context)` e **não crie outras cores**.
- Estilo obrigatório: cores só do `colorScheme` ou da `BadgePalette`, textos só do `textTheme`, pesos só 400, 500 e 600, e nada de altura fixa em contêiner com texto.
- Use `PageContent`, `ErrorState`, `formatCurrency` e `listenAsyncErrors` quando couberem.

Leia antes de começar: `lib/features/achievements/`, `lib/core/theme/`, `lib/core/router/`, `lib/core/widgets/`, `lib/core/formatting/currency_format.dart` e `test/helpers/test_app.dart`.

## Objetivo

Criar a aba **Conquistas**, entre Início e Registros, com medalhas desenhadas por código. Também ligar a sincronização automática e mostrar um aviso quando uma conquista for desbloqueada.

## Arquivos que podem ser alterados

Alterar:

- `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`
- `lib/core/widgets/app_shell.dart`
- os testes existentes, **somente** onde a nova aba mudar posições ou rótulos da barra de navegação, mantendo o que verificam

Criar:

- `lib/features/achievements/presentation/badge_emblem.dart`
- `lib/features/achievements/presentation/achievement_formatting.dart`
- `lib/features/achievements/presentation/achievement_tile.dart`
- `lib/features/achievements/presentation/achievement_details_sheet.dart`
- `lib/features/achievements/presentation/achievements_page.dart`
- `lib/features/achievements/presentation/achievement_celebration_listener.dart`
- `test/features/achievements/presentation/badge_emblem_test.dart`
- `test/features/achievements/presentation/achievement_formatting_test.dart`
- `test/features/achievements/presentation/achievements_flow_test.dart`

Não altere nenhum outro arquivo. Em especial, não toque em `lib/core/theme/`, na lógica de `domain/` e `data/`, nos providers e no controller das conquistas, em `firestore.rules`, `pubspec.yaml`, `CLAUDE.md` nem `prompts/`. Não adicione dependências nem imagens.

## Requisitos

### Navegação

- Acrescente `AppRoutes.achievements = '/conquistas'`.
- Em `app_router.dart`, crie um ramo para a nova rota entre Início e Registros, com `AchievementsPage`.
- Em `AppShell`, acrescente a aba "Conquistas", com o ícone `Icons.emoji_events_outlined`, na mesma posição.

### `achievement_formatting.dart`

Funções puras:

- `BadgeColors badgeColorsFor(AchievementTier tier, BadgePalette palette)`
- `IconData iconFor(AchievementSymbol symbol)`, usando:

| Símbolo | Ícone | Símbolo | Ícone |
|---|---|---|---|
| sunrise | `Icons.wb_twilight` | phone | `Icons.smartphone` |
| breeze | `Icons.air` | suitcase | `Icons.luggage_outlined` |
| sun | `Icons.wb_sunny_outlined` | passport | `Icons.flight_takeoff` |
| sparkle | `Icons.auto_awesome` | smokeFree | `Icons.smoke_free` |
| moon | `Icons.nightlight_round` | mountain | `Icons.landscape_outlined` |
| leaf | `Icons.eco_outlined` | book | `Icons.menu_book_outlined` |
| cloud | `Icons.cloud_outlined` | calendar | `Icons.calendar_month_outlined` |
| orbit | `Icons.public` | shield | `Icons.shield_outlined` |
| coin | `Icons.savings_outlined` | chat | `Icons.forum_outlined` |
| pizza | `Icons.local_pizza_outlined` | phoenix | `Icons.local_fire_department_outlined` |
| ticket | `Icons.confirmation_number_outlined` | | |
| headphones | `Icons.headphones` | | |
| beach | `Icons.beach_access_outlined` | | |

- `String progressLabel(AchievementProgress progress)`:
  - **Economia:** `R$ 32 de R$ 50`, com separador de milhar, como `R$ 1.250 de R$ 2.500`, e sem centavos.
  - **Outras categorias:** `5 de 7 dias`. Use o singular quando o alvo for 1, como `0 de 1 dia`, `0 de 1 dia registrado` e `0 de 1 conversa`. O singular de `dias registrados` é `dia registrado`, de `cigarros` é `cigarro`, e de `conversas` é `conversa`.
- `String categoryTitle(AchievementCategory category)`:

| Categoria | Título |
|---|---|
| time | Dias de recomeço |
| money | Economia |
| avoided | Cigarros evitados |
| consistency | Constância |
| support | Apoio |
| comeback | Recomeço |

- `String tierLabel(AchievementTier tier)`: Bronze, Prata, Ouro, Lendária e Especial.

### `BadgeEmblem`

`BadgeEmblem({required Achievement achievement, required bool unlocked, double size = 72})`. Um `Stack` de tamanho `size × size`, com estas camadas:

1. **Fundo:** `CustomPaint` com um `CustomPainter` próprio que desenha:
   - 12 raios em volta, com `strokeCap: StrokeCap.round`, na cor `ring`, indo de 70% a 96% do raio total, com espessura de 6% do tamanho;
   - um disco central na cor `disc`, com 62% do raio total;
   - um contorno do disco na cor `ring`, com espessura de 4% do tamanho;
   - nos níveis `legendary` e `special`, um segundo círculo fino, em `ring`, com 99% do raio, como uma aura.
2. **Ícone:** centralizado, com `iconFor`, na cor `foreground` e com 38% do tamanho.
3. **Cadeado:** quando bloqueada, um pequeno `Icons.lock` no canto inferior direito, com 26% do tamanho, sobre um círculo `surface`.

Regras:

- Bloqueada usa `palette.locked`. Desbloqueada usa `badgeColorsFor(tier)`.
- `shouldRepaint` compara as cores e o nível.
- `Semantics(label: ...)`, com `ExcludeSemantics` nos filhos: `Medalha Sete Sóis, conquistada` ou `Medalha Sete Sóis, bloqueada`.

### `AchievementTile`

Tile com `InkWell` e `BadgeEmblem` acima do nome, em `titleSmall`, centralizado, até 2 linhas, com reticências. Abaixo do nome:

- **Desbloqueada:** `Conquistada em <data>` em `bodySmall` e `onSurfaceVariant`, usando `formatCompactDate`, ou `Conquistada` quando a data for nula.
- **Bloqueada:** `progressLabel` em `bodySmall` e uma `LinearProgressIndicator` com `fraction`.

Toque: abre `showAchievementDetails(context, progress)`.

### `AchievementDetailsSheet`

`showAchievementDetails` abre um `showModalBottomSheet` com:

- `BadgeEmblem` de tamanho 120
- o nome em `headlineSmall`
- o nível, com `tierLabel`, em `labelLarge` e `onSurfaceVariant`
- a descrição em `bodyLarge`
- o mesmo status do tile, com a barra de progresso quando bloqueada

Use `SafeArea` e rolagem para fonte aumentada.

### `AchievementsPage`

`ConsumerWidget` com `AppBar` "Conquistas", usando `achievementProgressProvider`.

| Estado | Conteúdo |
|---|---|
| Carregando | `CircularProgressIndicator` centralizado |
| Erro | `ErrorState`, invalidando `unlockedAchievementsProvider` |
| Com dados | `CustomScrollView` com largura máxima de 720 |

Com dados, de cima para baixo:

1. **Resumo:** `Card` com `X de 25 conquistas` em `titleMedium`, usando o total real do catálogo, e uma `LinearProgressIndicator`.
2. **Seções:** uma seção por categoria, na ordem do catálogo, com o título de `categoryTitle` em `titleMedium`, e uma `SliverGrid` dos tiles. O número de colunas é `max(2, largura ~/ 140)`, e cada tile tem altura natural. Se a grade exigir altura fixa, use `mainAxisExtent` calculado a partir do `textScaler`, para não cortar texto.
3. **Ordem dentro de cada seção:** a do catálogo. Desbloqueadas e bloqueadas ficam misturadas, para mostrar a progressão.

### Sincronização e comemoração

`AchievementCelebrationListener`: um `ConsumerStatefulWidget` que envolve o conteúdo de `AppShell`.

- Em `initState`, chame `sync()` depois do primeiro quadro.
- Em `build`, use `ref.listen` em `achievementInputsProvider` e `unlockedAchievementsProvider`; a cada mudança, chame `sync()`.
- Também com `ref.listen`, observe `achievementSyncProvider`. Quando a lista deixar de estar vazia, mostre um `SnackBar` e chame `clearCelebrations()`:
  - uma conquista: `Conquista desbloqueada: <nome>`
  - várias: `<N> novas conquistas desbloqueadas`
  - em ambos os casos, com a ação "Ver", que leva a `AppRoutes.achievements` com `context.go`.

Use essa ação de navegação, e não `push`, porque a aba fica no `StatefulShellRoute`.

### Testes

Use `pumpTestApp` e `FakeAchievementRepository`.

- `achievement_formatting_test.dart`: `progressLabel` para cada categoria, inclusive singular e milhar, além de `categoryTitle`, `tierLabel` e cobertura de todos os símbolos em `iconFor`.
- `badge_emblem_test.dart`: desenha sem erros os cinco níveis, bloqueados e desbloqueados; mostra o cadeado só quando bloqueada; e tem os rótulos de `Semantics`.
- `achievements_flow_test.dart`:
  - a barra mostra Conquistas entre Início e Registros, e a aba abre a página
  - com um perfil cuja parada foi há 10 dias, o resumo mostra o total certo e os tiles de `Primeiro Amanhecer`, `Brisa Nova` e `Sete Sóis` aparecem como conquistados
  - uma conquista bloqueada mostra `progressLabel`
  - tocar num tile abre os detalhes com a descrição
  - ao abrir o app, a sincronização grava as conquistas ganhas e mostra `<N> novas conquistas desbloqueadas`; "Ver" abre a aba
  - abrir de novo, com as conquistas já gravadas, não mostra aviso nem grava outra vez
  - erro ao carregar mostra a mensagem, e "Tentar novamente" recupera
  - com tela de 320×640 e `textScaler: TextScaler.linear(1.5)`, a aba e os detalhes não geram overflow, confirmado com `tester.takeException()` igual a `null`

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Sem imagens, pacotes de gráficos ou animações complexas.
- Os testes não usam o Firestore real.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] A aba Conquistas aparece entre Início e Registros.
- [ ] As medalhas são desenhadas por código, com cor por nível, e as bloqueadas aparecem apagadas e com cadeado.
- [ ] As conquistas ganhas são gravadas automaticamente, com um único aviso.
- [ ] Nenhuma cor fora do `colorScheme` e da `BadgePalette`.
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
2. Os testes existentes que precisaram mudar e o motivo.
3. O resultado de cada verificação.
4. Qualquer desvio desta especificação e o motivo.
