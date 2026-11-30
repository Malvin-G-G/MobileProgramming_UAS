import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:uas_duolingo/core/router/app_routes.dart';
import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/auth/providers/auth_provider.dart';
import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';
import 'package:uas_duolingo/feature/progress/data/progress_tool.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';
import 'package:uas_duolingo/feature/achievement/widgets/achievements_section.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;
    final p = ref.watch(progressProvider).value ?? ProgressState.initial();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _ProfileHeader(
            name: user?.username ?? 'User',
            email: user?.email ?? '',
            p: p,
          ),
          const SizedBox(height: 20),
          _StatGrid(p: p),
          const SizedBox(height: 20),
          _DailyGoalCard(p: p),
          const SizedBox(height: 20), 
          const AchievementsSection(), 
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Change language'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.language),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Log out'),
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
          const SizedBox(height: 8),
          const _DebugPanel(),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.p,
  });

  final String name;
  final String email;
  final ProgressState p;

  @override
  Widget build(BuildContext context) {
    final into = p.xp % kXpPerLevel;

    return Column(
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: AppColors.primary,
          child: Text(
            name.isEmpty ? '?' : name[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        if (email.isNotEmpty)
          Text(email, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'LV ${p.level}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: into / kXpPerLevel,
            minHeight: 10,
            backgroundColor: AppColors.border,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$into/$kXpPerLevel XP to level ${p.level + 1}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.p});

  final ProgressState p;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.9,
      children: [
        _StatTile(
          icon: Icons.bolt_rounded,
          color: AppColors.accentDark,
          value: '${p.xp}',
          label: 'Total XP',
        ),
        _StatTile(
          icon: Icons.local_fire_department_rounded,
          color: p.studiedToday ? AppColors.streak : AppColors.streakInactive,
          value: '${p.currentStreak}',
          label: 'Day streak',
        ),
        _StatTile(
          icon: Icons.favorite_rounded,
          color: AppColors.error,
          value: '${p.hearts}/$kMaxHearts',
          label: 'Hearts',
        ),
        _StatTile(
          icon: Icons.menu_book_rounded,
          color: AppColors.primary,
          value: '${p.completed.length}',
          label: 'Lessons done',
        ),
        _StatTile(
          icon: Icons.emoji_events_rounded,
          color: AppColors.accentDark,
          value: '${p.longestStreak}',
          label: 'Best streak',
        ),
        _StatTile(
          icon: Icons.track_changes_rounded,
          color: AppColors.success,
          value: '${p.todayXp}/${p.dailyGoal}',
          label: 'XP today',
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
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
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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

class _DailyGoalCard extends ConsumerWidget {
  const _DailyGoalCard({required this.p});

  final ProgressState p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            'Daily XP goal',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: p.goalProgress,
              minHeight: 10,
              backgroundColor: AppColors.border,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final goal in kDailyGoalOptions)
                ChoiceChip(
                  label: Text('$goal XP'),
                  selected: p.dailyGoal == goal,
                  onSelected: (_) =>
                      ref.read(progressProvider.notifier).setDailyGoal(goal),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Panel khusus testing: ubah HP, XP, streak, dan progress dengan satu ketukan.
class _DebugPanel extends ConsumerWidget {
  const _DebugPanel();

  Future<void> _confirmReset(BuildContext context, ProgressTool tool) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'XP, hearts, streak, achievements, and completed lessons '
          'will be reset.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) await tool.resetAll();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tools = ref.read(progressToolsProvider);

    return Card(
      elevation: 0,
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 2),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: const Icon(Icons.bug_report_outlined),
        title: const Text(
          'Debug tools (testing)',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: const Text('Change hearts, XP, streak, and progress'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ChipGroup(
            title: 'Hearts',
            actions: [
              ('+1', () => tools.addHearts(1)),
              ('-1', () => tools.addHearts(-1)),
              ('Full', () => tools.setHearts(kMaxHearts)),
              ('Empty (0)', () => tools.setHearts(0)),
            ],
          ),
          _ChipGroup(
            title: 'XP',
            actions: [
              ('+10', () => tools.addXp(10)),
              ('+50', () => tools.addXp(50)),
              ('+100', () => tools.addXp(100)),
              ('-50', () => tools.addXp(-50)),
            ],
          ),
          _ChipGroup(
            title: 'Streak',
            actions: [
              ('+1', () => tools.addStreak(1)),
              ('+7', () => tools.addStreak(7)),
              ('Reset', tools.resetStreak),
            ],
          ),
          _ChipGroup(
            title: 'Progress',
            actions: [
              ('Reach daily goal', tools.reachDailyGoal),
              ('Complete next lesson', tools.completeNextLesson),
              ('Unlock all lessons', tools.completeAllLessons),
              ('Reset all', () => _confirmReset(context, tools)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.title, required this.actions});

  final String title;
  final List<(String, Future<void> Function())> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in actions)
                ActionChip(label: Text(action.$1), onPressed: action.$2),
            ],
          ),
        ],
      ),
    );
  }
}
