import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../note_lock/presentation/bloc/note_lock_cubit.dart';
import '../../../note_lock/presentation/bloc/note_lock_state.dart';

/// The tags of a saved day as small read-only chips, or a single "Tags locked"
/// marker while the note lock hides them. Every screen that shows the tags of
/// an entry goes through here, so none decides on its own whether they may be
/// seen. Nothing happens when a chip is tapped: tags are changed from Edit.
class TagChips extends StatelessWidget {
  const TagChips(this.tags, {super.key});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return BlocBuilder<NoteLockCubit, NoteLockState>(
      buildWhen: (previous, current) => previous.conceals != current.conceals,
      builder: (context, state) {
        if (state.conceals) return const LockedTagsMarker();
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final tag in tags) _TagChip(label: tag)],
        );
      },
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = BrandPalette.of(context);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: palette.ink.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            height: 18 / 13,
            fontWeight: FontWeight.w500,
            color: palette.text,
          ),
        ),
      ),
    );
  }
}

/// "Tags locked": tapping it asks the system to authenticate.
class LockedTagsMarker extends StatelessWidget {
  const LockedTagsMarker({
    super.key,
    this.showAction = false,
    this.semanticsLabel,
  });

  /// Also writes "Unlock", for places where the marker stands alone.
  final bool showAction;

  /// Read instead of "Tags locked" when the place needs to say more.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final palette = BrandPalette.of(context);
    void unlock() =>
        context.read<NoteLockCubit>().unlock(strings.tagsReasonUnlock);

    final marker = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.lock_outline_rounded,
            size: 16, color: palette.textSecondary),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            strings.tagsLockedLabel,
            style: TextStyle(
              fontSize: 13,
              height: 18 / 13,
              color: palette.textSecondary,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      label: semanticsLabel ?? strings.tagsLockedLabel,
      onTap: unlock,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: unlock,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: showAction
              // "Unlock" drops to a second line only when it does not fit.
              ? Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  runAlignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    marker,
                    Text(
                      strings.noteLockedUnlockAction,
                      style: TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: palette.text,
                      ),
                    ),
                  ],
                )
              : marker,
        ),
      ),
    );
  }
}
