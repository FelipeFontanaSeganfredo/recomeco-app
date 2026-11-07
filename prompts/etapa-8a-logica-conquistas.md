# Tarefa: lógica das conquistas

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Fluxo da arquitetura: telas → providers/controllers → repositórios → Firebase. Arquivos em `domain/` são Dart puro, sem Flutter nem Firebase.
- Já existem `UnlockedAchievement` e `UnlockedAchievementMapper` em `lib/features/achievements/`, além de `guardFirestore` e `guardFirestoreStream` em `lib/core/data/firestore_guard.dart`.
- Documento no Firestore: `users/{uid}/achievements/{achievementId}`, com apenas `unlockedAt`. As regras permitem criar só com `unlockedAt` igual à hora do servidor, e não permitem editar.
- Fontes de dados já prontas:
  - `progressSummaryProvider`, com `daysWithoutSmoking`, `cigarettesAvoided`, `moneySaved` e `relapseCount`
  - `dailyLogsProvider`, com os registros diários
  - `conversationsProvider`, com as conversas e o campo `messageCount`

Leia antes de começar: `lib/features/achievements/`, `lib/features/relapses/` (como modelo de repositório e providers), `lib/features/dashboard/`, `lib/features/consumption/presentation/daily_log_providers.dart`, `lib/features/assistant/presentation/assistant_providers.dart`, `firestore.rules` e `test/helpers/`.

## Objetivo

Criar o catálogo de conquistas, as regras de desbloqueio, a gravação no Firestore e a sincronização automática. Esta tarefa **não** inclui telas nem navegação: isso vem na próxima etapa.

## Arquivos que podem ser alterados

Alterar somente `test/helpers/test_app.dart`, para acrescentar o repositório falso ao `pumpTestApp`, aos `overrides` e ao `TestRepositories`.

Criar:

- `lib/features/achievements/domain/achievement.dart`
- `lib/features/achievements/domain/achievement_catalog.dart`
- `lib/features/achievements/domain/achievement_evaluator.dart`
- `lib/features/achievements/domain/achievement_repository.dart`
- `lib/features/achievements/data/firestore_achievement_repository.dart`
- `lib/features/achievements/presentation/achievement_providers.dart`
- `lib/features/achievements/presentation/achievement_sync_controller.dart`
- `test/helpers/fake_achievement_repository.dart`
- `test/features/achievements/domain/achievement_catalog_test.dart`
- `test/features/achievements/domain/achievement_evaluator_test.dart`
- `test/features/achievements/presentation/achievement_sync_controller_test.dart`

Não altere nenhum outro arquivo. Em especial, não toque em telas, rotas, `lib/core/`, `firestore.rules`, `firestore-tests/`, `pubspec.yaml`, `CLAUDE.md` nem `prompts/`. Não adicione dependências.

## Requisitos

### `achievement.dart`

Dart puro.

```dart
enum AchievementCategory { time, money, avoided, consistency, support, comeback }

enum AchievementTier { bronze, silver, gold, legendary, special }

enum AchievementSymbol {
  sunrise, breeze, sun, sparkle, moon, leaf, cloud, orbit,
  coin, pizza, ticket, headphones, beach, phone, suitcase, passport,
  smokeFree, mountain,
  book, calendar, shield,
  chat,
  phoenix,
}

class AchievementInputs {
  final int daysWithoutSmoking;
  final int cigarettesAvoided;
  final double moneySaved;
  final int relapseCount;
  final int loggedDays;
  final int conversationCount;
}

class Achievement {
  final String id;
  final String name;
  final String description;
  final AchievementCategory category;
  final AchievementTier tier;
  final AchievementSymbol symbol;
  final int target;
  final String unit;
}

class AchievementProgress {
  final Achievement achievement;
  final int current;
  final DateTime? unlockedAt;
  bool get isUnlocked;
  double get fraction;
}
```

- **`AchievementProgress`:** `current` é limitado ao `target`; `fraction` vai de 0 a 1; `isUnlocked` é verdadeiro quando há registro de desbloqueio.
- **`unit`:** usado na tela para o progresso, como em `5 de 7 dias`.

### `achievement_catalog.dart`

Constante `achievementCatalog`, uma lista na ordem abaixo. Use exatamente os ids, nomes, descrições, alvos, níveis e símbolos.

**Dias de recomeço** (categoria `time`, unidade `dias`, medida por `daysWithoutSmoking`):

