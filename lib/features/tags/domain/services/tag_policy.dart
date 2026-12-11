import 'tag_normalizer.dart';
import 'tag_vocabulary.dart';

/// Why a tag could not be added.
enum TagBlock { dayFull, vocabularyFull }

/// The tag limits. They only stop *adding*: removing, renaming and deleting
/// are never limited, and nothing that already exists is trimmed or hidden
/// (the same rule as `unlocked` for moods).
class TagPolicy {
  const TagPolicy({required this.isPremium});

  final bool isPremium;

  static const int freeTagsPerDay = 2;
  static const int freeVocabulary = 10;
  static const int premiumTagsPerDay = 5;
  static const int premiumVocabulary = 30;

  int get tagsPerDay => isPremium ? premiumTagsPerDay : freeTagsPerDay;
  int get vocabularyLimit => isPremium ? premiumVocabulary : freeVocabulary;

  /// Null when [name] can be added to a day that carries [dayTags]. The day
  /// limit stops adding to a day that already has as many tags as the limit
  /// (or more). The vocabulary limit stops only a name that is not in use yet.
  TagBlock? blockFor({
    required String name,
    required List<String> dayTags,
    required TagVocabulary vocabulary,
  }) {
    if (dayTags.any((tag) => TagNormalizer.sameTag(tag, name))) return null;
    if (dayTags.length >= tagsPerDay) return TagBlock.dayFull;
    if (!vocabulary.contains(name) && vocabulary.size >= vocabularyLimit) {
      return TagBlock.vocabularyFull;
    }
    return null;
  }
}
