import '../../../../core/logging/app_logger.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../entities/mood_history_import.dart';
import '../repositories/mood_repository.dart';
import '../services/mood_history_import_planner.dart';
import '../services/mood_history_reader.dart';

/// A file that was read, and what importing it would do right now.
class MoodHistoryImportPreview {
  const MoodHistoryImportPreview({required this.file, required this.plan});

  final MoodHistoryFile file;
  final MoodHistoryImportPlan plan;
}

/// Imports an exported history in two steps, so the user can see what would
/// change before anything is written. Logs and telemetry only ever get counts.
class ImportMoodHistoryUseCase {
  ImportMoodHistoryUseCase({
    required MoodHistoryReader reader,
    required MoodRepository repository,
    required AppLogger logger,
    required AppTelemetry telemetry,
  })  : _reader = reader,
        _repository = repository,
        _logger = logger,
        _telemetry = telemetry;

  final MoodHistoryReader _reader;
  final MoodRepository _repository;
  final AppLogger _logger;
  final AppTelemetry _telemetry;

  /// Writes nothing. Throws [MoodHistoryImportException] for a file that
  /// cannot be imported.
  Future<MoodHistoryImportPreview> preview(List<int> bytes) async {
    final file = _reader.read(bytes);
    final plan = planMoodHistoryImport(file, await _repository.getMoods());
    return MoodHistoryImportPreview(file: file, plan: plan);
  }

  /// Returns what was actually done. The plan is made again here because the
  /// entries can change while the summary is open (an Apple Watch choice).
  Future<MoodHistoryImportPlan> apply(MoodHistoryFile file) async {
    try {
      final plan = planMoodHistoryImport(file, await _repository.getMoods());
      if (plan.hasChanges) await _repository.saveMoods(plan.writes);
      _logger.debug(
        'Mood history imported: ${plan.additions.length} added, '
        '${plan.noteCompletions.length} notes completed',
        tag: 'MoodImport',
      );
      return plan;
    } catch (error, stackTrace) {
      _telemetry.recordError(
        'mood_history_import_failed',
        reason: 'write_entries',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
