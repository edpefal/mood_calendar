import 'dart:convert';

import '../../domain/entities/mood_definition.dart';
import '../../domain/entities/mood_entry.dart';
import '../../domain/entities/mood_history_import.dart';
import '../../../tags/domain/services/tag_normalizer.dart';
import '../../domain/services/mood_history_reader.dart';
import 'json_mood_history_exporter.dart';

export '../../domain/services/mood_history_reader.dart'
    show maxMoodHistoryImportBytes;

/// Reads the files written by [JsonMoodHistoryExporter], in every version up
/// to the current one. It has no logger on purpose: nothing it reads may end
/// up in a log or a crash report.
class JsonMoodHistoryReader implements MoodHistoryReader {
  JsonMoodHistoryReader({DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  static final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  @override
  MoodHistoryFile read(List<int> bytes) {
    final root = _decode(bytes);
    if (root is! Map) _reject(MoodHistoryImportError.invalidFile);

    final version = root['formatVersion'];
    if (version is! int || version < 1) {
      _reject(MoodHistoryImportError.invalidFile);
    }
    if (version > moodHistoryExportFormatVersion) {
      _reject(MoodHistoryImportError.newerVersion);
    }
    final rows = root['entries'];
    if (rows is! List) _reject(MoodHistoryImportError.invalidFile);

    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final byDate = <DateTime, MoodEntry>{};
    var skipped = 0;
    for (final row in rows) {
      final entry = _entry(row, today);
      if (entry == null) {
        skipped++;
      } else {
        byDate[entry.date] = entry;
      }
    }
    final entries = byDate.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return MoodHistoryFile(entries: entries, skipped: skipped);
  }

  Object? _decode(List<int> bytes) {
    if (bytes.length > maxMoodHistoryImportBytes) {
      _reject(MoodHistoryImportError.invalidFile);
    }
    try {
      return jsonDecode(utf8.decode(bytes));
    } catch (_) {
      // The cause is dropped: its message quotes the file.
      _reject(MoodHistoryImportError.invalidFile);
    }
  }

  Never _reject(MoodHistoryImportError error) =>
      throw MoodHistoryImportException(error);

  /// Null when the row cannot be imported.
  MoodEntry? _entry(Object? row, DateTime today) {
    if (row is! Map) return null;
    final date = _date(row['date']);
    final mood = _mood(row['mood']);
    final note = row['note'];
    if (date == null || date.isAfter(today) || mood == null) return null;
    if (note is! String?) return null;
    return MoodEntry(
      date: date,
      mood: mood.assetPath,
      note: note == null || note.trim().isEmpty ? null : note,
      intensity: mood.intensity,
      loggedAt: _loggedAt(row['loggedAt']),
      tags: _tags(row['tags']),
    );
  }

  /// The tags of a row, cleaned with the rules of the tag names. Anything that
  /// is not a list of texts (files before version 3 have none) leaves the
  /// entry untagged instead of rejecting it.
  List<String> _tags(Object? raw) {
    if (raw is! List) return const [];
    final seen = <String>{};
    final tags = <String>[];
    for (final item in raw) {
      if (item is! String) continue;
      final name = TagNormalizer.clean(item);
      if (name != null && seen.add(TagNormalizer.key(name))) tags.add(name);
    }
    return tags;
  }

  DateTime? _date(Object? raw) {
    if (raw is! String) return null;
    final match = _datePattern.firstMatch(raw);
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    // DateTime rolls "2026-02-30" over into March instead of failing.
    final isReal = date.year == year && date.month == month && date.day == day;
    return isReal ? date : null;
  }

  /// Exact id only: the resolver would turn an unknown id into another mood.
  MoodDefinition? _mood(Object? id) {
    for (final definition in allMoodDefinitions) {
      if (definition.id == id) return definition;
    }
    return null;
  }

  DateTime? _loggedAt(Object? raw) =>
      raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
}
