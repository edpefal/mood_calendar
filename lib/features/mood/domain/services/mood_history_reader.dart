import '../entities/mood_history_import.dart';

/// Files bigger than this are not read.
const maxMoodHistoryImportBytes = 10 * 1024 * 1024;

abstract class MoodHistoryReader {
  /// Throws [MoodHistoryImportException] when [bytes] cannot be imported.
  MoodHistoryFile read(List<int> bytes);
}
