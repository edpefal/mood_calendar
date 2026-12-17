import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/core/localization/app_strings.dart';
import 'package:mood_calendar/features/insights/presentation/screens/insights_screen.dart';
import 'package:mood_calendar/features/insights/presentation/widgets/insight_previews.dart';
import 'package:mood_calendar/features/insights/presentation/widgets/locked_insight_card.dart';
import 'package:mood_calendar/features/insights/presentation/widgets/tag_mood_card.dart';
import 'package:mood_calendar/features/insights/presentation/widgets/weekday_card.dart';
import 'package:mood_calendar/features/insights/presentation/widgets/year_pixels_card.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/note_lock/presentation/bloc/note_lock_cubit.dart';
import 'package:mood_calendar/features/purchases/domain/entities/subscription_plan.dart';
import 'package:mood_calendar/features/purchases/domain/entities/subscription_status.dart';

import '../../../../support/app_harness.dart';
import '../../../../support/entry_fixtures.dart';
import '../../../../support/fake_mood_entitlements_repository.dart';
import '../../../../support/fake_note_lock_authenticator.dart';
import '../../../../support/in_memory_mood_repository.dart';

void main() {
  final strings = AppStrings.forLocale(const Locale('en'));
  final today = DateTime(2026, 11, 15);
  const subscribed = SubscriptionStatus(
    isActive: true,
    plan: SubscriptionPlanType.annual,
  );

  /// 20 days ending yesterday. The first six carry "Exercise" (4 Positive and
  /// 2 Peaceful); the other fourteen are 7 Neutral and 7 Hard.
  List<MoodEntry> taggedDays() => [
        for (var i = 0; i < 20; i++)
          entryOn(
            DateTime(2026, 11, 14 - i),
            i < 4
                ? happy
                : i < 6
                    ? calm
                    : i < 13
                        ? neutral
                        : sad,
          ).copyWith(tags: i < 6 ? ['Exercise'] : const []),
      ];

  late RecordingTelemetry telemetry;
  late FakeNoteLockAuthenticator authenticator;

  setUp(() {
    telemetry = RecordingTelemetry();
    authenticator = FakeNoteLockAuthenticator();
  });

  Future<void> pump(
    WidgetTester tester,
    List<MoodEntry> entries, {
    SubscriptionStatus subscription = subscribed,
    bool noteLock = false,
    double textScale = 1,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildTestApp(
        moods: InMemoryMoodRepository(entries),
        entitlements:
            FakeMoodEntitlementsRepository(subscription: subscription),
        noteLockCubit: NoteLockCubit(
          authenticator: authenticator,
          telemetry: RecordingTelemetry(),
          isSubscribed: () => subscription.isActive,
          enabled: noteLock,
        ),
        telemetry: telemetry,
        calendarMonth: today,
        themeMode: themeMode,
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            textScaler: TextScaler.linear(textScale),
          ),
          child: InsightsScreen(clock: () => today),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Finder inCard(Finder matching) =>
      find.descendant(of: find.byType(TagMoodCard), matching: matching);

  /// Every text painted or spoken inside the card.
  String cardContents(WidgetTester tester) {
    final painted = tester
        .widgetList<Text>(inCard(find.byType(Text)))
        .map((t) => t.data ?? '');
    final spoken = tester
        .widgetList<Semantics>(inCard(find.byType(Semantics)))
        .map((s) => s.properties.label ?? '');
    return [...painted, ...spoken].join('\n');
  }

  String share(String category, int percent) =>
      strings.categoryShareLabel(category, percent);

  testWidgets('a subscriber sees the tag with both splits and their names',
      (tester) async {
    await pump(tester, taggedDays());
    await scrollTo(tester, find.byType(TagMoodCard));

    expect(inCard(find.text(strings.tagMoodTitle)), findsOneWidget);
    expect(inCard(find.text(strings.trendRangeLabel(90))), findsOneWidget);
    expect(
      inCard(find.text(strings.tagMoodHeading('Exercise', 6))),
      findsOneWidget,
    );
    expect(inCard(find.text(strings.tagMoodWithLabel)), findsOneWidget);
    expect(inCard(find.text(strings.tagMoodWithoutLabel)), findsOneWidget);
    // The names are written next to the numbers, so color is never needed.
    // A line only breaks after a dot, never between a name and its number.
    String written(List<String> shares) =>
        shares.map((s) => s.replaceAll(' ', ' ')).join(' · ');
    expect(
      inCard(find.text(written([
        share(strings.categoryPositive, 67),
        share(strings.categoryPeaceful, 33),
      ]))),
      findsOneWidget,
    );
    expect(
      inCard(find.text(written([
        share(strings.categoryNeutral, 50),
        share(strings.categoryHard, 50),
      ]))),
      findsOneWidget,
    );
    for (final name in [
      strings.categoryPositive,
      strings.categoryPeaceful,
      strings.categoryNeutral,
      strings.categoryHard,
    ]) {
      expect(inCard(find.text(name)), findsOneWidget, reason: 'legend $name');
    }
  });

  testWidgets('each tag reads out as one sentence', (tester) async {
    await pump(tester, taggedDays());
    await scrollTo(tester, find.byType(TagMoodCard));
    final handle = tester.ensureSemantics();

    expect(
      find.bySemanticsLabel(strings.tagMoodSemantics(
        'Exercise',
        6,
        '${share(strings.categoryPositive, 67)}, '
            '${share(strings.categoryPeaceful, 33)}',
        '${share(strings.categoryNeutral, 50)}, '
            '${share(strings.categoryHard, 50)}',
      )),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('it sits between the weekday card and Year in Pixels',
      (tester) async {
    await pump(tester, taggedDays());

    final weekday =
        tester.getTopLeft(find.byType(WeekdayCard, skipOffstage: false)).dy;
    final tags =
        tester.getTopLeft(find.byType(TagMoodCard, skipOffstage: false)).dy;
    final year =
        tester.getTopLeft(find.byType(YearPixelsCard, skipOffstage: false)).dy;
    expect(tags, greaterThan(weekday));
    expect(year, greaterThan(tags));
  });

  group('not enough data', () {
    Future<void> expectInsufficient(
      WidgetTester tester,
      List<MoodEntry> entries,
    ) async {
      await pump(tester, entries);
      await scrollTo(tester, find.byType(TagMoodCard));

      expect(inCard(find.text(strings.insightsNotEnoughTitle)), findsOneWidget);
      expect(inCard(find.text(strings.tagMoodNotEnoughBody)), findsOneWidget);
      expect(inCard(find.text(strings.tagMoodWithLabel)), findsNothing);
      expect(inCard(find.text(strings.categoryPositive)), findsNothing);
      expect(cardContents(tester), isNot(contains('Exercise')));
    }

    testWidgets('with fewer than fourteen entries', (tester) async {
      await expectInsufficient(tester, taggedDays().sublist(0, 10));
    });

    testWidgets('when no tag has four days with and four without',
        (tester) async {
      await expectInsufficient(tester, [
        for (final (i, entry) in taggedDays().indexed)
          entry.copyWith(tags: i < 3 ? ['Exercise'] : const []),
      ]);
    });

    testWidgets('without any tag', (tester) async {
      await expectInsufficient(tester, [
        for (final entry in taggedDays()) entry.copyWith(tags: const []),
      ]);
    });
  });

  group('without a subscription', () {
    testWidgets('it is a blurred fixed picture with none of the tags',
        (tester) async {
      await pump(tester, taggedDays(),
          subscription: SubscriptionStatus.inactive);
      await scrollTo(tester, find.byType(SampleTagPreview));

      expect(find.byType(TagMoodCard), findsNothing);
      expect(
        find.descendant(
          of: find.widgetWithText(LockedInsightCard, strings.tagMoodTitle),
          matching: find.byType(SampleTagPreview),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(SampleTagPreview),
          matching: find.byType(Text),
        ),
        findsNothing,
      );
      expect(find.textContaining('Exercise'), findsNothing);
    });

    testWidgets('See with Premium opens the sheet with source insights',
        (tester) async {
      await pump(tester, taggedDays(),
          subscription: SubscriptionStatus.inactive);
      final locked =
          find.widgetWithText(LockedInsightCard, strings.tagMoodTitle);
      await scrollTo(tester, locked);

      await tester.tap(find.descendant(
        of: locked,
        matching: find.text(strings.seeWithPremium),
      ));
      await tester.pumpAndSettle();

      expect(find.text(strings.paywallTitle), findsOneWidget);
      expect(telemetry.events.single.name, 'store_opened');
      expect(telemetry.events.single.properties, {'source': 'insights'});
    });
  });

  group('with the note lock on', () {
    testWidgets('shows no tag name or count, and says so to screen readers',
        (tester) async {
      await pump(tester, taggedDays(), noteLock: true);
      await scrollTo(tester, find.byType(TagMoodCard));
      final handle = tester.ensureSemantics();

      expect(inCard(find.text(strings.tagsLockedLabel)), findsOneWidget);
      expect(
        inCard(find.text(strings.noteLockedUnlockAction)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(strings.tagMoodLockedSemantics),
        findsOneWidget,
      );
      final contents = cardContents(tester);
      expect(contents, isNot(contains('Exercise')));
      expect(contents, isNot(contains('%')));
      expect(find.bySemanticsLabel(RegExp('Exercise')), findsNothing);
      handle.dispose();
    });

    testWidgets('the marker stays on one line when it fits', (tester) async {
      await pump(tester, taggedDays(), noteLock: true);
      await scrollTo(tester, find.byType(TagMoodCard));

      // Line height of the marker is 18; two lines would be 36.
      expect(
        tester.getSize(inCard(find.text(strings.tagsLockedLabel))).height,
        lessThan(30),
      );
    });

    testWidgets('unlocking from the card shows the tags', (tester) async {
      await pump(tester, taggedDays(), noteLock: true);
      await scrollTo(tester, find.byType(TagMoodCard));

      await tester.tap(inCard(find.text(strings.noteLockedUnlockAction)));
      await tester.pumpAndSettle();

      expect(authenticator.reasons, [strings.tagsReasonUnlock]);
      expect(
        inCard(find.text(strings.tagMoodHeading('Exercise', 6))),
        findsOneWidget,
      );
      expect(inCard(find.text(strings.tagsLockedLabel)), findsNothing);
    });

    testWidgets('a failed authentication keeps them hidden', (tester) async {
      authenticator.succeeds = false;
      await pump(tester, taggedDays(), noteLock: true);
      await scrollTo(tester, find.byType(TagMoodCard));

      await tester.tap(inCard(find.text(strings.noteLockedUnlockAction)));
      await tester.pumpAndSettle();

      expect(inCard(find.text(strings.tagsLockedLabel)), findsOneWidget);
      expect(cardContents(tester), isNot(contains('Exercise')));
    });
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits with text at 200% in ${themeMode.name} mode',
        (tester) async {
      // Long tag names, so the heading and the splits have to wrap.
      final entries = [
        for (final (i, entry) in taggedDays().indexed)
          entry.copyWith(tags: [
            if (i < 6) 'Very long tag name 1',
            if (i.isEven) 'Very long tag name 2',
          ]),
      ];
      await pump(tester, entries, textScale: 2, themeMode: themeMode);
      await scrollTo(
        tester,
        find.text(strings.tagMoodHeading('Very long tag name 1', 6)),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('the locked card fits at 200% in ${themeMode.name} mode',
        (tester) async {
      await pump(tester, taggedDays(),
          textScale: 2,
          themeMode: themeMode,
          subscription: SubscriptionStatus.inactive);
      await scrollTo(tester, find.byType(SampleTagPreview));

      expect(tester.takeException(), isNull);
    });

    testWidgets('the locked marker fits at 200% in ${themeMode.name} mode',
        (tester) async {
      await pump(tester, taggedDays(),
          noteLock: true, textScale: 2, themeMode: themeMode);
      await scrollTo(tester, find.byType(TagMoodCard));

      expect(tester.takeException(), isNull);
    });
  }
}
