import 'package:flutter/material.dart';

import '../domain/progress_summary.dart';

/// Gráfico de barras verticais com o consumo dos dias exibidos.
class WeekProgressChart extends StatelessWidget {
  const WeekProgressChart({
    super.key,
    required this.days,
    required this.cigarettesPerDay,
  });

  final List<DayProgress> days;
  final int cigarettesPerDay;

  static const double _barAreaHeight = 72;
  static const double _minimumBarHeight = 4;

  static const List<String> _weekdayInitials = [
    'D',
    'S',
    'T',
    'Q',
    'Q',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final lastIndex = days.length - 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < days.length; index++)
          Expanded(
            child: _DayColumn(
              day: days[index],
              cigarettesPerDay: cigarettesPerDay,
              isToday: index == lastIndex,
              weekdayInitial:
                  _weekdayInitials[days[index].date.weekday %
                      DateTime.daysPerWeek],
            ),
          ),
      ],
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.cigarettesPerDay,
    required this.isToday,
    required this.weekdayInitial,
  });

  final DayProgress day;
  final int cigarettesPerDay;
  final bool isToday;
  final String weekdayInitial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cigarettes = day.cigarettes;
    final dateLabel = MaterialLocalizations.of(context)
        .formatCompactDate(day.date);
    final semanticsLabel = _semanticsLabel(dateLabel, cigarettes);

    final bool hasRecord = cigarettes != null;
    final barColor = hasRecord
        ? (isToday ? colors.primary : colors.tertiary)
        : colors.surfaceContainerHighest;
    final barHeight = hasRecord
        ? _barHeightFor(cigarettes)
        : WeekProgressChart._minimumBarHeight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        label: semanticsLabel,
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cigarettes?.toString() ?? '—',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: WeekProgressChart._barAreaHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(weekdayInitial, style: theme.textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }

  double _barHeightFor(int cigarettes) {
    if (cigarettesPerDay <= 0) {
      return WeekProgressChart._minimumBarHeight;
    }

    final ratio = (cigarettes / cigarettesPerDay).clamp(0.0, 1.0);
    return (WeekProgressChart._barAreaHeight * ratio).clamp(
      WeekProgressChart._minimumBarHeight,
      WeekProgressChart._barAreaHeight,
    );
  }

  String _semanticsLabel(String dateLabel, int? cigarettes) {
    if (cigarettes == null) {
      return '$dateLabel: sem registro';
    }
    if (cigarettes == 1) {
      return '$dateLabel: 1 cigarro';
    }
    return '$dateLabel: $cigarettes cigarros';
  }
}
