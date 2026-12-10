import '../../../mood/domain/entities/mood_entry.dart';
import '../../../mood/domain/repositories/mood_repository.dart';
import '../services/tag_normalizer.dart';
import '../services/tag_vocabulary.dart';

/// What a rename did.
class TagRenameResult {
  const TagRenameResult({required this.days, required this.merged});

  /// Days whose tags changed.
  final int days;

  /// The new name already existed, so two tags became one.
  final bool merged;
}

/// Renames or deletes a tag everywhere it is used. There is no catalog: the
/// tag lives in the entries, so each operation rewrites the entries that carry
/// it, in one batch, after reading what is stored right now (the watch can
/// write meanwhile). Entries are never deleted, and the limits never apply.
class TagMaintenanceUseCase {
  TagMaintenanceUseCase(this._repository);

  final MoodRepository _repository;

  Future<int> daysUsing(String name) async {
    final entries = await _repository.getMoods();
    return entries.where((e) => _carries(e, name)).length;
  }

  /// True when renaming [from] to [to] would join two existing tags.
  Future<bool> wouldMerge(String from, String to) async {
    final target = TagNormalizer.clean(to);
    if (target == null || TagNormalizer.sameTag(from, target)) return false;
    final vocabulary = TagVocabulary.fromEntries(await _repository.getMoods());
    return vocabulary.contains(target);
  }

  Future<TagRenameResult> rename(String from, String to) async {
    final target = TagNormalizer.clean(to);
    if (target == null) return const TagRenameResult(days: 0, merged: false);
    final entries = await _repository.getMoods();
    final vocabulary = TagVocabulary.fromEntries(entries);
    final sameName = TagNormalizer.sameTag(from, target);
    final merged = !sameName && vocabulary.contains(target);
    final newForm =
        sameName ? target : (vocabulary.canonical(target) ?? target);

    final changed = <MoodEntry>[];
    for (final entry in entries) {
      if (!_carries(entry, from)) continue;
      final tags = <String>[];
      final seen = <String>{};
      for (final tag in entry.tags) {
        final replacement = TagNormalizer.sameTag(tag, from) ? newForm : tag;
        if (seen.add(TagNormalizer.key(replacement))) tags.add(replacement);
      }
      changed.add(entry.copyWith(tags: tags));
    }
    if (changed.isNotEmpty) await _repository.saveMoods(changed);
    return TagRenameResult(days: changed.length, merged: merged);
  }

  /// Removes the tag from every entry; returns how many days changed.
  Future<int> delete(String name) async {
    final entries = await _repository.getMoods();
    final changed = [
      for (final entry in entries)
        if (_carries(entry, name))
          entry.copyWith(tags: [
            for (final tag in entry.tags)
              if (!TagNormalizer.sameTag(tag, name)) tag,
          ]),
    ];
    if (changed.isNotEmpty) await _repository.saveMoods(changed);
    return changed.length;
  }

  bool _carries(MoodEntry entry, String name) =>
      entry.tags.any((tag) => TagNormalizer.sameTag(tag, name));
}
