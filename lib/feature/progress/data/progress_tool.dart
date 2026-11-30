import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'package:uas_duolingo/core/database/app_database.dart';
import 'package:uas_duolingo/core/providers/shared_prefs_provider.dart';
import 'package:uas_duolingo/feature/auth/providers/auth_provider.dart';
import 'package:uas_duolingo/feature/languages/language_select/providers/language_provider.dart';
import 'package:uas_duolingo/feature/lesson/data/lesson_catalog.dart';
import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';
import 'package:uas_duolingo/feature/progress/domain/streak_logic.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';

class ProgressTool {
  ProgressTool(this._ref);
  final Ref _ref;

  int? get _userId=>_ref.read(authProvider).value?.id;

  ProgressState get _state =>
    _ref.read(progressProvider).value ?? ProgressState.initial();

  Future<Database> get _db => _ref.read(appDatabaseProvider).database;

  Future<void> _refresh() async {
    await _ref.read(progressProvider.notifier).reload();
  }

  Future<void> _updateUser(Map<String, Object?> values) async {
    final id = _userId;
    if(id == null) return;
    final db = await _db;
    await db.update('users', values, where: 'id = ?', whereArgs: [id]);
    await _refresh();
  }

  // manipulate exp feature
  Future<void> addXp(int amount, {bool daily = true}) async {
    final id = _userId;
    if (id == null) return;
    final db = await _db;
    await db.rawUpdate(
      'UPDATE users SET xp = MAX(0, xp + ?) WHERE id = ?',
      [amount, id],
    );
    if (daily && amount > 0) {
      final today = dayKey(DateTime.now());
      final rows = await db.query(
        'daily_xp',
        columns: ['xp'],
        where: 'user_id = ? AND day = ?',
        whereArgs: [id, today],
        limit: 1,
      );
      if (rows.isEmpty) {
        await db.insert('daily_xp', {'user_id': id, 'day': today, 'xp': amount});
      } else {
        await db.update(
          'daily_xp',
          {'xp': (rows.first['xp'] as int) + amount},
          where: 'user_id = ? AND day = ?',
          whereArgs: [id, today],
        );
      }
    }
    await _refresh();
  }

  Future<void> reachDailyGoal() async {
    final missing = _state.dailyGoal - _state.todayXp;
    if (missing > 0) await addXp(missing);
  }

  // HP ver
  Future<void> setHearts(int hearts) {
    final value = math.max(0, math.min(kMaxHearts, hearts));
    return _updateUser({
      'hearts': value,
      'hearts_updated_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> addHearts(int delta) => setHearts(_state.hearts + delta);

  // Streak ver
  Future<void> addStreak(int delta) {
    final s = _state;
    final next = math.max(0, s.streak + delta);
    return _updateUser({
      'streak': next,
      'longest_streak': math.max(s.longestStreak, next),
      'last_active_date': dayKey(DateTime.now()),
    });
  }

  Future<void> resetStreak() =>
    _updateUser({'streak': 0, 'last_active_date': null});

  // Lesson ver
    Iterable<String> get _allLessonIds =>
      courseCatalog.expand((u) => u.lessons).map((l) => l.id);

  Future<void> completeNextLesson() async {
    final done = _state.completed;
    final next = _allLessonIds.where((id) => !done.contains(id));
    if (next.isEmpty) return;
    await _markCompleted([next.first]);
  }

  Future<void> completeAllLessons() => _markCompleted(_allLessonIds.toList());

  Future<void> _markCompleted(List<String> lessonIds) async {
    final id = _userId;
    if (id == null) return;
    final language = _ref.read(selectedLanguageProvider) ?? '';
    final now = DateTime.now().millisecondsSinceEpoch;
    final db = await _db;
    final batch = db.batch();
    for (final lessonId in lessonIds) {
      batch.insert(
        'lesson_progress',
        {
          'user_id': id,
          'language_code': language,
          'lesson_id': lessonId,
          'best_score': 100,
          'completed_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
    await _refresh();
  }

  // Reset
  Future<void> resetAll() async {
    final id = _userId;
    if (id == null) return;
    final db = await _db;
    await db.delete('lesson_progress', where: 'user_id = ?', whereArgs: [id]);
    await db.delete('daily_xp', where: 'user_id = ?', whereArgs: [id]);
    await db.update(
      'users',
      {
        'xp': 0,
        'hearts': kMaxHearts,
        'hearts_updated_at': DateTime.now().millisecondsSinceEpoch,
        'streak': 0,
        'longest_streak': 0,
        'last_active_date': null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    final prefs = _ref.read(sharedPrefsProvider);
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('achievements_${id}_') ||
          key.startsWith('quests_${id}_')) {
        await prefs.remove(key);
      }
    }
    await _refresh();
  }
}

final progressToolsProvider = Provider<ProgressTool>(
  (ref) => ProgressTool(ref),
);