import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every screen that shows the tags of a saved day must go through `TagChips`
/// (or conceal them itself, as the Log's tag pill does). A new file reading
/// `.tags` in the presentation layer fails here until it is reviewed against
/// the `note-lock` spec and added to the list.
void main() {
  test('only the reviewed presentation files read the tags of an entry', () {
    final readers = <String>{};
    final tagsPattern = RegExp(r'\.tags\b');
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (!entity.path.contains('/presentation/')) continue;
      if (entity.path.endsWith('.g.dart') ||
          entity.path.endsWith('.freezed.dart')) {
        continue;
      }
      if (tagsPattern.hasMatch(entity.readAsStringSync())) {
        readers.add(entity.path.split('/').last);
      }
    }

    expect(readers, {
      // The draft of the day and the Saved card: chips through TagChips and a
      // pill that hides the count while the lock is on.
      'log_screen.dart',
      // The day detail: TagChips.
      'day_detail_sheet.dart',
      // The chips themselves: the tags are given to it, and it hides them
      // while the lock is on.
      'tag_chips.dart',
      // The sheet is only opened after unlocking and edits the draft.
      'tags_sheet.dart',
      // Only reads whether there are tags for analytics (has_tags).
      'mood_cubit.dart',
    });
  });

  test('the Saved card and the day detail render tags with TagChips', () {
    for (final path in [
      'lib/features/mood/presentation/screens/log_screen.dart',
      'lib/features/mood/presentation/widgets/day_detail_sheet.dart',
    ]) {
      expect(File(path).readAsStringSync(), contains('TagChips('),
          reason: path);
    }
  });

  test('the tag sheet asks to unlock before it opens', () {
    final source = File(
      'lib/features/tags/presentation/widgets/tags_sheet.dart',
    ).readAsStringSync();

    expect(source, contains('lock.state.conceals'));
    expect(source, contains('tagsReasonUnlock'));
  });
}
