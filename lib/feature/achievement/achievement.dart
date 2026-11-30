import 'package:flutter/material.dart';

import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';

class Achievement {
  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.target,
    required this.value,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int target;

  final int Function(ProgressState p) value;

  bool isMet(ProgressState p) => value(p) >= target;
}

final List<Achievement> allAchievements = [
  Achievement(
    id: 'first_lesson',
    title: 'First steps',
    description: 'Complete 1 lesson.',
    icon: Icons.flag_rounded,
    target: 1,
    value: (p) => p.completed.length,
  ),
  Achievement(
    id: 'five_lessons',
    title: 'Hard worker',
    description: 'Complete 5 lessons.',
    icon: Icons.menu_book_rounded,
    target: 5,
    value: (p) => p.completed.length,
  ),
  Achievement(
    id: 'ten_lessons',
    title: 'Bookworm',
    description: 'Complete 10 lessons.',
    icon: Icons.auto_stories_rounded,
    target: 10,
    value: (p) => p.completed.length,
  ),
  Achievement(
    id: 'xp_100',
    title: 'XP collector',
    description: 'Earn 100 XP.',
    icon: Icons.bolt_rounded,
    target: 100,
    value: (p) => p.xp,
  ),
  Achievement(
    id: 'xp_500',
    title: 'XP machine',
    description: 'Earn 500 XP.',
    icon: Icons.electric_bolt_rounded,
    target: 500,
    value: (p) => p.xp,
  ),
  Achievement(
    id: 'level_5',
    title: 'Level up',
    description: 'Reach level 5.',
    icon: Icons.military_tech_rounded,
    target: 5,
    value: (p) => p.level,
  ),
  Achievement(
    id: 'streak_3',
    title: 'Getting consistent',
    description: 'Reach a 3-day streak.',
    icon: Icons.local_fire_department_rounded,
    target: 3,
    value: (p) => p.longestStreak,
  ),
  Achievement(
    id: 'streak_7',
    title: 'Full week',
    description: 'Reach a 7-day streak.',
    icon: Icons.whatshot_rounded,
    target: 7,
    value: (p) => p.longestStreak,
  ),
  Achievement(
    id: 'daily_goal',
    title: 'Goal reached',
    description: 'Reach your daily XP goal.',
    icon: Icons.track_changes_rounded,
    target: 1,
    value: (p) => p.goalReached ? 1 : 0,
  ),
];