import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/core/logging/app_logger.dart';
import 'package:mood_calendar/core/telemetry/app_telemetry.dart';
import 'package:mood_calendar/features/mood/data/services/json_mood_history_exporter.dart';
import 'package:mood_calendar/features/mood/data/services/json_mood_history_reader.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_history_import.dart';
import 'package:mood_calendar/features/mood/domain/usecases/import_mood_history_usecase.dart';

import '../../../../support/in_memory_mood_repository.dart';

void main() {
  late _Recorder recorder;
  late InMemoryMoodRepository repository;

  setUp(() {
    recorder = _Recorder();
    repository = InMemoryMoodRepository();
  });

  ImportMoodHistoryUseCase useCase() => ImportMoodHistoryUseCase(
        reader: JsonMoodHistoryReader(now: () => DateTime(2026, 4, 10)),
        repository: repository,
        logger: recorder,
        telemetry: recorder,
      );

  MoodEntry entry(
    int day, {
    String mood = 'calm',
    String? note,
    int intensity = 2,
    DateTime? loggedAt,
    List<String> tags = const [],
  }) =>
      MoodEntry(
        date: DateTime(2026, 4, day),
        mood: 'assets/icon/$mood.svg',
        note: note,
        intensity: intensity,
        loggedAt: loggedAt,
        tags: tags,
      );

  List<int> history(List<(String, String, String?)> rows) =>
      utf8.encode(jsonEncode({
        'formatVersion': 2,
        'entries': [
          for (final (date, mood, note) in rows)
            {'date': date, 'mood': mood, 'note': note, 'loggedAt': null},
        ],
      }));

  test('preview plans the import without writing anything', () async {
    repository = InMemoryMoodRepository([entry(1)]);

    final preview = await useCase().preview(history([
      ('2026-04-01', 'calm', null),
      ('2026-04-02', 'calm', 'new'),
      ('2026-04-03', 'retired', null),
    ]));

    expect(preview.plan.additions, hasLength(1));
    expect(preview.plan.kept, 1);
    expect(preview.plan.skipped, 1);
    expect(repository.entries, [entry(1)]);
  });

  test('apply writes what the plan says and reports it', () async {
    repository = InMemoryMoodRepository([entry(1)]);
    final importHistory = useCase();
    final preview = await importHistory.preview(history([
      ('2026-04-01', 'calm', 'completed'),
      ('2026-04-02', 'calm', 'new'),
    ]));

    final result = await importHistory.apply(preview.file);

    expect(result.additions, hasLength(1));
    expect(result.noteCompletions, hasLength(1));
    expect(
      repository.entries,
      unorderedEquals([entry(1, note: 'completed'), entry(2, note: 'new')]),
    );
  });

  test('apply merges with the entries that exist at that moment', () async {
    final importHistory = useCase();
    final preview = await importHistory.preview(history([
      ('2026-04-10', 'sad', 'from file'),
    ]));
    expect(preview.plan.additions, hasLength(1));
    // The watch records today while the summary is open.
    await repository.saveMood(entry(10, mood: 'happy'));

    final result = await importHistory.apply(preview.file);

    expect(result.hasChanges, isFalse);
    expect(result.kept, 1);
    expect(repository.entries, [entry(10, mood: 'happy')]);
  });

  test('a failed write is reported without the contents and rethrown',
      () async {
    repository.failBatch = true;
    final importHistory = useCase();
    final preview = await importHistory.preview(history([
      ('2026-04-02', 'calm', 'secret diary'),
    ]));

    await expectLater(
      importHistory.apply(preview.file),
      throwsA(isA<StateError>()),
    );

    expect(recorder.errorNames, ['mood_history_import_failed']);
    expect(recorder.everything, isNot(contains('secret')));
    expect(recorder.everything, isNot(contains('2026-04-02')));
    expect(recorder.everything, isNot(contains('calm')));
  });

  test('a broken file leaves no trace of its text in logs or telemetry',
      () async {
    final broken = utf8.encode(
      '{"formatVersion":2,"entries":[{"date":"2026-04-02",'
      '"mood":"calm","note":"secret diary"',
    );

    await expectLater(
      useCase().preview(broken),
      throwsA(isA<MoodHistoryImportException>()),
    );

    // A rejected file is an expected outcome: nothing is even recorded.
    expect(recorder.errorNames, isEmpty);
    expect(recorder.everything, isNot(contains('secret')));
  });

  test('importing sends no telemetry events', () async {
    final importHistory = useCase();
    final preview = await importHistory.preview(history([
      ('2026-04-02', 'calm', null),
    ]));

    await importHistory.apply(preview.file);

    expect(recorder.eventNames, isEmpty);
  });

  test('an exported history imports into an empty app unchanged', () async {
    final original = [
      entry(
        1,
        note: 'Quiet day',
        loggedAt: DateTime(2026, 4, 1, 23, 50),
        tags: ['Work', 'Café'],
      ),
      entry(2, mood: 'happy', intensity: 1),
      entry(
        3,
        mood: 'laughing',
        intensity: 13,
        note: 'línea 1\nlínea 2 🎉',
        tags: ['Sleep'],
      ),
    ];
    final tempDir = await Directory.systemTemp.createTemp('mood_roundtrip_');
    addTearDown(() => tempDir.delete(recursive: true));
    final exported = await JsonMoodHistoryExporter(
      repository: InMemoryMoodRepository(original),
      logger: recorder,
      telemetry: recorder,
      directoryProvider: () async => tempDir,
    ).exportHistory();

    final importHistory = useCase();
    final preview = await importHistory.preview(
      await File(exported.filePath).readAsBytes(),
    );
    await importHistory.apply(preview.file);

    expect(repository.entries, original);
  });
}

/// Logger and telemetry that keep everything they are given, as text.
class _Recorder implements AppLogger, AppTelemetry {
  final List<String> _lines = [];
  final List<String> errorNames = [];
  final List<String> eventNames = [];

  String get everything => _lines.join('\n');

  @override
  void debug(
    String message, {
    String tag = '',
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _lines.add('$message $error');

  @override
  void error(
    String message, {
    String tag = '',
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _lines.add('$message $error');

  @override
  void recordError(
    String name, {
    String? reason,
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    errorNames.add(name);
    _lines.add('$name $reason $context $error');
  }

  @override
  void trackEvent(
    String name, {
    Map<String, Object?> properties = const {},
  }) {
    eventNames.add(name);
    _lines.add('$name $properties');
  }
}
