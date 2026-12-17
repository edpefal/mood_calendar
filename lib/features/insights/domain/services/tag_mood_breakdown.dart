import '../../../mood/domain/entities/mood_entry.dart';
import '../../../mood/domain/services/category_distribution.dart';
import '../../../mood/domain/services/entry_category.dart';
import '../../../tags/domain/services/tag_normalizer.dart';
import '../../../tags/domain/services/tag_vocabulary.dart';
import 'insights_thresholds.dart';

/// How the categories of the days with one tag compare with the days of the
/// same range without it.
class TagMoodStat {
  const TagMoodStat({
    required this.name,
    required this.days,
    required this.withTag,
    required this.withoutTag,
  });

  final String name;

  /// Days of the range that carry the tag.
  final int days;

  final List<CategoryShare> withTag;
  final List<CategoryShare> withoutTag;
}

/// Mood categories by tag over the last
/// [InsightsThresholds.tagMoodRangeDays] days. Only the category of each mood
/// is compared (ADR 0003): no score and never `intensity`.
class TagMoodBreakdown {
  const TagMoodBreakdown._();

  /// The most used tags that have enough days both with and without them,
  /// most days first and alphabetical on a tie. Empty when there is not
  /// enough data.
  static List<TagMoodStat> compute(
    Iterable<MoodEntry> entries,
    DateTime today,
  ) {
    final end = dayOf(today);
    final first = DateTime(
      end.year,
      end.month,
      end.day - (InsightsThresholds.tagMoodRangeDays - 1),
    );
    final inRange = [
      for (final entry in entries)
        if (categoryOfEntry(entry) != null &&
            !dayOf(entry.date).isBefore(first) &&
            !dayOf(entry.date).isAfter(end))
          entry,
    ];
    if (inRange.length < InsightsThresholds.minEntriesForTagMood) {
      return const [];
    }

    final stats = <TagMoodStat>[];
    for (final usage in TagVocabulary.fromEntries(inRange).usages) {
      final key = TagNormalizer.key(usage.name);
      final withTag = <MoodEntry>[];
      final withoutTag = <MoodEntry>[];
      for (final entry in inRange) {
        final tagged = entry.tags.any((t) => TagNormalizer.key(t) == key);
        (tagged ? withTag : withoutTag).add(entry);
      }
      if (withTag.length < InsightsThresholds.minDaysWithAndWithoutTag ||
          withoutTag.length < InsightsThresholds.minDaysWithAndWithoutTag) {
        continue;
      }
      stats.add(TagMoodStat(
        name: usage.name,
        days: withTag.length,
        withTag: CategoryDistribution.compute(withTag),
        withoutTag: CategoryDistribution.compute(withoutTag),
      ));
      if (stats.length == InsightsThresholds.maxTagsInTagMood) break;
    }
    return stats;
  }
}
