import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/core/localization/app_strings.dart';
import 'package:mood_calendar/features/tags/domain/services/tag_normalizer.dart';

void main() {
  for (final locale in AppStrings.supportedLocales) {
    group('tag strings (${locale.languageCode})', () {
      final strings = AppStrings.forLocale(locale);

      test('there are ten suggestions that are valid tag names', () {
        expect(strings.tagSuggestions, hasLength(10));
        for (final name in strings.tagSuggestions) {
          expect(TagNormalizer.clean(name), name, reason: name);
          expect(name.length, lessThanOrEqualTo(TagNormalizer.maxLength));
        }
        final keys = {
          for (final name in strings.tagSuggestions) TagNormalizer.key(name),
        };
        expect(keys, hasLength(10), reason: 'no two suggestions are alike');
      });

      test('every text is filled in', () {
        final texts = [
          strings.tagsPill,
          strings.tagsPillWithCount(2),
          strings.tagsUsage(1, 2, 3, 10),
          strings.tagsDayFullNotice(5),
          strings.tagsVocabularyFullNotice(30),
          strings.tagsSheetTitle,
          strings.tagsNewHint,
          strings.tagsSuggestions,
          strings.tagsDone,
          strings.tagsEdit,
          strings.tagsRename,
          strings.tagsDelete,
          strings.tagsRenameTitle,
          strings.tagsMergeAction,
          strings.tagsLockedLabel,
          strings.tagsPremiumCapsule,
          strings.tagsReasonUnlock,
        ];
        for (final text in texts) {
          expect(text.trim(), isNotEmpty);
        }
        expect(strings.tagsPillWithCount(2), contains('2'));
        final usage = strings.tagsUsage(1, 2, 3, 10);
        for (final n in ['1', '2', '3', '10']) {
          expect(usage, contains(n));
        }
      });

      test('days use the singular for one and the number otherwise', () {
        expect(strings.tagsDays(1), contains('1'));
        expect(strings.tagsDays(5), contains('5'));
        expect(strings.tagsDays(1), isNot(equals(strings.tagsDays(5))));
      });

      test('the confirmations carry the name and the days', () {
        final delete = strings.tagsDeleteConfirm('Gym', 1);
        expect(delete, contains('Gym'));
        expect(delete, contains(strings.tagsDays(1)));
        expect(strings.tagsMergeConfirm('Gym'), contains('Gym'));
      });
    });
  }

  test('the supported locales are the five the app ships', () {
    expect(
      AppStrings.supportedLocales.map((l) => l.languageCode).toSet(),
      {'en', 'es', 'de', 'fr', 'it'},
    );
    expect(const Locale('en').languageCode, 'en');
  });
}
