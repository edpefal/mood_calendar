import '../entities/mood_entry.dart';

abstract class MoodRepository {
  Future<void> saveMood(MoodEntry entry);

  /// Writes several entries at once, replacing their days with exactly what is
  /// given: unlike [saveMood] it keeps nothing from a previous entry.
  Future<void> saveMoods(List<MoodEntry> entries);
  Future<List<MoodEntry>> getMoods();
  Future<List<MoodEntry>> getMoodsForMonth(DateTime month);
}
