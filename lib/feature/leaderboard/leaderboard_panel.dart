import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/database/app_database.dart';
import 'package:uas_duolingo/core/providers/shared_prefs_provider.dart';
import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/auth/providers/auth_provider.dart';
import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';
import 'package:uas_duolingo/feature/progress/domain/streak_logic.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';

class LeaderEntry {
  const LeaderEntry({
    required this.name,
    required this.xp,
    required this.lessons,
    required this.streak,
    this.isMe = false,
    this.isDemo = false,
  });

  final String name;
  final int xp;
  final int lessons;
  final int streak;
  final bool isMe;
  final bool isDemo; // rival contoh, bukan akun nyata

  int get level => xp ~/ kXpPerLevel + 1;
}

// Rival contoh supaya papan peringkat tidak sepi saat demo.
const List<(String, int)> _demoRivals = [
  ('person 1', 420),
  ('person 2', 360),
  ('person 3', 300),
  ('person 4', 240),
  ('person 5', 180),
  ('person 6', 130),
  ('person 7', 90),
  ('person 8', 50),
  ('person 9', 20),
];

/// Tampilkan rival demo atau tidak (tersimpan di perangkat).
class ShowDemoRivalsNotifier extends Notifier<bool> {
  static const String _key = 'leaderboard_show_demo';

  @override
  bool build() => ref.watch(sharedPrefsProvider).getBool(_key) ?? true;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPrefsProvider).setBool(_key, state);
  }
}

final showDemoRivalsProvider =
    NotifierProvider<ShowDemoRivalsNotifier, bool>(ShowDemoRivalsNotifier.new);

/// Semua akun yang pernah dibuat di perangkat ini (dibaca langsung dari
/// database) + rival demo, diurutkan dari XP terbanyak.
final leaderboardProvider = FutureProvider<List<LeaderEntry>>((ref) async {
  final me = ref.watch(authProvider).value;
  ref.watch(progressProvider); // muat ulang saat XP berubah

  final db = await ref.read(appDatabaseProvider).database;
  final rows = await db.rawQuery('''
    SELECT u.id, u.username, u.xp, u.streak, u.last_active_date,
           (SELECT COUNT(DISTINCT lp.lesson_id)
              FROM lesson_progress lp
             WHERE lp.user_id = u.id) AS lessons
      FROM users u
  ''');

  final now = DateTime.now();
  final entries = <LeaderEntry>[
    for (final r in rows)
      LeaderEntry(
        name: r['username'] as String,
        xp: r['xp'] as int,
        lessons: (r['lessons'] as int?) ?? 0,
        streak: displayStreak(
          stored: (r['streak'] as int?) ?? 0,
          lastActive: r['last_active_date'] as String?,
          now: now,
        ),
        isMe: r['id'] == me?.id,
      ),
    for (final d in _demoRivals)
      LeaderEntry(
        name: d.$1,
        xp: d.$2,
        lessons: d.$2 ~/ 25,
        streak: 0,
        isDemo: true,
      ),
  ];
  entries.sort((a, b) {
    final byXp = b.xp.compareTo(a.xp);
    return byXp != 0 ? byXp : a.name.compareTo(b.name);
  });
  return entries;
});

/// Peringkat user yang sedang login (null kalau belum dimuat).
final myRankProvider = Provider<int?>((ref) {
  final all = ref.watch(leaderboardProvider).value;
  final showDemo = ref.watch(showDemoRivalsProvider);
  if (all == null) return null;
  final entries = all.where((e) => showDemo || !e.isDemo).toList();
  final index = entries.indexWhere((e) => e.isMe);
  return index < 0 ? null : index + 1;
});

const Color _gold = AppColors.accent;
const Color _silver = Color(0xFFB8B5C9);
const Color _bronze = Color(0xFFCD7F32);

/// Panel peringkat yang keluar dari sisi kanan layar (end drawer).
class LeaderboardDrawer extends StatelessWidget {
  const LeaderboardDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Drawer(
      width: math.min(width * 0.9, 400),
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(28)),
      ),
      child: const SafeArea(child: LeaderboardPanel()),
    );
  }
}

class LeaderboardPanel extends ConsumerWidget {
  const LeaderboardPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(leaderboardProvider);
    final showDemo = ref.watch(showDemoRivalsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
          child: Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: AppColors.accentDark),
              const SizedBox(width: 8),
              const Text(
                'Leaderboard',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              IconButton(
                tooltip:
                    showDemo ? 'Hide rivals' : 'Show rivals',
                icon: Icon(showDemo ? Icons.smart_toy : Icons.smart_toy_outlined),
                onPressed: () =>
                    ref.read(showDemoRivalsProvider.notifier).toggle(),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        Expanded(
          child: board.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Failed to load: $e')),
            data: (all) {
              final accounts = all.where((e) => !e.isDemo).length;
              final entries = all.where((e) => showDemo || !e.isDemo).toList();
              final myIndex = entries.indexWhere((e) => e.isMe);

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(leaderboardProvider);
                  await ref.read(leaderboardProvider.future);
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (myIndex >= 0)
                      _MyRankCard(rank: myIndex + 1, entry: entries[myIndex]),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_alt_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '$accounts detected in this device',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < entries.length; i++)
                      _RankRow(rank: i + 1, entry: entries[i]),
                    const SizedBox(height: 8),
                    const Text(
                      'scroll down to refresh. ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MyRankCard extends StatelessWidget {
  const _MyRankCard({required this.rank, required this.entry});

  final int rank;
  final LeaderEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.leaderboard_rounded, color: Colors.white, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your rank',
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  '#$rank',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${entry.xp} XP',
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.entry});

  final int rank;
  final LeaderEntry entry;

  Color? get _medal => switch (rank) {
        1 => _gold,
        2 => _silver,
        3 => _bronze,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final medal = _medal;
    final detail = entry.isDemo
        ? 'LV ${entry.level}  •  dummy'
        : 'LV ${entry.level}  •  ${entry.lessons} lesson  •  streak ${entry.streak}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: entry.isMe
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: entry.isMe ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: medal != null
                ? Icon(Icons.emoji_events_rounded, color: medal)
                : Text(
                    '$rank',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.textSecondary,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 18,
            backgroundColor:
                entry.isMe ? AppColors.primary : AppColors.disabled,
            child: Text(
              entry.name.isEmpty ? '?' : entry.name[0].toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: entry.isMe ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.isMe ? '${entry.name} (YOU)' : entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.xp} XP',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.accentDark,
            ),
          ),
        ],
      ),
    );
  }
}