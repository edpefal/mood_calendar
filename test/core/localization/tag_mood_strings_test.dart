import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/core/localization/app_strings.dart';

/// Words that would turn "days with" into "the tag does this to you".
const _causalWords = {
  'en': r'\b(because|causes?|caused|makes?|improves?|affects?|boosts?|better|'
      r'worse|helps?)\b',
  'es': r'(porque|causa|hace sentir|mejora|empeora|afecta|ayuda|mejor|peor)',
  'de': r'(weil|verursach|macht|fühl|verbessert|beeinflusst|besser|'
      r'schlechter|hilft)',
  'fr': r'(parce|cause|rend|améliore|affecte|aide|mieux|meilleur|pire)',
  'it': r'(perché|causa|fa sentire|migliora|peggiora|influisce|aiuta|meglio|'
      r'peggio)',
};

void main() {
  for (final locale in AppStrings.supportedLocales) {
    group('tags and mood strings (${locale.languageCode})', () {
      final strings = AppStrings.forLocale(locale);

      List<String> texts() => [
            strings.tagMoodTitle,
            strings.tagMoodHeading('Gym', 6),
            strings.tagMoodWithLabel,
            strings.tagMoodWithoutLabel,
            strings.tagMoodSemantics('Gym', 6, 'A 100%', 'B 100%'),
            strings.tagMoodNotEnoughBody,
            strings.tagMoodLockedSemantics,
          ];

      test('every text is filled in', () {
        for (final text in texts()) {
          expect(text.trim(), isNotEmpty);
        }
      });

      test('the heading has the tag and the days, with a singular', () {
        final one = strings.tagMoodHeading('Gym', 1);
        final many = strings.tagMoodHeading('Gym', 6);
        expect(one, startsWith('Gym · 1 '));
        expect(many, startsWith('Gym · 6 '));
        expect(
          one.split(' ').last,
          isNot(many.split(' ').last),
          reason: 'the word for day changes with the number',
        );
      });

      test('the spoken text carries the tag, the days and both splits', () {
        final spoken = strings.tagMoodSemantics('Gym', 6, 'A 67%', 'B 50%');
        for (final part in [
          'Gym',
          '6',
          'A 67%',
          'B 50%',
          strings.tagMoodWithLabel,
          strings.tagMoodWithoutLabel,
        ]) {
          expect(spoken, contains(part));
        }
        expect(spoken.indexOf('A 67%'), lessThan(spoken.indexOf('B 50%')));
      });

      test('the locked text says tags are locked', () {
        expect(
          strings.tagMoodLockedSemantics,
          contains(strings.tagsLockedLabel),
        );
        expect(
          strings.tagMoodLockedSemantics,
          contains(strings.tagMoodTitle),
        );
      });

      test('no text claims a tag causes or changes a mood', () {
        final causal = RegExp(
          _causalWords[locale.languageCode]!,
          caseSensitive: false,
        );
        for (final text in texts()) {
          expect(causal.hasMatch(text), isFalse, reason: text);
        }
      });
    });
  }
}
