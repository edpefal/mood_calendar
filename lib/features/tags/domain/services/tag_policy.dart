import 'tag_normalizer.dart';

/// Why a tag could not be added.
enum TagBlock { dayFull }

/// The tag limits. They only stop *adding*: removing, renaming and deleting
/// are never limited, and nothing that already exists is trimmed or hidden
/// (the same rule as `unlocked` for moods).
class TagPolicy {
  const TagPolicy({required this.isPremium});

  final bool isPremium;

  static const int freeTagsPerDay = 2;
  static const int premiumTagsPerDay = 5;

  int get tagsPerDay => isPremium ? premiumTagsPerDay : freeTagsPerDay;

  /// Null when [name] can be added to a day that carries [dayTags]. The limit
  /// stops adding to a day that already has as many tags as the limit (or
  /// more); a tag the day already has is never blocked. How many different
  /// names exist is not limited.
  TagBlock? blockFor({required String name, required List<String> dayTags}) {
    if (dayTags.any((tag) => TagNormalizer.sameTag(tag, name))) return null;
    if (dayTags.length >= tagsPerDay) return TagBlock.dayFull;
    return null;
  }
}
