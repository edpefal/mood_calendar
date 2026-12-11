import '../../../mood/domain/entities/mood_entry.dart';
import 'tag_normalizer.dart';

/// One tag of the user's vocabulary and how many entries use it.
class TagUsage {
  const TagUsage(this.name, this.count);

  final String name;
  final int count;
}

/// The names in use across the entries: there is no separate catalog, so a tag
/// that no entry carries does not exist. The name keeps the form it was first
/// written with (the oldest entry that uses it).
class TagVocabulary {
  const TagVocabulary._(this.usages);

  /// Most used first, ties broken alphabetically.
  final List<TagUsage> usages;

  factory TagVocabulary.fromEntries(Iterable<MoodEntry> entries) {
    final byDate = entries.toList()..sort((a, b) => a.date.compareTo(b.date));
    final names = <String, String>{};
    final counts = <String, int>{};
    for (final entry in byDate) {
      final seen = <String>{};
      for (final tag in entry.tags) {
        final key = TagNormalizer.key(tag);
        if (key.isEmpty || !seen.add(key)) continue;
        names.putIfAbsent(key, () => tag);
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }
    final usages = [
      for (final key in names.keys) TagUsage(names[key]!, counts[key]!),
    ]..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        if (byCount != 0) return byCount;
        return TagNormalizer.key(a.name).compareTo(TagNormalizer.key(b.name));
      });
    return TagVocabulary._(usages);
  }

  int get size => usages.length;

  List<String> get names => [for (final usage in usages) usage.name];

  bool contains(String name) =>
      usages.any((u) => TagNormalizer.sameTag(u.name, name));

  /// The stored form of [name] when the vocabulary already has it, else null.
  String? canonical(String name) {
    for (final usage in usages) {
      if (TagNormalizer.sameTag(usage.name, name)) return usage.name;
    }
    return null;
  }

  int usageOf(String name) {
    for (final usage in usages) {
      if (TagNormalizer.sameTag(usage.name, name)) return usage.count;
    }
    return 0;
  }

  /// The order of the tag sheet: the day's own tags in the order they were
  /// chosen, then the rest by use. Suggestions are appended by the caller.
  List<String> orderedFor(List<String> dayTags) {
    final day = [
      for (final tag in dayTags) canonical(tag) ?? tag,
    ];
    final dayKeys = {for (final tag in day) TagNormalizer.key(tag)};
    return [
      ...day,
      for (final usage in usages)
        if (!dayKeys.contains(TagNormalizer.key(usage.name))) usage.name,
    ];
  }
}
