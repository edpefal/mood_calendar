import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/tags/domain/services/tag_normalizer.dart';
import 'package:mood_calendar/features/tags/domain/services/tag_policy.dart';
import 'package:mood_calendar/features/tags/domain/services/tag_vocabulary.dart';

MoodEntry entry(int day, List<String> tags) => MoodEntry(
      date: DateTime(2026, 12, day),
      mood: 'assets/icon/calm.svg',
      intensity: 2,
      tags: tags,
    );

void main() {
  group('TagNormalizer', () {
    test('trims and collapses whitespace', () {
      expect(TagNormalizer.clean('  Dos   palabras '), 'Dos palabras');
    });

    test('an empty name is not a tag', () {
      expect(TagNormalizer.clean('   '), isNull);
      expect(TagNormalizer.clean(''), isNull);
    });

    test('cuts a long name to 20 characters without dropping it', () {
      final cleaned =
          TagNormalizer.clean('Un nombre bastante largo de etiqueta');
      expect(cleaned!.length, lessThanOrEqualTo(TagNormalizer.maxLength));
      expect(cleaned, startsWith('Un nombre bastante'));
    });

    test('case and accents do not make a different tag', () {
      expect(TagNormalizer.sameTag('Gym', ' gym '), isTrue);
      expect(TagNormalizer.sameTag('GYM', 'gym'), isTrue);
      expect(TagNormalizer.sameTag('Café', 'cafe'), isTrue);
      expect(TagNormalizer.sameTag('Gym', 'Gimnasio'), isFalse);
    });

    test('does not unify ß with ss', () {
      expect(TagNormalizer.sameTag('Draußen', 'Draussen'), isFalse);
    });
  });

  group('TagVocabulary', () {
    test('is the set of names in use, most used first', () {
      final vocabulary = TagVocabulary.fromEntries([
        entry(1, ['Work']),
        entry(2, ['Work', 'Sleep']),
        entry(3, ['Coffee', 'Sleep', 'Work']),
      ]);

      expect(vocabulary.names, ['Work', 'Sleep', 'Coffee']);
      expect(vocabulary.usageOf('work'), 3);
      expect(vocabulary.size, 3);
    });

    test('ties break alphabetically', () {
      final vocabulary = TagVocabulary.fromEntries([
        entry(1, ['Zeta', 'Alfa']),
      ]);

      expect(vocabulary.names, ['Alfa', 'Zeta']);
    });

    test('keeps the form of the oldest entry and counts variants once', () {
      final vocabulary = TagVocabulary.fromEntries([
        entry(5, ['gym']),
        entry(2, ['Gym']),
      ]);

      expect(vocabulary.names, ['Gym']);
      expect(vocabulary.usageOf('GYM'), 2);
    });

    test('a tag no entry carries does not exist', () {
      final vocabulary = TagVocabulary.fromEntries([entry(1, const [])]);

      expect(vocabulary.size, 0);
      expect(vocabulary.contains('Work'), isFalse);
    });

    test('sheet order: the day first, then the rest by use', () {
      final vocabulary = TagVocabulary.fromEntries([
        for (var i = 1; i <= 9; i++) entry(i, ['Sleep']),
        for (var i = 10; i <= 12; i++) entry(i, ['Coffee']),
        entry(13, ['Work']),
      ]);

      expect(vocabulary.orderedFor(['Work']), ['Work', 'Sleep', 'Coffee']);
    });
  });

  group('TagPolicy', () {
    TagVocabulary vocabularyOf(int names) => TagVocabulary.fromEntries([
          for (var i = 0; i < names; i++) entry(1 + i % 28, ['Tag $i']),
        ]);

    test('free: two tags a day', () {
      const policy = TagPolicy(isPremium: false);
      final vocabulary = vocabularyOf(3);

      expect(
        policy.blockFor(
            name: 'Tag 2', dayTags: ['Tag 0'], vocabulary: vocabulary),
        isNull,
      );
      expect(
        policy.blockFor(
            name: 'Tag 2', dayTags: ['Tag 0', 'Tag 1'], vocabulary: vocabulary),
        TagBlock.dayFull,
      );
    });

    test('free: ten names, but reusing one in use is never blocked', () {
      const policy = TagPolicy(isPremium: false);
      final vocabulary = vocabularyOf(10);

      expect(
        policy.blockFor(name: 'New', dayTags: const [], vocabulary: vocabulary),
        TagBlock.vocabularyFull,
      );
      expect(
        policy.blockFor(
            name: 'tag 3', dayTags: const [], vocabulary: vocabulary),
        isNull,
      );
    });

    test('premium: five a day and thirty names', () {
      const policy = TagPolicy(isPremium: true);

      expect(
        policy.blockFor(
          name: 'Tag 9',
          dayTags: ['a', 'b', 'c', 'd', 'e'],
          vocabulary: vocabularyOf(3),
        ),
        TagBlock.dayFull,
      );
      expect(
        policy.blockFor(
            name: 'New', dayTags: const [], vocabulary: vocabularyOf(30)),
        TagBlock.vocabularyFull,
      );
      expect(
        policy.blockFor(
            name: 'New', dayTags: const [], vocabulary: vocabularyOf(29)),
        isNull,
      );
    });

    test('a day above the limit still blocks adding but not what it has', () {
      const policy = TagPolicy(isPremium: false);
      final dayTags = ['a', 'b', 'c', 'd', 'e'];

      expect(
        policy.blockFor(
            name: 'x', dayTags: dayTags, vocabulary: vocabularyOf(1)),
        TagBlock.dayFull,
      );
      expect(
        policy.blockFor(
            name: 'C', dayTags: dayTags, vocabulary: vocabularyOf(1)),
        isNull,
      );
    });
  });
}