| id | Nome | Descrição | Alvo | Nível | Símbolo |
|---|---|---|---|---|---|
| `time_1` | Primeiro Amanhecer | O primeiro dia inteiro de recomeço. | 1 | bronze | sunrise |
| `time_3` | Brisa Nova | Três dias seguidos sem fumar. | 3 | bronze | breeze |
| `time_7` | Sete Sóis | Uma semana inteira de recomeço. | 7 | silver | sun |
| `time_14` | Quinzena Luminosa | Duas semanas firmes. | 14 | silver | sparkle |
| `time_30` | Lua Cheia | Um mês inteiro de recomeço. | 30 | gold | moon |
| `time_90` | Estação Renovada | Três meses: uma estação inteira. | 90 | gold | leaf |
| `time_180` | Meio Ano de Céu Limpo | Seis meses de recomeço. | 180 | legendary | cloud |
| `time_365` | Volta ao Sol | Um ano inteiro. A Terra deu uma volta, e você também. | 365 | legendary | orbit |

**Economia** (categoria `money`, unidade `reais`, medida pela parte inteira de `moneySaved`):

| id | Nome | Descrição | Alvo | Nível | Símbolo |
|---|---|---|---|---|---|
| `money_50` | Lanche por Conta | R$ 50 economizados: dá para um lanche caprichado. | 50 | bronze | coin |
| `money_100` | Noite da Pizza | R$ 100: pizza com os amigos, por conta do cigarro que não foi. | 100 | bronze | pizza |
| `money_250` | Ingresso Garantido | R$ 250: um show ou um ingresso daqueles. | 250 | silver | ticket |
| `money_500` | Som na Caixa | R$ 500: um fone de ouvido novo. | 500 | silver | headphones |
| `money_1000` | Fim de Semana na Praia | R$ 1.000: uma escapada de fim de semana. | 1000 | gold | beach |
| `money_2500` | Celular Novo | R$ 2.500: um celular novinho. | 2500 | gold | phone |
| `money_5000` | Mala Pronta | R$ 5.000: uma viagem dos sonhos. | 5000 | legendary | suitcase |
| `money_10000` | Passaporte Carimbado | R$ 10.000: uma viagem internacional, pagas pelos cigarros que você não fumou. | 10000 | legendary | passport |

**Cigarros evitados** (categoria `avoided`, unidade `cigarros`, medida por `cigarettesAvoided`):

| id | Nome | Descrição | Alvo | Nível | Símbolo |
|---|---|---|---|---|---|
| `avoided_100` | Cem a Menos | 100 cigarros que ficaram no maço. | 100 | bronze | smokeFree |
| `avoided_500` | Quinhentas Recusas | 500 vezes dizendo não. | 500 | silver | smokeFree |
| `avoided_1000` | Mil Respiros | Mil cigarros evitados. | 1000 | gold | smokeFree |
| `avoided_5000` | Montanha de Nãos | 5.000 cigarros evitados: uma montanha deles. | 5000 | legendary | mountain |

**Constância** (categoria `consistency`, unidade `dias registrados`, medida por `loggedDays`):

| id | Nome | Descrição | Alvo | Nível | Símbolo |
|---|---|---|---|---|---|
| `log_1` | Diário Aberto | O primeiro registro no diário. | 1 | bronze | book |
| `log_7` | Hábito em Construção | Registros em 7 dias diferentes. | 7 | silver | calendar |
| `log_30` | Guardião do Diário | Registros em 30 dias diferentes. | 30 | gold | shield |

**Apoio** (categoria `support`, unidade `conversas`, medida por `conversationCount`):

| id | Nome | Descrição | Alvo | Nível | Símbolo |
|---|---|---|---|---|---|
| `support_1` | Primeira Conversa | Pediu apoio ao assistente pela primeira vez. | 1 | bronze | chat |

**Recomeço** (categoria `comeback`, unidade `dia`):

| id | Nome | Descrição | Alvo | Nível | Símbolo |
|---|---|---|---|---|---|
| `comeback_1` | Fênix | Recaiu, levantou e completou um novo dia de recomeço. Recomeçar faz parte. | 1 | special | phoenix |

`Fênix` mede `daysWithoutSmoking` somente quando `relapseCount > 0`. Sem recaída, o progresso dela é 0.

Também exponha `Achievement? achievementById(String id)`.

### `achievement_evaluator.dart`

Funções puras:

