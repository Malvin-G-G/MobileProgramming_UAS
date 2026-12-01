import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/home/screen/extra_screens.dart';
import 'package:uas_duolingo/feature/home/widgets/learning_path.dart';
import 'package:uas_duolingo/feature/home/widgets/stats_header.dart';
import 'package:uas_duolingo/feature/languages/language_select/models/language.dart';
import 'package:uas_duolingo/feature/languages/language_select/providers/language_provider.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';
import 'package:uas_duolingo/feature/profile/screen/profile_screen.dart';
import 'package:uas_duolingo/feature/achievement/widgets/achievement_watcher.dart';
import 'package:uas_duolingo/feature/statistic/statistics_screen.dart';
import 'package:uas_duolingo/feature/leaderboard/leaderboard_bubble.dart';
import 'package:uas_duolingo/feature/leaderboard/leaderboard_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final language = languageByCode(ref.watch(selectedLanguageProvider));
    final progress = ref.watch(progressProvider).value;
    final pages = [
      Column(
        children: [
          StatsHeader(
            leading: _LanguageBadge(language: language),
            xp: progress?.xp ?? 0,
            hearts: progress?.hearts ?? 0,
            level: progress?.level ?? 1,
            streak: progress?.currentStreak ?? 0,
            streakActive: progress?.studiedToday ?? false,
          ),
          const Divider(height: 1, color: AppColors.border),
          const Expanded(child: LearningPath()),
        ],
      ),
      const VocabularyScreen(),
      const StatisticsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      endDrawer: const LeaderboardDrawer(),
      body: SafeArea(
        child: AchievementWatcher(
          child: Stack(
            children: [
              IndexedStack(index: _tab, children: pages),
              const LeaderboardBubble(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Dictionary',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _LanguageBadge extends StatelessWidget {
  const _LanguageBadge({required this.language});
  final Language? language;

  @override
  Widget build(BuildContext context) {
    final flag = language?.flag;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        (flag != null && flag.isNotEmpty)
            ? Text(flag, style: const TextStyle(fontSize: 28))
            : const Icon(Icons.public, size: 28),
        const SizedBox(width: 5),
        Text(
          language?.name ?? 'language',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
