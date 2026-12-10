import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_history_import.dart';
import 'package:mood_calendar/features/mood/domain/services/mood_history_import_planner.dart';

void main() {
  MoodEntry entry(
    int day, {
    String mood = 'calm',
    String? note,
    DateTime? loggedAt,
    List<String> tags = const [],
  }) =>
      MoodEntry(
        date: DateTime(2026, 4, day),
        mood: 'assets/icon/$mood.svg',
        note: note,
        intensity: 2,
        loggedAt: loggedAt,
        tags: tags,
      );

  MoodHistoryImportPlan plan(
    List<MoodEntry> file,
    List<MoodEntry> local, {
    int skipped = 0,
  }) =>
      planMoodHistoryImport(
        MoodHistoryFile(entries: file, skipped: skipped),
        local,
      );

  group('tags', () {
    test('a new day keeps its tags, even over the free limits', () {
      final incoming = entry(1, tags: ['a', 'b', 'c', 'd', 'e']);

      final result = plan([incoming], const []);

      expect(result.additions.single.tags, ['a', 'b', 'c', 'd', 'e']);
    });

    test('the device form of a name wins over the file form', () {
      final result = plan(
        [
          entry(1, tags: ['gym', 'Café'])
        ],
        [
          entry(2, tags: ['Gym', 'Sleep'])
        ],
      );

      expect(result.additions.single.tags, ['Gym', 'Café']);
    });

    test('the first form in the file wins when the device has none', () {
      final result = plan(
        [
          entry(1, tags: ['Gym']),
          entry(3, tags: ['gym'])
        ],
        const [],
      );

      expect(result.additions.map((e) => e.tags), [
        ['Gym'],
        ['Gym'],
      ]);
    });

    test('completes the tags of a day that has none, same mood', () {
      final local = entry(1, note: 'mine');

      final result = plan([
        entry(1, tags: ['Work'])
      ], [
        local
      ]);

      expect(result.tagCompletions, [
        local.copyWith(tags: ['Work'])
      ]);
      expect(result.noteCompletions, isEmpty);
      expect(result.writes, hasLength(1));
    });

    test('never replaces the tags the device already has', () {
      final result = plan(
        [
          entry(1, tags: ['Work'])
        ],
        [
          entry(1, tags: ['Sleep'])
        ],
      );

      expect(result.writes, isEmpty);
      expect(result.kept, 1);
    });

    test('another mood on the device keeps the day untouched', () {
      final result = plan(
        [
          entry(1, mood: 'sad', tags: ['Work'])
        ],
        [entry(1, mood: 'happy')],
      );

      expect(result.writes, isEmpty);
      expect(result.kept, 1);
    });

    test('a day that needs its note and its tags is written once', () {
      final local = entry(1);

      final result = plan(
        [
          entry(1, note: 'from file', tags: ['Work'])
        ],
        [local],
      );

      expect(result.writes, hasLength(1));
      expect(
        result.noteCompletions.single,
        local.copyWith(note: 'from file', tags: ['Work']),
      );
      expect(result.tagCompletions, isEmpty);
    });

    test('importing twice finds nothing new', () {
      final file = [
        entry(1, note: 'n', tags: ['Work'])
      ];
      final first = plan(file, const []);

      final second = plan(file, first.additions);

      expect(second.hasChanges, isFalse);
    });
  });

  test('adds the entries of days the device does not have', () {
    final incoming = entry(1, note: 'n', loggedAt: DateTime(2026, 4, 1, 8));

    final result = plan([incoming], [entry(2)]);

    expect(result.additions, [incoming]);
    expect(result.noteCompletions, isEmpty);
    expect(result.kept, 0);
    expect(result.writes, [incoming]);
    expect(result.hasChanges, isTrue);
  });

  test('keeps the device entry when the day has another mood', () {
    final result = plan(
      [entry(1, mood: 'sad', note: 'from file')],
      [entry(1, mood: 'happy')],
    );

    expect(result.writes, isEmpty);
    expect(result.kept, 1);
    expect(result.hasChanges, isFalse);
  });

  test('completes a missing note on the device entry for the same mood', () {
    final local = entry(1, loggedAt: DateTime(2026, 4, 1, 21));

    final result = plan(
      [entry(1, note: 'Quiet day', loggedAt: DateTime(2026, 4, 1, 7))],
      [local],
    );

    expect(result.noteCompletions, [local.copyWith(note: 'Quiet day')]);
    expect(result.additions, isEmpty);
    expect(result.kept, 0);
  });

  test('a blank device note counts as missing', () {
    final result = plan([entry(1, note: 'text')], [entry(1, note: ' ')]);

    expect(result.noteCompletions.single.note, 'text');
  });

  test('completing a note never gives the device entry a log time', () {
    final result = plan(
      [entry(1, note: 'text', loggedAt: DateTime(2026, 4, 1, 7))],
      [entry(1)],
    );

    expect(result.noteCompletions.single.loggedAt, isNull);
  });

  test('never replaces a device note', () {
    final result = plan(
      [entry(1, note: 'from file'), entry(2)],
      [entry(1, note: 'on device'), entry(2, note: 'also here')],
    );

    expect(result.writes, isEmpty);
    expect(result.kept, 2);
  });

  test('matches days whatever the stored time of day', () {
    final stored = entry(1).copyWith(date: DateTime(2026, 4, 1, 23, 30));

    expect(plan([entry(1)], [stored]).kept, 1);
  });

  test('importing the same file twice changes nothing the second time', () {
    final file = [entry(1, note: 'a'), entry(2, note: 'b'), entry(3)];
    final local = [entry(2)];

    final first = plan(file, local);
    final byDay = {
      for (final e in [...local, ...first.writes]) e.date: e,
    };
    final second = plan(file, byDay.values.toList());

    expect(first.additions, hasLength(2));
    expect(first.noteCompletions, hasLength(1));
    expect(second.hasChanges, isFalse);
    expect(second.kept, 3);
  });

  test('carries the skipped count of the file', () {
    expect(plan([], [], skipped: 4).skipped, 4);
  });
}
