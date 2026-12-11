import '../../../tags/domain/services/tag_normalizer.dart';
import '../../../tags/domain/services/tag_vocabulary.dart';
import '../entities/mood_entry.dart';
import '../entities/mood_history_import.dart';

/// Merges a history file into the device's entries. The device wins: a day it
/// already has keeps its mood, note, log time and tags. The only exceptions
/// fill in a missing note, and missing tags, when both have the same mood.
/// Nothing is ever deleted, and the tag limits never trim what is imported.
MoodHistoryImportPlan planMoodHistoryImport(
  MoodHistoryFile file,
  List<MoodEntry> deviceEntries,
) {
  final device = {
    for (final entry in deviceEntries) _day(entry.date): entry,
  };
  final names = _TagForms(TagVocabulary.fromEntries(deviceEntries));
  final additions = <MoodEntry>[];
  final noteCompletions = <MoodEntry>[];
  final tagCompletions = <MoodEntry>[];
  var kept = 0;

  for (final incoming in file.entries) {
    final current = device[_day(incoming.date)];
    if (current == null) {
      additions.add(incoming.copyWith(tags: names.formsOf(incoming.tags)));
      continue;
    }
    if (current.mood != incoming.mood) {
      kept++;
      continue;
    }
    final noteChanged = !_hasNote(current) && _hasNote(incoming);
    final tagsChanged = current.tags.isEmpty && incoming.tags.isNotEmpty;
    if (!noteChanged && !tagsChanged) {
      kept++;
      continue;
    }
    final completed = current.copyWith(
      note: noteChanged ? incoming.note : current.note,
      tags: tagsChanged ? names.formsOf(incoming.tags) : current.tags,
    );
    (noteChanged ? noteCompletions : tagCompletions).add(completed);
  }

  return MoodHistoryImportPlan(
    additions: additions,
    noteCompletions: noteCompletions,
    tagCompletions: tagCompletions,
    kept: kept,
    skipped: file.skipped,
  );
}

DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

bool _hasNote(MoodEntry entry) => entry.note?.trim().isNotEmpty ?? false;

/// The form a tag name is written with once imported: the one the device
/// already uses, else the first form the file brings.
class _TagForms {
  _TagForms(this._vocabulary);

  final TagVocabulary _vocabulary;
  final Map<String, String> _fromFile = {};

  List<String> formsOf(List<String> tags) {
    final result = <String>[];
    final seen = <String>{};
    for (final tag in tags) {
      final name = TagNormalizer.clean(tag);
      if (name == null) continue;
      final key = TagNormalizer.key(name);
      if (!seen.add(key)) continue;
      result.add(_vocabulary.canonical(name) ??
          _fromFile.putIfAbsent(key, () => name));
    }
    return result;
  }
}
