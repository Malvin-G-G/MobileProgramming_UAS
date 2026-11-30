import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/providers/shared_prefs_provider.dart';
import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/auth/providers/auth_provider.dart';
import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';
import 'package:uas_duolingo/feature/progress/data/progress_tool.dart';
import 'package:uas_duolingo/feature/progress/domain/streak_logic.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider).value ?? ProgressState.initial();

    return Scaffold(
      appBar: AppBar(title: const Text('Learning stats')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _WeeklyChart(p: p),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Icons.local_fire_department_rounded,
                  color: AppColors.streak,
                  value: '${p.currentStreak}',
                  label: 'Streak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  icon: Icons.emoji_events_rounded,
                  color: AppColors.accentDark,
                  value: '${p.longestStreak}',
                  label: 'Best',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  icon: Icons.menu_book_rounded,
                  color: AppColors.primary,
                  value: '${p.completed.length}',
                  label: 'Lessons',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _DailyQuests(),
        ],
      ),
    );
  }
}

const List<String> _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.p});

  final ProgressState p;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - (6 - i)),
    );
    final values = [for (final d in days) p.xpByDay[dayKey(d)] ?? 0];
    final total = values.fold<int>(0, (a, b) => a + b);
    final maxValue = math.max(p.dailyGoal, values.reduce(math.max));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'XP last 7 days',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          Text(
            '$total XP this week  •  daily goal ${p.dailyGoal} XP',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${values[i]}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: math.max(4.0, 100 * values[i] / maxValue),
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: i == 6
                                ? AppColors.primary
                                : AppColors.primary.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _dayLetters[days[i].weekday - 1],
                          style: TextStyle(
                            fontWeight: i == 6 ? FontWeight.w900 : FontWeight.w600,
                            color: i == 6
                                ? AppColors.primary
                                : AppColors.textSecondary,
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
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 2),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Quest {
  const _Quest(this.id, this.title, this.reward, this.current, this.target);

  final String id;
  final String title;
  final int reward; // bonus XP
  final int current;
  final int target;

  bool get met => current >= target;
}

/// Quest harian. Hadiah XP bisa diklaim sekali per hari.
class _DailyQuests extends ConsumerStatefulWidget {
  const _DailyQuests();

  @override
  ConsumerState<_DailyQuests> createState() => _DailyQuestsState();
}

class _DailyQuestsState extends ConsumerState<_DailyQuests> {
  String _key(int userId) => 'quests_${userId}_${dayKey(DateTime.now())}';

  Future<void> _claim(_Quest quest, int userId, Set<String> claimed) async {
    claimed.add(quest.id);
    await ref
        .read(sharedPrefsProvider)
        .setStringList(_key(userId), claimed.toList());
    await ref.read(progressToolsProvider).addXp(quest.reward, daily: false);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Claimed +${quest.reward} XP!')));
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(progressProvider).value ?? ProgressState.initial();
    final userId = ref.watch(authProvider).value?.id ?? 0;
    final claimed = (ref.watch(sharedPrefsProvider).getStringList(_key(userId)) ??
            <String>[])
        .toSet();

    final quests = [
      _Quest('study', 'Complete 1 lesson today', 10,
          p.studiedToday ? 1 : 0, 1),
      _Quest('xp50', 'Earn 50 XP today', 20, p.todayXp, 50),
      _Quest('goal', 'Reach your daily goal (${p.dailyGoal} XP)', 15, p.todayXp,
          p.dailyGoal),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily quests',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        for (final q in quests)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: q.met && !claimed.contains(q.id)
                    ? AppColors.accent
                    : AppColors.border,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q.title,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: q.target <= 0
                              ? 0.0
                              : (q.current / q.target).clamp(0.0, 1.0).toDouble(),
                          minHeight: 8,
                          backgroundColor: AppColors.border,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${math.min(q.current, q.target)}/${q.target}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (claimed.contains(q.id))
                  const Icon(Icons.check_circle, color: AppColors.success)
                else if (q.met)
                  FilledButton(
                    onPressed: () => _claim(q, userId, claimed),
                    child: Text('Claim +${q.reward}'),
                  )
                else
                  Text(
                    '+${q.reward} XP',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.accentDark,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}