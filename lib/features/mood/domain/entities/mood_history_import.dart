import 'mood_entry.dart';

/// What was read from an exported history file.
class MoodHistoryFile {
  const MoodHistoryFile({required this.entries, required this.skipped});

  /// Valid entries, one per date, oldest first.
  final List<MoodEntry> entries;

  /// Entries of the file that cannot be imported (unknown mood, bad date...).
  final int skipped;
}

/// Why a file cannot be imported at all.
enum MoodHistoryImportError {
  /// Not a Mood Calendar history, or too big to be one.
  invalidFile,

  /// Written by a newer version of the app.
  newerVersion,
}

/// A rejected file. It deliberately keeps nothing of the cause: parse errors
/// quote the source text, which holds the user's notes.
class MoodHistoryImportException implements Exception {
  const MoodHistoryImportException(this.error);

  final MoodHistoryImportError error;

  @override
  String toString() => 'MoodHistoryImportException(${error.name})';
}

/// What importing a file would do to the entries on the device.
class MoodHistoryImportPlan {
  const MoodHistoryImportPlan({
    required this.additions,
    required this.noteCompletions,
    this.tagCompletions = const [],
    required this.kept,
    required this.skipped,
  });

  /// Entries of days the device has nothing for.
  final List<MoodEntry> additions;

  /// Device entries, with the note of the file added.
  final List<MoodEntry> noteCompletions;

  /// Device entries, with the tags of the file added. A day that needed both
  /// its note and its tags completed appears only in [noteCompletions].
  final List<MoodEntry> tagCompletions;

  /// Days of the file that stay as they are on the device.
  final int kept;

  /// Entries of the file that cannot be imported.
  final int skipped;

  List<MoodEntry> get writes =>
      [...additions, ...noteCompletions, ...tagCompletions];

  bool get hasChanges =>
      additions.isNotEmpty ||
      noteCompletions.isNotEmpty ||
      tagCompletions.isNotEmpty;
}
