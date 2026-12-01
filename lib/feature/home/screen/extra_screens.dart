import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/shared_prefs_provider.dart';
import '../../../core/sound/sound_service.dart';
import '../../languages/language_select/providers/language_provider.dart';
import '../../lesson/data/lesson_catalog.dart';
import '../../progress/providers/progress_provider.dart';

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});
  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  String query = '';
  bool showFavorites = false;
  final Set<String> favorites = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final saved = ref.read(sharedPrefsProvider).getStringList('vocab_favorites') ?? [];
      if (mounted) setState(() => favorites.addAll(saved));
    });
  }

  @override
  Widget build(BuildContext context) {
    final code = ref.watch(selectedLanguageProvider) ?? 'en';
    final words = courseCatalog.expand((u) => u.lessons).where((l) => !l.isReview).expand((l) => l.words);
    final filtered = words.where((w) {
      final target = code == 'jp' ? w.ja : w.en;
      final meaning = code == 'jp' ? w.en : w.ind;
      if (showFavorites && !favorites.contains('$target|$meaning')) return false;
      return '$target $meaning'.toLowerCase().contains(query.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Kamus kosakata')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('All'), icon: Icon(Icons.menu_book)),
            ButtonSegment(value: true, label: Text('Favorites'), icon: Icon(Icons.favorite)),
          ],
          selected: {showFavorites},
          onSelectionChanged: (v) {
            SoundService.play('tap');
            setState(() => showFavorites = v.first);
          },
        )),
        Padding(padding: const EdgeInsets.all(16), child: TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Cari kosakata...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
          onChanged: (v) => setState(() => query = v),
        )),
        Expanded(child: filtered.isEmpty && showFavorites ? const Center(child: Text('No favorites found.')) : ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: filtered.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final w = filtered[i];
            final target = code == 'jp' ? w.ja : w.en;
            final meaning = code == 'jp' ? w.en : w.ind;
            final key = '$target|$meaning';
            final saved = favorites.contains(key);
            return ListTile(title: Text(target, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(meaning), trailing: IconButton(
              icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? Colors.red : null),
              onPressed: () async {
                setState(() => saved ? favorites.remove(key) : favorites.add(key));
                if (!saved) SoundService.play('favorite');
                await ref.read(sharedPrefsProvider).setStringList('vocab_favorites', favorites.toList());
              },
            ));
          },
        )),
      ]),
    );
  }
}
