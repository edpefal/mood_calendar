import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_entry.dart';
import 'package:mood_calendar/features/tags/domain/usecases/tag_maintenance_usecase.dart';

import '../../../../support/in_memory_mood_repository.dart';

MoodEntry entry(int day, List<String> tags, {String? note}) => MoodEntry(
      date: DateTime(2026, 12, day),
      mood: 'assets/icon/calm.svg',
      note: note,
      intensity: 2,
      loggedAt: DateTime(2026, 12, day, 9),
      tags: tags,
    );

void main() {
  late InMemoryMoodRepository repository;
  late TagMaintenanceUseCase useCase;

  Map<int, List<String>> tagsByDay() => {
        for (final e in repository.entries) e.date.day: e.tags,
      };

  setUp(() {
    repository = InMemoryMoodRepository([
      entry(1, ['Gym', 'Work'], note: 'a'),
      entry(2, ['Gym']),
      entry(3, ['Exercise', 'Gym']),
      entry(4, const []),
    ]);
    useCase = TagMaintenanceUseCase(repository);
  });

  test('renames the tag in every day that uses it', () async {
    final result = await useCase.rename('Gym', 'Gimnasio');

    expect(result.days, 3);
    expect(result.merged, isFalse);
    expect(tagsByDay()[1], ['Gimnasio', 'Work']);
    expect(tagsByDay()[2], ['Gimnasio']);
    expect(tagsByDay()[4], isEmpty);
  });

  test('keeps notes and times of the entries it rewrites', () async {
    await useCase.rename('Gym', 'Gimnasio');

    final first = repository.entries.firstWhere((e) => e.date.day == 1);
    expect(first.note, 'a');
    expect(first.loggedAt, DateTime(2026, 12, 1, 9));
  });

  test('merging does not repeat a tag in a day that had both', () async {
    expect(await useCase.wouldMerge('Gym', 'exercise'), isTrue);

    final result = await useCase.rename('Gym', 'exercise');

    expect(result.merged, isTrue);
    expect(tagsByDay()[3], ['Exercise']);
    expect(tagsByDay()[2], ['Exercise']);
  });

  test('changing only the capitalization is a rename, not a merge', () async {
    expect(await useCase.wouldMerge('Gym', 'GYM'), isFalse);

    final result = await useCase.rename('Gym', 'GYM');

    expect(result.merged, isFalse);
    expect(tagsByDay()[2], ['GYM']);
  });

  test('an empty new name changes nothing', () async {
    final result = await useCase.rename('Gym', '   ');

    expect(result.days, 0);
    expect(tagsByDay()[2], ['Gym']);
  });

  test('delete removes the tag but never the entries', () async {
    expect(await useCase.daysUsing('gym'), 3);

    final days = await useCase.delete('gym');

    expect(days, 3);
    expect(repository.entries, hasLength(4));
    expect(tagsByDay()[1], ['Work']);
    expect(tagsByDay()[2], isEmpty);
    expect(tagsByDay()[3], ['Exercise']);
  });

  test('works on what is stored now, not on an earlier read', () async {
    await useCase.daysUsing('Gym');
    repository.entries.add(entry(5, ['Gym']));

    await useCase.delete('Gym');

    expect(tagsByDay()[5], isEmpty);
  });
}
