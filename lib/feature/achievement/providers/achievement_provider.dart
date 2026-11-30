import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/providers/shared_prefs_provider.dart';
import 'package:uas_duolingo/feature/achievement/achievement.dart';
import 'package:uas_duolingo/feature/auth/providers/auth_provider.dart';
import 'package:uas_duolingo/feature/progress/data/progress_repository.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';

String _key(int userId) => 'achievements_${userId}_list';

/// Id pencapaian yang sudah terbuka untuk user yang sedang login.
final unlockedAchievementsProvider = Provider<Set<String>>((ref) {
  ref.watch(progressProvider); // hitung ulang saat progress berubah
  final id = ref.watch(authProvider).value?.id;
  if (id == null) return <String>{};
  final saved = ref.watch(sharedPrefsProvider).getStringList(_key(id));
  return (saved ?? <String>[]).toSet();
});

/// Cek progress terbaru, simpan pencapaian yang baru terbuka,
/// lalu kembalikan daftarnya. Pemanggilan pertama (belum ada data tersimpan)
/// disimpan diam-diam supaya user lama tidak kebanjiran popup.
List<Achievement> syncAchievements(WidgetRef ref, ProgressState p) {
  final id = ref.read(authProvider).value?.id;
  if (id == null) return const [];

  final prefs = ref.read(sharedPrefsProvider);
  final saved = prefs.getStringList(_key(id));
  final known = (saved ?? <String>[]).toSet();
  final fresh = allAchievements
      .where((a) => !known.contains(a.id) && a.isMet(p))
      .toList();

  if (saved != null && fresh.isEmpty) return const [];

  prefs.setStringList(_key(id), [...known, ...fresh.map((a) => a.id)]);
  ref.invalidate(unlockedAchievementsProvider);
  return saved == null ? const [] : fresh;
}