- `int currentValueFor(Achievement achievement, AchievementInputs inputs)`
- `Set<String> earnedAchievementIds(AchievementInputs inputs)`: os ids com valor atual maior ou igual ao alvo.
- `List<AchievementProgress> buildProgress(AchievementInputs inputs, Map<String, DateTime?> unlocked)`: um item por conquista do catálogo, na ordem dele. `unlocked` mapeia id para data, que pode ser nula enquanto o servidor não confirmar. Uma conquista desbloqueada continua desbloqueada mesmo que o valor atual tenha caído, por exemplo depois de uma recaída; nesse caso, `current` mostra o alvo.
- `List<String> missingUnlocks(AchievementInputs inputs, Set<String> unlockedIds)`: ganhas e ainda não gravadas, na ordem do catálogo.

### Repositório

`achievement_repository.dart`:

```dart
abstract class AchievementRepository {
  Stream<List<UnlockedAchievement>> watchUnlocked(String uid);
  Future<void> unlock(String uid, String achievementId);
}
```

`firestore_achievement_repository.dart`: `FirestoreAchievementRepository`, recebendo `FirebaseFirestore`. `unlock` usa `set` com `unlockedAt: FieldValue.serverTimestamp()`. Mensagem de dados inválidos: `Os dados das suas conquistas estão inválidos.`

### Providers

Em `achievement_providers.dart`:

- `achievementRepositoryProvider`
- `unlockedAchievementsProvider`: `StreamProvider<List<UnlockedAchievement>>`, com `retry: (retryCount, error) => null`, reagindo ao `uid`. Sem usuário, lista vazia.
- `achievementInputsProvider`: `Provider<AchievementInputs?>`. Devolve `null` enquanto `progressSummaryProvider`, `dailyLogsProvider` ou `conversationsProvider` não tiverem valor. `loggedDays` é a quantidade de datas distintas nos registros diários. `conversationCount` conta as conversas com `messageCount > 0`.
- `achievementProgressProvider`: `Provider<AsyncValue<List<AchievementProgress>>>`. Repassa o erro de `unlockedAchievementsProvider`; fica carregando enquanto ele ou as entradas não tiverem valor; e devolve `buildProgress`.

### `achievement_sync_controller.dart`

`AchievementSyncController extends Notifier<List<Achievement>>`, exposto por `achievementSyncProvider`. O estado é a lista de conquistas desbloqueadas **nesta sessão**, que a próxima etapa usa para comemorar.

- `Future<void> sync()`:
  1. Não faz nada sem usuário, sem entradas, ou se `unlockedAchievementsProvider` ainda não tiver valor. Assim, nada é gravado a partir de dados incompletos.
  2. Calcula `missingUnlocks` e chama `unlock` para cada um, em sequência.
  3. Ignora a falha de uma conquista e segue com as outras. Uma criação repetida é recusada pelas regras e não pode quebrar nada.
  4. Acrescenta ao estado as conquistas gravadas com sucesso.
  5. Não roda duas vezes ao mesmo tempo: use uma marca interna de execução.
- `void clearCelebrations()` esvazia o estado.

### Testes

`FakeAchievementRepository`, em memória: `watchUnlocked` entrega o atual e as mudanças; `unlock` grava com a data de agora; aceita falha configurável por id; registra as chamadas.

Cubra:

- catálogo: ids únicos; ordem e quantidade (8 de tempo, 8 de economia, 4 de evitados, 3 de constância, 1 de apoio e 1 de recomeço); alvos crescentes dentro de cada categoria
- `currentValueFor`, para cada categoria, incluindo a `Fênix` com e sem recaída e `moneySaved` fracionário (49,99 não alcança 50)
- `earnedAchievementIds` e `missingUnlocks`, incluindo o que já estava gravado
- `buildProgress`: `fraction` e `current` limitados, e conquista desbloqueada que continua desbloqueada depois de o valor cair
- `sync`: grava só as que faltam; não grava sem entradas ou antes de carregar o que já existe; continua quando uma falha; não duplica em chamadas seguidas; e o estado lista as novas, até `clearCelebrations`

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos para o usuário em português do Brasil, exatamente como na tabela.
- Sem telas, dados fictícios ou TODOs.
- Os testes não usam o Firestore real.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] O catálogo corresponde exatamente às tabelas.
- [ ] Uma conquista desbloqueada nunca é perdida, nem depois de uma recaída.
- [ ] Nada é gravado a partir de dados ainda carregando.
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
