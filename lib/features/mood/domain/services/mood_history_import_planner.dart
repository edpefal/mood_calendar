import '../entities/mood_entry.dart';
import '../entities/mood_history_import.dart';

/// Merges a history file into the device's entries. The device wins: a day it
/// already has keeps its mood, note and log time. The only exception fills in
/// a missing note when both have the same mood. Nothing is ever deleted.
MoodHistoryImportPlan planMoodHistoryImport(
  MoodHistoryFile file,
  List<MoodEntry> deviceEntries,
) {
  final device = {
    for (final entry in deviceEntries) _day(entry.date): entry,
  };
  final additions = <MoodEntry>[];
  final noteCompletions = <MoodEntry>[];
  var kept = 0;

  for (final incoming in file.entries) {
    final current = device[_day(incoming.date)];
    if (current == null) {
      additions.add(incoming);
    } else if (current.mood == incoming.mood &&
        !_hasNote(current) &&
        _hasNote(incoming)) {
      noteCompletions.add(current.copyWith(note: incoming.note));
    } else {
      kept++;
    }
  }

  return MoodHistoryImportPlan(
    additions: additions,
    noteCompletions: noteCompletions,
    kept: kept,
    skipped: file.skipped,
  );
}

DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

bool _hasNote(MoodEntry entry) => entry.note?.trim().isNotEmpty ?? false;
