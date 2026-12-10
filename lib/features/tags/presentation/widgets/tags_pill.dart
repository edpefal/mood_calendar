import 'package:flutter/material.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/glass_card.dart';

/// "Tags" pill of the Log, next to the note pill. Shows how many tags the
/// draft has, unless the note lock is hiding them (then it only says "Tags").
class TagsPill extends StatelessWidget {
  const TagsPill({
    super.key,
    required this.count,
    required this.onTap,
    this.concealed = false,
  });

  final int count;
  final bool concealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = BrandPalette.of(context);
    final strings = AppStrings.of(context);
    final showCount = count > 0 && !concealed;
    final label =
        showCount ? strings.tagsPillWithCount(count) : strings.tagsPill;

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: GlassCard(
            radius: 999,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  concealed ? Icons.lock_outline_rounded : Icons.sell_outlined,
                  size: 18,
                  color: palette.textSecondary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      color: showCount ? palette.text : palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
