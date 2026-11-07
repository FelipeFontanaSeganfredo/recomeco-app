import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../domain/achievement.dart';
import '../domain/unlocked_achievement.dart';
import 'achievement_providers.dart';
import 'achievement_sync_controller.dart';

/// Mantém as conquistas sincronizadas e comemora as novas da sessão.
class AchievementCelebrationListener extends ConsumerStatefulWidget {
  const AchievementCelebrationListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AchievementCelebrationListener> createState() =>
      _AchievementCelebrationListenerState();
}

class _AchievementCelebrationListenerState
    extends ConsumerState<AchievementCelebrationListener> {
  String? _location;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(achievementSyncProvider.notifier).sync();
    });
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (_location != null && _location != location) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      });
    }
    _location = location;

    ref.listen<AchievementInputs?>(achievementInputsProvider, (_, _) {
      ref.read(achievementSyncProvider.notifier).sync();
    });
    ref.listen<AsyncValue<List<UnlockedAchievement>>>(
      unlockedAchievementsProvider,
      (_, _) {
        ref.read(achievementSyncProvider.notifier).sync();
      },
    );
    ref.listen<List<Achievement>>(achievementSyncProvider, (previous, next) {
      if (next.isEmpty) {
        return;
      }

      final message = next.length == 1
          ? 'Conquista desbloqueada: ${next.first.name}'
          : '${next.length} novas conquistas desbloqueadas';

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            hitTestBehavior: HitTestBehavior.deferToChild,
            content: IgnorePointer(child: Text(message)),
            action: SnackBarAction(
              label: 'Ver',
              onPressed: () {
                if (!mounted) {
                  return;
                }
                context.go(AppRoutes.achievements);
              },
            ),
          ),
        );

      ref.read(achievementSyncProvider.notifier).clearCelebrations();
    });

    return widget.child;
  }
}
