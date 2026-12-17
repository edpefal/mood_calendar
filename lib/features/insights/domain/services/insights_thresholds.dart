/// Minimum amount of data before a card draws anything. Below these the card
/// shows its "not enough data" state instead of a chart that says nothing.
/// Kept in one place so they can be tuned after trying the app with real use.
class InsightsThresholds {
  const InsightsThresholds._();

  /// Entries needed in the chosen trend range.
  static const minEntriesPerTrendRange = 2;

  /// Entries needed on a weekday for its bar to show.
  static const minEntriesPerWeekday = 2;

  /// Entries needed in total for the weekday card to show anything.
  static const minEntriesForWeekdayProfile = 14;

  /// Days the tags card looks back, today included.
  static const tagMoodRangeDays = 90;

  /// Days a tag needs both with and without it to be compared.
  static const minDaysWithAndWithoutTag = 4;

  /// Entries needed in the range for the tags card to show anything.
  static const minEntriesForTagMood = 14;

  /// Tags the card shows at most, the most used first.
  static const maxTagsInTagMood = 5;
}
