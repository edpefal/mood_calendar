import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/features/mood/data/services/json_mood_history_reader.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_history_import.dart';

void main() {
  final reader = JsonMoodHistoryReader(now: () => DateTime(2026, 4, 10, 9));

  List<int> file(
    List<Object?> entries, {
    Object? formatVersion = 2,
  }) {
    return utf8.encode(jsonEncode({
      'formatVersion': formatVersion,
      'generatedAt': '2026-04-10T00:00:00.000Z',
      'entryCount': entries.length,
      'entries': entries,
    }));
  }

  Map<String, Object?> row(
    String date, {
    Object? mood = 'calm',
    Object? note,
    Object? loggedAt,
    Object? tags,
  }) =>
      {
        'date': date,
        'mood': mood,
        'note': note,
        'loggedAt': loggedAt,
        if (tags != null) 'tags': tags,
      };

  Matcher failsWith(MoodHistoryImportError error) => throwsA(
        isA<MoodHistoryImportException>()
            .having((e) => e.error, 'error', error),
      );

  test('builds entries with the catalog asset path and intensity', () {
    final result = reader.read(file([
      row(
        '2026-04-02',
        note: 'Quiet day',
        loggedAt: '2026-04-02T21:02:00.000',
      ),
    ]));

    expect(result.skipped, 0);
    expect(result.entries, [
      MoodEntry(
        date: DateTime(2026, 4, 2),
        mood: 'assets/icon/calm.svg',
        note: 'Quiet day',
        intensity: 2,
        loggedAt: DateTime(2026, 4, 2, 21, 2),
      ),
    ]);
  });

  test('accepts a version 1 file, without log times', () {
    final result = reader.read(file(
      [
        {'date': '2026-04-02', 'mood': 'happy', 'note': null},
      ],
      formatVersion: 1,
    ));

    expect(result.entries.single.loggedAt, isNull);
    expect(result.entries.single.mood, 'assets/icon/happy.svg');
  });

  test('an empty note is no note', () {
    final result = reader.read(file([row('2026-04-02', note: '  ')]));

    expect(result.entries.single.note, isNull);
  });

  test('an empty history is a valid file', () {
    final result = reader.read(file([]));

    expect(result.entries, isEmpty);
    expect(result.skipped, 0);
  });

  test('rejects files that are not a Mood Calendar history', () {
    final notOurs = <String, List<int>>{
      'not json': utf8.encode('date,mood\n2026-04-02,calm'),
      'not utf-8': [0xff, 0xfe, 0x00, 0x41],
      'a list': utf8.encode('[]'),
      'no version': utf8.encode('{"entries": []}'),
      'text version': file([], formatVersion: '2'),
      'version zero': file([], formatVersion: 0),
      'no entries': utf8.encode('{"formatVersion": 2}'),
      'entries not a list': utf8.encode('{"formatVersion":2,"entries":{}}'),
      'empty file': <int>[],
      'deeply nested': utf8.encode('${'[' * 100000}${']' * 100000}'),
    };

    for (final MapEntry(key: name, value: bytes) in notOurs.entries) {
      expect(
        () => reader.read(bytes),
        failsWith(MoodHistoryImportError.invalidFile),
        reason: name,
      );
    }
  });

  group('tags', () {
    test('reads them in order, cleaned and without repeats', () {
      final result = reader.read(file([
        row('2026-04-02', tags: ['  Work ', 'work', '', 'Sleep  well']),
      ], formatVersion: 3));

      expect(result.entries.single.tags, ['Work', 'Sleep well']);
    });

    test('cuts a name over 20 characters instead of dropping the tag', () {
      final result = reader.read(file([
        row('2026-04-02', tags: ['A very long tag name that goes on']),
      ], formatVersion: 3));

      expect(result.entries.single.tags.single.length, lessThanOrEqualTo(20));
    });

    test('a version 2 file has no tags', () {
      final result = reader.read(file([row('2026-04-02')]));

      expect(result.entries.single.tags, isEmpty);
      expect(result.skipped, 0);
    });

    test('tags that are not a list of texts leave the entry untagged', () {
      final result = reader.read(file([
        row('2026-04-02', tags: 'Work'),
        row('2026-04-03', tags: [1, null, 'Sleep']),
      ], formatVersion: 3));

      expect(result.entries[0].tags, isEmpty);
      expect(result.entries[1].tags, ['Sleep']);
      expect(result.skipped, 0);
    });
  });

  test('asks for an update when the format is newer', () {
    expect(
      () => reader.read(file([], formatVersion: 4)),
      failsWith(MoodHistoryImportError.newerVersion),
    );
  });

  test('rejects a file over 10 MB without parsing it', () {
    final valid = file([row('2026-04-02')]);
    final padded = [
      ...valid,
      ...List.filled(maxMoodHistoryImportBytes - valid.length + 1, 0x20),
    ];

    expect(
      () => reader.read(padded),
      failsWith(MoodHistoryImportError.invalidFile),
    );
  });

  test('skips and counts invalid entries, keeping the rest', () {
    final result = reader.read(file([
      row('2026-04-01'),
      row('2026-04-02', mood: 'retired'),
      row('2026-04-03', mood: 'assets/icon/calm.svg'),
      row('2026-04-04', mood: null),
      row('2026-02-30'),
      row('2026-4-5'),
      row('2026-04-11'),
      row('2026-04-06', note: 42),
      'not an entry',
      {'mood': 'calm'},
    ]));

    expect(result.entries.map((e) => e.date), [DateTime(2026, 4, 1)]);
    expect(result.skipped, 9);
  });

  test("accepts today's entry", () {
    final result = reader.read(file([row('2026-04-10')]));

    expect(result.entries.single.date, DateTime(2026, 4, 10));
  });

  test('the last valid entry of a repeated date wins', () {
    final result = reader.read(file([
      row('2026-04-02', mood: 'happy'),
      row('2026-04-02', mood: 'sad'),
      row('2026-04-02', mood: 'retired'),
    ]));

    expect(result.entries.single.mood, 'assets/icon/sad.svg');
    expect(result.skipped, 1);
  });

  test('keeps an entry whose log time cannot be read', () {
    final result = reader.read(file([
      row('2026-04-01', loggedAt: 'yesterday evening'),
      row('2026-04-02', loggedAt: 1234),
    ]));

    expect(result.entries.map((e) => e.loggedAt), [null, null]);
    expect(result.skipped, 0);
  });

  test('a log time with a zone becomes local time', () {
    final result = reader.read(file([
      row('2026-04-02', loggedAt: '2026-04-02T21:02:00.000Z'),
    ]));

    expect(
      result.entries.single.loggedAt,
      DateTime.utc(2026, 4, 2, 21, 2).toLocal(),
    );
  });

  test('the error of a broken file carries none of its text', () {
    final broken = utf8.encode(
      '{"formatVersion":2,"entries":[{"note":"my secret diary"',
    );

    try {
      reader.read(broken);
      fail('expected the file to be rejected');
    } on MoodHistoryImportException catch (error) {
      expect(error.toString(), isNot(contains('secret')));
    }
  });
}
