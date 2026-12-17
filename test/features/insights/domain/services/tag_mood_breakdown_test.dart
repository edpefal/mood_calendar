import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/features/insights/domain/services/insights_thresholds.dart';
import 'package:mood_calendar/features/insights/domain/services/tag_mood_breakdown.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_category.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/mood/domain/services/category_distribution.dart';

import '../../../../support/entry_fixtures.dart';

void main() {
  final today = DateTime(2026, 11, 14);

  DateTime daysAgo(int days) => DateTime(2026, 11, 14 - days);

  /// One entry per day, going back from today: entry `i` is `i` days old.
  List<MoodEntry> days(
    int count, {
    String Function(int i)? mood,
    List<String> Function(int i)? tags,
    int Function(int i)? intensity,
  }) =>
      [
        for (var i = 0; i < count; i++)
          entryOn(daysAgo(i), mood?.call(i) ?? calm,
                  intensity: intensity?.call(i) ?? 1)
              .copyWith(tags: tags?.call(i) ?? const []),
      ];

  Map<MoodCategory, int> percents(List<CategoryShare> shares) => {
        for (final share in shares) share.category: share.percent,
      };

  test('the thresholds of the card', () {
    expect(InsightsThresholds.tagMoodRangeDays, 90);
    expect(InsightsThresholds.minDaysWithAndWithoutTag, 4);
    expect(InsightsThresholds.minEntriesForTagMood, 14);
    expect(InsightsThresholds.maxTagsInTagMood, 5);
  });

  test('splits the categories of the days with and without the tag', () {
    // 20 days, the first 6 tagged: 4 Positive and 2 Peaceful. The other 14
    // are 7 Neutral and 7 Hard.
    final result = TagMoodBreakdown.compute(
      days(
        20,
        mood: (i) => i < 4
            ? happy
            : i < 6
                ? calm
                : i < 13
                    ? neutral
                    : sad,
        tags: (i) => i < 6 ? ['Exercise'] : const [],
      ),
      today,
    );

    expect(result, hasLength(1));
    final stat = result.single;
    expect(stat.name, 'Exercise');
    expect(stat.days, 6);
    expect(percents(stat.withTag), {
      MoodCategory.positive: 67,
      MoodCategory.peaceful: 33,
    });
    expect(percents(stat.withoutTag), {
      MoodCategory.neutral: 50,
      MoodCategory.hard: 50,
    });
  });

  test('shows five tags, most days first and alphabetical on a tie', () {
    // Seven tags that all qualify, with these many days each.
    const counts = {
      'Gym': 9,
      'walk': 8,
      'Zumba': 6,
      'Árbol': 6,
      'beach': 6,
      'Work': 5,
      'Yoga': 4,
    };
    final result = TagMoodBreakdown.compute(
      days(
        20,
        tags: (i) => [
          for (final entry in counts.entries)
            if (i < entry.value) entry.key,
        ],
      ),
      today,
    );

    // Accents and capitals do not change the alphabetical order.
    expect(
      [for (final stat in result) stat.name],
      ['Gym', 'walk', 'Árbol', 'beach', 'Zumba'],
    );
    expect([for (final stat in result) stat.days], [9, 8, 6, 6, 6]);
  });

  test('a tag needs four days with it and four without', () {
    final result = TagMoodBreakdown.compute(
      days(
        20,
        tags: (i) => [
          if (i < 18) 'AlmostAlways', // only 2 days without
          if (i < 3) 'Rare', // only 3 days with
          if (i < 4) 'FourWith', // exactly 4 days with
          if (i < 16) 'FourWithout', // exactly 4 days without
        ],
      ),
      today,
    );

    expect(
      [for (final stat in result) stat.name],
      ['FourWithout', 'FourWith'],
    );
  });

  test('needs fourteen entries in the range', () {
    List<MoodEntry> tagged(int count) =>
        days(count, tags: (i) => i < 6 ? ['Gym'] : const []);

    expect(TagMoodBreakdown.compute(tagged(13), today), isEmpty);
    expect(TagMoodBreakdown.compute(tagged(14), today), hasLength(1));
  });

  test('looks only at the last 90 days, today included', () {
    final entries = [
      // 14 recent entries, 3 of them tagged.
      ...days(14, tags: (i) => i < 3 ? ['Gym'] : const []),
      // The fourth tagged day sits exactly on the edge of the range.
      entryOn(daysAgo(89), calm).copyWith(tags: ['Gym']),
      // One day past the range and one in the future: both ignored.
      entryOn(daysAgo(90), calm).copyWith(tags: ['Gym']),
      entryOn(daysAgo(-1), calm).copyWith(tags: ['Gym']),
    ];

    final result = TagMoodBreakdown.compute(entries, today);

    expect(result.single.days, 4);
    expect(percents(result.single.withoutTag), {MoodCategory.peaceful: 100});
  });

  test('a time of day does not push an entry out of the range', () {
    final entries = [
      ...days(14, tags: (i) => i < 3 ? ['Gym'] : const []),
      entryOn(DateTime(2026, 11, 14 - 89, 23, 59), calm)
          .copyWith(tags: ['Gym']),
    ];

    final result = TagMoodBreakdown.compute(
      entries,
      DateTime(2026, 11, 14, 0, 1),
    );

    expect(result.single.days, 4);
  });

  test('entries with an unknown mood count for nothing', () {
    const unknown = 'assets/icon/not_a_mood.svg';
    // 13 known entries plus an unknown one do not reach the 14 needed.
    final short = [
      ...days(13, tags: (i) => i < 6 ? ['Gym'] : const []),
      entryOn(daysAgo(20), unknown).copyWith(tags: ['Gym']),
    ];
    expect(TagMoodBreakdown.compute(short, today), isEmpty);

    final enough = [
      ...days(14, tags: (i) => i < 6 ? ['Gym'] : const []),
      entryOn(daysAgo(20), unknown).copyWith(tags: ['Gym']),
    ];
    expect(TagMoodBreakdown.compute(enough, today).single.days, 6);
  });

  test('different spellings are one tag, counted once a day', () {
    final result = TagMoodBreakdown.compute(
      days(
        20,
        tags: (i) => [
          if (i < 3) 'Cafe',
          if (i >= 3 && i < 6) 'café',
          if (i == 0) 'CAFÉ',
        ],
      ),
      today,
    );

    // The name is the one of the oldest day, as in the tag sheet.
    expect(result.single.name, 'café');
    expect(result.single.days, 6);
  });

  test('without tags there is nothing to show', () {
    expect(TagMoodBreakdown.compute(days(30), today), isEmpty);
    expect(TagMoodBreakdown.compute(const [], today), isEmpty);
  });
}
