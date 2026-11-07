# Tarefa: dashboard de progresso

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Fluxo da arquitetura: telas → providers/controllers → repositórios → Firebase. As telas nunca acessam o Firebase. Arquivos em `domain/` são Dart puro.
- Métricas são calculadas a partir dos registros e nunca gravadas no banco.
- Perfil, registro diário e recaídas já funcionam. Esta tarefa só lê `currentProfileProvider`, `dailyLogsProvider` e `relapsesProvider`.

Leia antes de começar: `lib/features/dashboard/`, `lib/features/profile/domain/user_profile.dart`, `lib/features/profile/presentation/`, `lib/features/consumption/domain/daily_log.dart`, `lib/features/consumption/presentation/daily_log_providers.dart`, `lib/features/relapses/domain/relapse.dart`, `lib/features/relapses/presentation/relapse_providers.dart`, `lib/core/widgets/async_error_listener.dart` e `test/helpers/test_app.dart`.

## Objetivo

Trocar a página provisória da aba Início por um dashboard com dias sem fumar, cigarros evitados, dinheiro economizado e a evolução dos últimos 7 dias.

Esta tarefa não inclui conquistas, Gemini, nem gráficos com pacotes externos.

## Arquivos que podem ser alterados

Alterar:

- `lib/features/dashboard/presentation/dashboard_page.dart`
- `lib/features/profile/presentation/profile_page.dart` (somente para usar `formatCurrency`)
- `test/helpers/test_app.dart` (somente para aceitar uma data atual fixa)

Criar:

- `lib/core/formatting/currency_format.dart`
- `lib/core/time/clock_provider.dart`
- `lib/features/dashboard/domain/progress_summary.dart`
- `lib/features/dashboard/domain/progress_calculator.dart`
- `lib/features/dashboard/presentation/dashboard_providers.dart`
- `test/core/formatting/currency_format_test.dart`
- `test/features/dashboard/domain/progress_calculator_test.dart`
- `test/features/dashboard/presentation/dashboard_page_test.dart`

Se um teste existente quebrar apenas porque a aba Início agora mostra conteúdo real, você pode ajustar esse teste, mantendo o que ele verifica, e deve informar o ajuste no relatório final.

Não altere nenhum outro arquivo. Em especial, não toque em `firestore.rules`, `firestore-tests/`, `firebase.json`, `android/`, `web/`, nos repositórios, conversores e modelos existentes, em `CLAUDE.md` nem em `prompts/`. Não adicione dependências.

## Requisitos

### `currency_format.dart`

`String formatCurrency(double value)`, em Dart puro, com milhar por ponto e duas casas após a vírgula: `R$ 12,50` e `R$ 1.234,50`. Não use `intl`.

Em `ProfilePage`, troque o `_formatPrice` privado por essa função.

### `clock_provider.dart`

```dart
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
```

### `progress_summary.dart`

Classes imutáveis, em Dart puro:

```dart
class DayProgress {
  final DateTime date;      // meia-noite local
  final int? cigarettes;    // null quando o dia não tem registro nem recaída
}

class ProgressSummary {
  final int daysWithoutSmoking;
  final DateTime countingSince;
  final int cigarettesAvoided;
  final double moneySaved;
  final int relapseCount;
  final List<DayProgress> lastSevenDays;  // do mais antigo para o mais recente
}
```

### `progress_calculator.dart`

```dart
ProgressSummary calculateProgress({
  required DateTime quitDate,
  required int cigarettesPerDay,
  required int cigarettesPerPack,
  required double pricePerPack,
  required Iterable<DailyLog> logs,
  required Iterable<Relapse> relapses,
  required DateTime now,
});
```

Trabalhe só com datas, ignorando as horas. Calcule a diferença em dias convertendo cada data para `DateTime.utc(ano, mês, dia)`, para não sofrer com horário de verão.

**Dias sem fumar:**

- `countingSince` é a data mais recente entre `quitDate` e a última recaída que não seja futura.
- `daysWithoutSmoking` é a diferença em dias entre hoje e `countingSince`, nunca negativa. No dia de uma recaída, o valor é 0.
- Um registro diário com consumo **não** zera a contagem. Só uma recaída zera.

**Consumo de um dia:**

- É o maior valor entre o registro diário daquele dia e a soma das recaídas daquele dia, para não contar duas vezes o mesmo consumo.
- Dia sem registro nem recaída tem consumo desconhecido (`null`).

**Cigarros evitados:**

- Considere o período acumulado desde `quitDate` até ontem. Uma recaída não zera esse total.
- Dias decorridos: diferença em dias entre hoje e `quitDate`, nunca negativa.
- Esperado: `dias decorridos × cigarettesPerDay`.
- Fumado: soma do consumo dos dias de `quitDate` até ontem. Hoje fica de fora, porque o dia ainda não terminou. Dias desconhecidos contam como 0.
- `cigarettesAvoided`: `esperado − fumado`, nunca negativo.

**Dinheiro economizado:** `cigarettesAvoided / cigarettesPerPack × pricePerPack`.

