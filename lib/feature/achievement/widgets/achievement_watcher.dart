import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/sound/sound_service.dart';
import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/achievement/achievement.dart';
import 'package:uas_duolingo/feature/achievement/providers/achievement_provider.dart';
import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';

// Notif, when achieved
class AchievementWatcher extends ConsumerStatefulWidget {
  const AchievementWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AchievementWatcher> createState() => _AchievementWatcherState();
}

class _AchievementWatcherState extends ConsumerState<AchievementWatcher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _check(ref.read(progressProvider).value),
    );
  }

  void _check(ProgressState? p) {
    if (p == null || !mounted) return;
    final fresh = syncAchievements(ref, p);
    if (fresh.isNotEmpty) _showPopup(fresh);
  }

  void _showPopup(List<Achievement> fresh) {
    SoundService.play('achievement');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.emoji_events_rounded, color: AppColors.accentDark),
            SizedBox(width: 8),
            Text('New achievement!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final a in fresh)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.accent,
                      child: Icon(a.icon, color: AppColors.primaryDark),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.title,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            a.description,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Awesome!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<ProgressState>>(
      progressProvider,
      (previous, next) => _check(next.value),
    );
    return widget.child;
  }
}