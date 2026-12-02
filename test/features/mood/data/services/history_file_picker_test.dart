import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_calendar/features/mood/data/services/history_file_picker.dart';

void main() {
  late Directory root;
  late Directory temp;
  late Directory elsewhere;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('history_picker_test_');
    temp = Directory('${root.path}/cache')..createSync();
    elsewhere = Directory('${root.path}/cache-downloads')..createSync();
  });

  tearDown(() => root.delete(recursive: true));

  File write(Directory directory, String name) =>
      File('${directory.path}/$name')
        ..createSync(recursive: true)
        ..writeAsStringSync('{"note":"private"}');

  PickedHistoryFile picked(File file) =>
      PickedHistoryFile(file.path, temporaryRoots: () async => [temp]);

  test('reads the length and the bytes of the picked file', () async {
    final file = picked(write(elsewhere, 'history.json'));

    expect(await file.length(), 18);
    expect(String.fromCharCodes(await file.read()), '{"note":"private"}');
  });

  test('discards the copy the picker left in a temporary directory', () async {
    final copy = write(temp, 'uuid/history.json');

    await picked(copy).discard();

    expect(copy.existsSync(), isFalse);
  });

  test("never deletes a file outside the app's temporary directories",
      () async {
    final original = write(elsewhere, 'history.json');
    final sneaky = write(root, 'history.json');

    await picked(original).discard();
    await PickedHistoryFile(
      '${temp.path}/../history.json',
      temporaryRoots: () async => [temp],
    ).discard();

    expect(original.existsSync(), isTrue);
    expect(sneaky.existsSync(), isTrue);
  });

  test('discarding a file that is already gone does nothing', () async {
    await picked(File('${temp.path}/gone.json')).discard();
  });

  test('filters by JSON on iOS and not at all on Android', () {
    // Android providers give .json files other MIME types, which a filter
    // would grey out; the content check is what protects the import.
    final ios = historyPickerFilter(TargetPlatform.iOS);
    expect(ios.type, FileType.custom);
    expect(ios.extensions, ['json']);

    final android = historyPickerFilter(TargetPlatform.android);
    expect(android.type, FileType.any);
    expect(android.extensions, isNull);
  });
}
