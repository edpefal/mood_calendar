import 'package:freezed_annotation/freezed_annotation.dart';

part 'mood_entry.freezed.dart';
part 'mood_entry.g.dart';

@freezed
class MoodEntry with _$MoodEntry {
  const factory MoodEntry({
    required DateTime date,
    required String mood,
    String? note,
    required int intensity,

    /// When the entry was recorded (device-local time). Null for entries saved
    /// before it existed; the repository keeps it while the mood is unchanged.
    DateTime? loggedAt,

    /// Day tags in the order they were chosen. Empty for entries saved before
    /// they existed. Every path that rewrites an entry must carry them over.
    @Default(<String>[]) List<String> tags,
  }) = _MoodEntry;

  factory MoodEntry.fromJson(Map<String, dynamic> json) =>
      _$MoodEntryFromJson(json);
}
