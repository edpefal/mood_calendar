import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../mood/domain/services/category_distribution.dart';
import '../../../mood/presentation/widgets/mood_category_grid.dart';
import '../../../note_lock/presentation/bloc/note_lock_cubit.dart';
import '../../../note_lock/presentation/bloc/note_lock_state.dart';
import '../../../tags/presentation/widgets/tag_chips.dart';
import '../../domain/services/insights_thresholds.dart';
import '../../domain/services/tag_mood_breakdown.dart';
import 'category_legend.dart';
import 'not_enough_data.dart';

/// For each of the most used tags, how the categories of the days with it
/// compare with the days without it. It only shows the two splits side by
/// side: it never says that a tag causes a mood.
///
/// While the note lock hides tags, the card shows the locked marker and
/// nothing about them.
class TagMoodCard extends StatelessWidget {
  const TagMoodCard({super.key, required this.stats});

  /// Empty when there is not enough data.
  final List<TagMoodStat> stats;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final palette = BrandPalette.of(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              strings.tagMoodTitle,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: palette.text,
                  ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            strings.trendRangeLabel(InsightsThresholds.tagMoodRangeDays),
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: 12),
          BlocBuilder<NoteLockCubit, NoteLockState>(
            buildWhen: (previous, current) =>
                previous.conceals != current.conceals,
            builder: (context, state) {
              if (state.conceals) {
                return Semantics(
                  container: true,
                  child: LockedTagsMarker(
                    showAction: true,
                    semanticsLabel: strings.tagMoodLockedSemantics,
                  ),
                );
              }
              if (stats.isEmpty) {
                return NotEnoughData(body: strings.tagMoodNotEnoughBody);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final stat in stats) ...[
                    _TagComparison(stat: stat),
                    const SizedBox(height: 16),
                  ],
                  const CategoryLegend(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// One tag: its days and the split with and without it.
class _TagComparison extends StatelessWidget {
  const _TagComparison({required this.stat});

  final TagMoodStat stat;

  /// The shares in the fixed category order, so both bars read alike.
  static List<CategoryShare> _ordered(List<CategoryShare> shares) =>
      [...shares]
        ..sort((a, b) => a.category.index.compareTo(b.category.index));

  static List<String> _labels(AppStrings strings, List<CategoryShare> shares) =>
      [
        for (final share in shares)
          strings.categoryShareLabel(
            moodCategoryName(strings, share.category),
            share.percent,
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final palette = BrandPalette.of(context);
    final withTag = _ordered(stat.withTag);
    final withoutTag = _ordered(stat.withoutTag);

    return Semantics(
      container: true,
      label: strings.tagMoodSemantics(
        stat.name,
        stat.days,
        _labels(strings, withTag).join(', '),
        _labels(strings, withoutTag).join(', '),
      ),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.tagMoodHeading(stat.name, stat.days),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          _Split(
            title: strings.tagMoodWithLabel,
            shares: withTag,
            labels: _labels(strings, withTag),
          ),
          const SizedBox(height: 8),
          _Split(
            title: strings.tagMoodWithoutLabel,
            shares: withoutTag,
            labels: _labels(strings, withoutTag),
          ),
        ],
      ),
    );
  }
}

/// A stacked bar by category, with its percentages written under it.
class _Split extends StatelessWidget {
  const _Split({
    required this.title,
    required this.shares,
    required this.labels,
  });

  final String title;
  final List<CategoryShare> shares;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final palette = BrandPalette.of(context);
    final caption = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: palette.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: caption),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < shares.length; i++) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Expanded(
                    flex: shares[i].percent,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.tint(shares[i].category.tone).ring,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        // Non-breaking spaces: a line only breaks after a dot, never between
        // a category and its percentage.
        Text(
          labels
              .map((label) => label.replaceAll(' ', ' '))
              .join(' · '),
          style: caption,
        ),
      ],
    );
  }
}