**Recaídas:** `relapseCount` conta as recaídas com data em `quitDate` ou depois.

**Últimos 7 dias:**

- Os 7 dias terminando hoje, do mais antigo para o mais recente, incluindo hoje.
- Omita os dias anteriores a `quitDate`, então a lista pode ter menos de 7 itens.

**Exemplo que deve estar nos testes:** hoje 11/03/2026, parada em 01/03/2026, 20 cigarros por dia, 20 por maço, R$ 10,00 por maço.

| Situação | Dias sem fumar | Evitados | Economia |
|---|---|---|---|
| Sem registros | 10 | 200 | R$ 100,00 |
| Registro de 5 cigarros em 05/03 | 10 | 195 | R$ 97,50 |
| Registro de 5 e recaída de 2 em 08/03 | 3 | 195 | R$ 97,50 |
| Registro de 30 cigarros hoje | 10 | 200 | R$ 100,00 |
| Parada hoje | 0 | 0 | R$ 0,00 |

### `dashboard_providers.dart`

`progressSummaryProvider`: `Provider<AsyncValue<ProgressSummary>>`, combinando `currentProfileProvider`, `dailyLogsProvider`, `relapsesProvider` e `clockProvider`, nesta ordem:

1. Se algum dos três tiver erro, devolva `AsyncError` com esse erro.
2. Se algum ainda não tiver valor, ou o perfil for nulo ou incompleto, devolva `AsyncLoading`.
3. Senão, devolva `AsyncData(calculateProgress(...))`.

### `DashboardPage`

`ConsumerWidget` com `AppBar` "Início", usando `progressSummaryProvider`. Conteúdo em `SingleChildScrollView`, com largura máxima de 720.

| Estado | Conteúdo |
|---|---|
| Carregando | `CircularProgressIndicator` centralizado |
| Erro | Mensagem de `errorMessageFor` e botão "Tentar novamente", que invalida os três providers de origem |
| Com dados | As seções abaixo, de cima para baixo |

Seções:

1. **Saudação:** `Olá, <displayName>!`
2. **Dias sem fumar:** `Card` em destaque, com o número grande, o rótulo `1 dia sem fumar` ou `N dias sem fumar`, e `Contando desde <data>`, usando `formatCompactDate`.
3. **Cigarros evitados e Economia:** dois `Card`, lado a lado quando a largura for de pelo menos 480 e empilhados quando for menor. Use `LayoutBuilder`. Economia usa `formatCurrency`.
4. **Recaídas:** mostre `1 recaída registrada` ou `N recaídas registradas`, somente quando houver alguma. Sem tom de cobrança, e sem cores de alerta.
5. **Últimos 7 dias:** uma linha por dia, com a data em `formatCompactDate`, uma barra feita com `LinearProgressIndicator` e o valor à direita. Na barra, use `cigarros / cigarettesPerDay`, limitado a 1. Dia sem registro mostra `—` e a barra vazia. Dia com 0 cigarros mostra `0`.
6. **Nota:** ao final, em texto discreto: `Dias sem registro contam como dias sem cigarros.`

### Testes

`pumpTestApp` deve aceitar um parâmetro opcional `DateTime? now`, que substitui `clockProvider`. Os testes do dashboard usam uma data fixa.

Cubra:

- `formatCurrency`: valor simples, milhar, zero e arredondamento
- `calculateProgress`: todas as linhas do exemplo, além de:
  - recaída futura é ignorada em `countingSince`
  - várias recaídas no mesmo dia são somadas
  - registro sem recaída não muda os dias sem fumar
  - consumo maior que o esperado resulta em 0 evitados e R$ 0,00
  - `quitDate` no futuro resulta em 0 dias e 0 evitados
  - registros anteriores a `quitDate` são ignorados
  - `relapseCount` ignora recaídas anteriores a `quitDate`
  - `lastSevenDays` tem 7 itens em ordem, ou menos quando a parada é recente, e distingue `null` de 0
  - virada de mês e de ano
- `DashboardPage`:
  - mostra saudação, dias, evitados e economia com os dados esperados
  - singular e plural de dias
  - sem recaídas, a seção de recaídas não aparece
  - dia sem registro mostra `—`
  - falha ao carregar mostra a mensagem, e "Tentar novamente" recupera
  - criar uma recaída hoje zera os dias sem fumar; criar apenas um registro não zera

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- `progress_calculator.dart` e `progress_summary.dart` não importam Flutter nem Firebase.
- Nunca use `DateTime.now()` diretamente nos cálculos nem na página: use `clockProvider`.
- Sem dados fictícios, TODOs ou funcionalidades fora desta especificação.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Os valores da tabela de exemplo são exatos.
- [ ] Uma recaída zera os dias sem fumar, mas não zera cigarros evitados nem economia.
- [ ] Nenhum dado é gravado no Firestore por esta funcionalidade.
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
2. O resultado de cada verificação.
3. Qualquer desvio desta especificação e o motivo.
