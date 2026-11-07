import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/achievements/domain/achievement.dart';
import 'package:recomeco/features/achievements/domain/achievement_catalog.dart';

void main() {
  ({
    String id,
    String name,
    String description,
    AchievementCategory category,
    AchievementTier tier,
    AchievementSymbol symbol,
    int target,
    String unit,
  })
  row(Achievement achievement) {
    return (
      id: achievement.id,
      name: achievement.name,
      description: achievement.description,
      category: achievement.category,
      tier: achievement.tier,
      symbol: achievement.symbol,
      target: achievement.target,
      unit: achievement.unit,
    );
  }

  test('has unique ids', () {
    final ids = achievementCatalog
        .map((achievement) => achievement.id)
        .toList();

    expect(ids.toSet(), hasLength(ids.length));
  });

  test('matches the specified catalog exactly and in order', () {
    expect(achievementCatalog.map(row).toList(), <Object>[
      (
        id: 'time_1',
        name: 'Primeiro Amanhecer',
        description: 'O primeiro dia inteiro de recomeço.',
        category: AchievementCategory.time,
        tier: AchievementTier.bronze,
        symbol: AchievementSymbol.sunrise,
        target: 1,
        unit: 'dias',
      ),
      (
        id: 'time_3',
        name: 'Brisa Nova',
        description: 'Três dias seguidos sem fumar.',
        category: AchievementCategory.time,
        tier: AchievementTier.bronze,
        symbol: AchievementSymbol.breeze,
        target: 3,
        unit: 'dias',
      ),
      (
        id: 'time_7',
        name: 'Sete Sóis',
        description: 'Uma semana inteira de recomeço.',
        category: AchievementCategory.time,
        tier: AchievementTier.silver,
        symbol: AchievementSymbol.sun,
        target: 7,
        unit: 'dias',
      ),
      (
        id: 'time_14',
        name: 'Quinzena Luminosa',
        description: 'Duas semanas firmes.',
        category: AchievementCategory.time,
        tier: AchievementTier.silver,
        symbol: AchievementSymbol.sparkle,
        target: 14,
        unit: 'dias',
      ),
      (
        id: 'time_30',
        name: 'Lua Cheia',
        description: 'Um mês inteiro de recomeço.',
        category: AchievementCategory.time,
        tier: AchievementTier.gold,
        symbol: AchievementSymbol.moon,
        target: 30,
        unit: 'dias',
      ),
      (
        id: 'time_90',
        name: 'Estação Renovada',
        description: 'Três meses: uma estação inteira.',
        category: AchievementCategory.time,
        tier: AchievementTier.gold,
        symbol: AchievementSymbol.leaf,
        target: 90,
        unit: 'dias',
      ),
      (
        id: 'time_180',
        name: 'Meio Ano de Céu Limpo',
        description: 'Seis meses de recomeço.',
        category: AchievementCategory.time,
        tier: AchievementTier.legendary,
        symbol: AchievementSymbol.cloud,
        target: 180,
        unit: 'dias',
      ),
      (
        id: 'time_365',
        name: 'Volta ao Sol',
        description: 'Um ano inteiro. A Terra deu uma volta, e você também.',
        category: AchievementCategory.time,
        tier: AchievementTier.legendary,
        symbol: AchievementSymbol.orbit,
        target: 365,
        unit: 'dias',
      ),
      (
        id: 'money_50',
        name: 'Lanche por Conta',
        description: r'R$ 50 economizados: dá para um lanche caprichado.',
        category: AchievementCategory.money,
        tier: AchievementTier.bronze,
        symbol: AchievementSymbol.coin,
        target: 50,
        unit: 'reais',
      ),
      (
        id: 'money_100',
        name: 'Noite da Pizza',
        description:
            r'R$ 100: pizza com os amigos, por conta do cigarro que não foi.',
        category: AchievementCategory.money,
        tier: AchievementTier.bronze,
        symbol: AchievementSymbol.pizza,
        target: 100,
        unit: 'reais',
      ),
      (
        id: 'money_250',
        name: 'Ingresso Garantido',
        description: r'R$ 250: um show ou um ingresso daqueles.',
        category: AchievementCategory.money,
        tier: AchievementTier.silver,
        symbol: AchievementSymbol.ticket,
        target: 250,
        unit: 'reais',
      ),
      (
        id: 'money_500',
        name: 'Som na Caixa',
        description: r'R$ 500: um fone de ouvido novo.',
        category: AchievementCategory.money,
        tier: AchievementTier.silver,
        symbol: AchievementSymbol.headphones,
        target: 500,
        unit: 'reais',
      ),
      (
        id: 'money_1000',
        name: 'Fim de Semana na Praia',
        description: r'R$ 1.000: uma escapada de fim de semana.',
        category: AchievementCategory.money,
        tier: AchievementTier.gold,
        symbol: AchievementSymbol.beach,
        target: 1000,
        unit: 'reais',
      ),
      (
        id: 'money_2500',
        name: 'Celular Novo',
        description: r'R$ 2.500: um celular novinho.',
        category: AchievementCategory.money,
        tier: AchievementTier.gold,
        symbol: AchievementSymbol.phone,
        target: 2500,
        unit: 'reais',
      ),
      (
        id: 'money_5000',
        name: 'Mala Pronta',
        description: r'R$ 5.000: uma viagem dos sonhos.',
        category: AchievementCategory.money,
        tier: AchievementTier.legendary,
        symbol: AchievementSymbol.suitcase,
        target: 5000,
        unit: 'reais',
      ),
      (
        id: 'money_10000',
        name: 'Passaporte Carimbado',
        description:
            r'R$ 10.000: uma viagem internacional, pagas pelos cigarros que '
            r'você não fumou.',
        category: AchievementCategory.money,
        tier: AchievementTier.legendary,
        symbol: AchievementSymbol.passport,
        target: 10000,
        unit: 'reais',
      ),
      (
        id: 'avoided_100',
        name: 'Cem a Menos',
        description: '100 cigarros que ficaram no maço.',
        category: AchievementCategory.avoided,
        tier: AchievementTier.bronze,
        symbol: AchievementSymbol.smokeFree,
        target: 100,
        unit: 'cigarros',
      ),
      (
        id: 'avoided_500',
        name: 'Quinhentas Recusas',
        description: '500 vezes dizendo não.',
        category: AchievementCategory.avoided,
        tier: AchievementTier.silver,
        symbol: AchievementSymbol.smokeFree,
        target: 500,
        unit: 'cigarros',
      ),
      (
        id: 'avoided_1000',
        name: 'Mil Respiros',
        description: 'Mil cigarros evitados.',
        category: AchievementCategory.avoided,
        tier: AchievementTier.gold,
        symbol: AchievementSymbol.smokeFree,
        target: 1000,
        unit: 'cigarros',
      ),
      (
        id: 'avoided_5000',
        name: 'Montanha de Nãos',
        description: '5.000 cigarros evitados: uma montanha deles.',
        category: AchievementCategory.avoided,
        tier: AchievementTier.legendary,
        symbol: AchievementSymbol.mountain,
        target: 5000,
        unit: 'cigarros',
      ),
      (
        id: 'log_1',
        name: 'Diário Aberto',
        description: 'O primeiro registro no diário.',
        category: AchievementCategory.consistency,
        tier: AchievementTier.bronze,
        symbol: AchievementSymbol.book,
        target: 1,
        unit: 'dias registrados',
      ),
      (
        id: 'log_7',
        name: 'Hábito em Construção',
        description: 'Registros em 7 dias diferentes.',
        category: AchievementCategory.consistency,
        tier: AchievementTier.silver,
        symbol: AchievementSymbol.calendar,
        target: 7,
        unit: 'dias registrados',
      ),
      (
        id: 'log_30',
        name: 'Guardião do Diário',
        description: 'Registros em 30 dias diferentes.',
        category: AchievementCategory.consistency,
        tier: AchievementTier.gold,
        symbol: AchievementSymbol.shield,
        target: 30,
        unit: 'dias registrados',
      ),
      (
        id: 'support_1',
        name: 'Primeira Conversa',
        description: 'Pediu apoio ao assistente pela primeira vez.',
        category: AchievementCategory.support,
        tier: AchievementTier.bronze,
        symbol: AchievementSymbol.chat,
        target: 1,
        unit: 'conversas',
      ),
      (
        id: 'comeback_1',
        name: 'Fênix',
        description:
            'Recaiu, levantou e completou um novo dia de recomeço. Recomeçar '
            'faz parte.',
        category: AchievementCategory.comeback,
        tier: AchievementTier.special,
        symbol: AchievementSymbol.phoenix,
        target: 1,
        unit: 'dia',
      ),
    ]);
  });

  test('has the specified amount of achievements per category', () {
    int count(AchievementCategory category) {
      return achievementCatalog
          .where((achievement) => achievement.category == category)
          .length;
    }

    expect(count(AchievementCategory.time), 8);
    expect(count(AchievementCategory.money), 8);
    expect(count(AchievementCategory.avoided), 4);
    expect(count(AchievementCategory.consistency), 3);
    expect(count(AchievementCategory.support), 1);
    expect(count(AchievementCategory.comeback), 1);
  });

  test('has increasing targets inside each category', () {
    for (final category in AchievementCategory.values) {
      final targets = achievementCatalog
          .where((achievement) => achievement.category == category)
          .map((achievement) => achievement.target)
          .toList();

      for (var index = 1; index < targets.length; index++) {
        expect(
          targets[index],
          greaterThan(targets[index - 1]),
          reason: 'Alvos fora de ordem em $category.',
        );
      }
    }
  });

  test('finds an achievement by id', () {
    expect(achievementById('time_7')?.name, 'Sete Sóis');
    expect(
      achievementById('comeback_1')?.category,
      AchievementCategory.comeback,
    );
    expect(achievementById('unknown'), isNull);
  });
}
