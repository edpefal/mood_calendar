import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

typedef TemporaryRoots = Future<List<Directory>> Function();

/// Lets the user choose a history file; null when they close the picker.
typedef HistoryFilePicker = Future<PickedHistoryFile?> Function();

/// The file the user chose. On both platforms the picker hands the app a copy
/// of it, which holds the notes and must not stay behind.
class PickedHistoryFile {
  PickedHistoryFile(this._path, {TemporaryRoots? temporaryRoots})
      : _temporaryRoots = temporaryRoots ?? _appTemporaryRoots;

  final String _path;
  final TemporaryRoots _temporaryRoots;

  Future<int> length() => File(_path).length();

  Future<Uint8List> read() => File(_path).readAsBytes();

  /// Deletes the copy. Anything outside the app's temporary directories is
  /// left alone, so the user's own file can never be removed. Best effort:
  /// the system clears those directories too.
  Future<void> discard() async {
    try {
      final copy = File(_path);
      if (!await copy.exists()) return;
      final resolved = await copy.resolveSymbolicLinks();
      for (final root in await _temporaryRoots()) {
        if (!await root.exists()) continue;
        final prefix =
            '${await root.resolveSymbolicLinks()}${Platform.pathSeparator}';
        if (resolved.startsWith(prefix)) {
          await File(resolved).delete();
          return;
        }
      }
    } on FileSystemException {
      // Nothing to do: the copy stays until the system clears it.
    }
  }

  // Android copies into the cache directory and iOS into tmp/ (`systemTemp`).
  static Future<List<Directory>> _appTemporaryRoots() async =>
      [await getTemporaryDirectory(), Directory.systemTemp];
}

@visibleForTesting
({FileType type, List<String>? extensions}) historyPickerFilter(
  TargetPlatform platform,
) =>
    platform == TargetPlatform.iOS
        ? (type: FileType.custom, extensions: const ['json'])
        : (type: FileType.any, extensions: null);

/// The system document picker. It needs no storage permission.
Future<PickedHistoryFile?> pickHistoryFileWithSystemPicker() async {
  final filter = historyPickerFilter(defaultTargetPlatform);
  final result = await FilePicker.pickFiles(
    type: filter.type,
    allowedExtensions: filter.extensions,
  );
  final path = result?.files.single.path;
  return path == null ? null : PickedHistoryFile(path);
}
