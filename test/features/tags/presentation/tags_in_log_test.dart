import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/core/localization/app_strings.dart';
import 'package:mood_calendar/core/widgets/gradient_pill_button.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/mood/presentation/screens/log_screen.dart';
import 'package:mood_calendar/features/note_lock/presentation/bloc/note_lock_cubit.dart';
import 'package:mood_calendar/features/purchases/domain/entities/subscription_status.dart';

import '../../../support/app_harness.dart';
import '../../../support/fake_mood_entitlements_repository.dart';
import '../../../support/fake_note_lock_authenticator.dart';
import '../../../support/in_memory_mood_repository.dart';

const _calm = 'assets/icon/calm.svg';
final _today = DateTime(2026, 12, 4);

MoodEntry _entry({List<String> tags = const [], String? note}) => MoodEntry(
      date: _today,
      mood: _calm,
      note: note,
      intensity: 2,
      tags: tags,
    );

void main() {
  final strings = AppStrings.forLocale(const Locale('en'));

  late InMemoryMoodRepository repository;
  late FakeNoteLockAuthenticator authenticator;

  setUp(() {
    repository = InMemoryMoodRepository();
    authenticator = FakeNoteLockAuthenticator();
  });

  Future<void> pump(
    WidgetTester tester, {
    bool subscribed = false,
    bool lockEnabled = false,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildTestApp(
        moods: repository,
        entitlements: FakeMoodEntitlementsRepository(
          subscription: subscribed
              ? const SubscriptionStatus(isActive: true)
              : SubscriptionStatus.inactive,
        ),
        noteLockCubit: NoteLockCubit(
          authenticator: authenticator,
          telemetry: RecordingTelemetry(),
          isSubscribed: () => true,
          enabled: lockEnabled,
        ),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: LogScreen(
              selectedDate: _today,
              clock: () => DateTime(2026, 12, 4, 15),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTagsSheet(WidgetTester tester) async {
    await tester.tap(find.textContaining(strings.tagsPill).first);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byType(GradientPillButton).first);
    await tester.pumpAndSettle();
  }

  group('large text', () {
    testWidgets('keeps both pills pinned at a regular size', (tester) async {
      await pump(tester);

      expect(
        find.ancestor(
          of: find.text(strings.tagsPill),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
      );
    });

    testWidgets('moves the pills into the scroll and keeps Save in view',
        (tester) async {
      await pump(tester, textScale: 2);

      expect(
        find.ancestor(
          of: find.text(strings.tagsPill),
          matching: find.byType(Scrollable),
        ),
        findsWidgets,
      );
      final save = tester.getRect(find.byType(GradientPillButton).first);
      expect(save.bottom, lessThanOrEqualTo(844));

      await tester.scrollUntilVisible(
        find.text(strings.tagsPill),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      // Scrolling stops as soon as the pill peeks out, which can be under Save.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsPill));
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsDone), findsOneWidget);
    });
  });

  group('Saved state', () {
    testWidgets('shows the tags as read-only chips', (tester) async {
      repository.entries.add(_entry(tags: ['Work', 'Sleep']));
      await pump(tester);

      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Sleep'), findsOneWidget);
    });

    testWidgets('shows nothing for a day without tags', (tester) async {
      repository.entries.add(_entry());
      await pump(tester);

      expect(find.text(strings.tagsLockedLabel), findsNothing);
      expect(find.text('Work'), findsNothing);
    });

    testWidgets('Edit opens the draft with the tags of the entry',
        (tester) async {
      repository.entries.add(_entry(tags: ['Work', 'Sleep']));
      await pump(tester);

      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsPillWithCount(2)), findsOneWidget);
    });
  });

  group('the draft', () {
    testWidgets('tags are written only when the day is saved', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Calm'));
      await tester.pump();

      await openTagsSheet(tester);
      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsDone).last);
      await tester.pumpAndSettle();

      expect(repository.entries, isEmpty);
      expect(find.text(strings.tagsPillWithCount(1)), findsOneWidget);

      await save(tester);

      expect(repository.entries.single.tags, ['Exercise']);
    });

    testWidgets('choosing tags alone does not enable Save', (tester) async {
      await pump(tester);

      await openTagsSheet(tester);
      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsDone).last);
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<GradientPillButton>(find.byType(GradientPillButton))
            .enabled,
        isFalse,
      );
      expect(repository.entries, isEmpty);
    });

    testWidgets('a typed name is created, normalized and reused',
        (tester) async {
      repository.entries.add(_entry(tags: ['Gym']));
      await pump(tester);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);
      await tester.enterText(find.byType(TextField), '  gym ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsDone).last);
      await tester.pumpAndSettle();

      // "gym" is the tag the day already has, not a second one.
      expect(find.text(strings.tagsPillWithCount(1)), findsOneWidget);
    });
  });

  group('limits', () {
    testWidgets('the third tag of a free day opens the subscription sheet',
        (tester) async {
      repository.entries.add(_entry(tags: ['Work', 'Sleep']));
      await pump(tester);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);
      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsPremiumCapsule), findsOneWidget);
      // The draft stays as it was: nothing was added.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    });

    testWidgets('a subscriber at five tags is told why, with no paywall',
        (tester) async {
      repository.entries.add(
        _entry(tags: ['Work', 'Sleep', 'Family', 'Friends', 'Study']),
      );
      await pump(tester, subscribed: true);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);
      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsDayFullNotice(5)), findsOneWidget);
      expect(find.text(strings.tagsPremiumCapsule), findsNothing);

      // Removing one clears the notice and makes room again.
      await tester.tap(find.text('Study'));
      await tester.pumpAndSettle();
      expect(find.text(strings.tagsDayFullNotice(5)), findsNothing);
      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();
      expect(find.text(strings.tagsDayFullNotice(5)), findsNothing);
      expect(find.text(strings.tagsUsage(5, 5)), findsOneWidget);
    });

    testWidgets('the sheet says the tags are not saved until the day is',
        (tester) async {
      repository.entries.add(_entry(tags: ['Work']));
      await pump(tester);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);
      expect(find.text(strings.tagsUnsavedHint), findsNothing);

      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();
      expect(find.text(strings.tagsUnsavedHint), findsOneWidget);

      await tester.tap(find.text('Exercise').first);
      await tester.pumpAndSettle();
      expect(find.text(strings.tagsUnsavedHint), findsNothing);
    });

    testWidgets('the sheet lists names used on other days', (tester) async {
      final yesterday = _today.subtract(const Duration(days: 1));
      repository.entries.addAll([
        MoodEntry(
          date: yesterday,
          mood: _calm,
          intensity: 2,
          tags: ['Gym', 'Family'],
        ),
        _entry(),
      ]);
      await pump(tester);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);

      expect(find.text('Gym'), findsOneWidget);
      expect(find.text('Family'), findsOneWidget);
    });

    testWidgets('the sheet shows how many of the free tags the day has used',
        (tester) async {
      repository.entries.add(_entry(tags: ['Work', 'Sleep']));
      await pump(tester);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);

      expect(find.text(strings.tagsUsage(2, 2)), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    });

    testWidgets('the sheet shows the subscriber limits and updates live',
        (tester) async {
      repository.entries.add(_entry(tags: ['Work', 'Sleep']));
      await pump(tester, subscribed: true);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);
      expect(find.text(strings.tagsUsage(2, 5)), findsOneWidget);

      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();
      expect(find.text(strings.tagsUsage(3, 5)), findsOneWidget);
    });

    testWidgets('a subscriber can use up to five tags in a day',
        (tester) async {
      repository.entries.add(_entry(tags: ['Work', 'Sleep']));
      await pump(tester, subscribed: true);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);
      await tester.tap(find.text('Exercise'));
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsPremiumCapsule), findsNothing);
      await tester.tap(find.text(strings.tagsDone).last);
      await tester.pumpAndSettle();
      expect(find.text(strings.tagsPillWithCount(3)), findsOneWidget);
    });
  });

  group('edit mode', () {
    MoodEntry other(int day, List<String> tags) => MoodEntry(
          date: DateTime(2026, 12, day),
          mood: _calm,
          intensity: 2,
          tags: tags,
        );

    Future<void> openEditing(WidgetTester tester) async {
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();
      await openTagsSheet(tester);
      await tester.tap(find.text(strings.tagsEdit));
      await tester.pumpAndSettle();
    }

    Map<int, List<String>> tagsByDay() => {
          for (final e in repository.entries) e.date.day: e.tags,
        };

    testWidgets('renames a tag in every day that uses it', (tester) async {
      repository.entries
        ..add(_entry(tags: ['Gym']))
        ..add(other(2, ['Gym', 'Work']))
        ..add(other(3, ['Gym']));
      await pump(tester);
      await openEditing(tester);

      await tester.tap(find.text('Gym'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsRename).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Gimnasio');
      await tester.tap(find.text(strings.tagsRename).last);
      await tester.pumpAndSettle();

      expect(tagsByDay(), {
        4: ['Gimnasio'],
        2: ['Gimnasio', 'Work'],
        3: ['Gimnasio'],
      });
    });

    testWidgets('deleting says in how many days and keeps the entries',
        (tester) async {
      repository.entries
        ..add(_entry(tags: ['Gym', 'Work']))
        ..add(other(2, ['Gym']));
      await pump(tester);
      await openEditing(tester);

      await tester.tap(find.text('Gym'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsDelete));
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsDeleteConfirm('Gym', 2)), findsOneWidget);
      await tester.tap(find.text(strings.tagsDelete));
      await tester.pumpAndSettle();

      expect(repository.entries, hasLength(2));
      expect(tagsByDay(), {
        4: ['Work'],
        2: <String>[],
      });
    });

    testWidgets('cancelling the confirmation changes nothing', (tester) async {
      repository.entries
        ..add(_entry(tags: ['Gym']))
        ..add(other(2, ['Gym']));
      await pump(tester);
      await openEditing(tester);

      await tester.tap(find.text('Gym'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsDelete));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.cancelLabel));
      await tester.pumpAndSettle();

      expect(tagsByDay(), {
        4: ['Gym'],
        2: ['Gym'],
      });
    });

    testWidgets('renaming onto an existing tag asks before merging',
        (tester) async {
      repository.entries
        ..add(_entry(tags: ['Gym', 'Exercise']))
        ..add(other(2, ['Gym']));
      await pump(tester);
      await openEditing(tester);

      await tester.tap(find.text('Gym'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.tagsRename).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'exercise');
      await tester.tap(find.text(strings.tagsRename).last);
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsMergeConfirm('exercise')), findsOneWidget);
      await tester.tap(find.text(strings.tagsMergeAction));
      await tester.pumpAndSettle();

      expect(tagsByDay(), {
        4: ['Exercise'],
        2: ['Exercise'],
      });
    });
  });

  group('the note lock', () {
    testWidgets('hides the tags behind a single marker', (tester) async {
      repository.entries.add(_entry(tags: ['Therapy', 'Work']));
      await pump(tester, lockEnabled: true);

      expect(find.text('Therapy'), findsNothing);
      expect(find.text('Work'), findsNothing);
      expect(find.text(strings.tagsLockedLabel), findsOneWidget);
    });

    testWidgets('opening the sheet asks to authenticate first', (tester) async {
      repository.entries.add(_entry(tags: ['Therapy']));
      await pump(tester, lockEnabled: true);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      expect(find.text(strings.tagsPillWithCount(1)), findsNothing);
      await openTagsSheet(tester);

      expect(authenticator.reasons, [strings.tagsReasonUnlock]);
      expect(find.text('Therapy'), findsOneWidget);
    });

    testWidgets('a failed authentication keeps the sheet closed',
        (tester) async {
      authenticator.succeeds = false;
      repository.entries.add(_entry(tags: ['Therapy']));
      await pump(tester, lockEnabled: true);
      await tester.tap(find.text(strings.editEntryButton));
      await tester.pumpAndSettle();

      await openTagsSheet(tester);

      expect(find.text('Therapy'), findsNothing);
      expect(find.text(strings.tagsSheetTitle), findsNothing);
    });
  });
}
