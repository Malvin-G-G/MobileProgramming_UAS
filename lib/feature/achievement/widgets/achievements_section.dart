import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/achievement/achievement.dart';
import 'package:uas_duolingo/feature/achievement/providers/achievement_provider.dart';
import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';

class AchievementsSection extends ConsumerWidget {
  const AchievementsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider).value ?? ProgressState.initial();
    final unlocked = ref.watch(unlockedAchievementsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Achievements  ${unlocked.length}/${allAchievements.length}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
          children: [
            for (final a in allAchievements)
              _AchievementTile(
                achievement: a,
                unlocked: unlocked.contains(a.id),
                current: a.value(p),
              ),
          ],
        ),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.achievement,
    required this.unlocked,
    required this.current,
  });

  final Achievement achievement;
  final bool unlocked;
  final int current;

  @override
  Widget build(BuildContext context) {
    final a = achievement;

    return GestureDetector(
      onTap: () => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(a.title),
          content: Text(
            unlocked ? '${a.description}\n\nUnlocked!' : a.description,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unlocked ? AppColors.accent : AppColors.border,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: unlocked ? AppColors.accent : AppColors.disabled,
              child: Icon(
                unlocked ? a.icon : Icons.lock_rounded,
                color: unlocked ? AppColors.primaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              a.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              unlocked ? 'Unlocked' : '${math.min(current, a.target)}/${a.target}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}