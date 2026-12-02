import 'package:flutter/material.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../mood/domain/entities/mood_history_import.dart';

/// Asks to confirm an import. It shows counts only, never what the file says.
/// True when the user confirms.
Future<bool> showImportSummaryDialog(
  BuildContext context,
  MoodHistoryImportPlan plan,
) async {
  final strings = AppStrings.of(context);
  final material = MaterialLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: Text(strings.importSummaryTitle),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final line in [
            strings.importSummaryNew(plan.additions.length),
            strings.importSummaryNotes(plan.noteCompletions.length),
            strings.importSummaryKept(plan.kept),
            strings.importSummarySkipped(plan.skipped),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(line),
            ),
        ],
      ),
      semanticLabel: material.alertDialogLabel,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(strings.importConfirmButton),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
