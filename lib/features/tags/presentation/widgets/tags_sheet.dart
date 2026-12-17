import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/gradient_pill_button.dart';
import '../../../mood/domain/entities/mood_entry.dart';
import '../../../mood/presentation/bloc/calendar_cubit.dart';
import '../../../mood/presentation/bloc/mood_cubit.dart';
import '../../../note_lock/presentation/bloc/note_lock_cubit.dart';
import '../../../purchases/presentation/bloc/purchases_cubit.dart';
import '../../../purchases/presentation/widgets/premium_sheet.dart';
import '../../domain/services/tag_normalizer.dart';
import '../../domain/services/tag_policy.dart';
import '../../domain/services/tag_vocabulary.dart';
import '../../domain/usecases/tag_maintenance_usecase.dart';

/// Opens the tag sheet for the day being edited. [tags] is the draft of the
/// day: the sheet changes it live and nothing is written until the user saves
/// the day. With the note lock on and the session locked, it asks the system
/// to authenticate first, because the sheet lists every tag the user has.
Future<void> showTagsSheet(
  BuildContext context, {
  required ValueNotifier<List<String>> tags,
  required DateTime date,
  required List<MoodEntry> entries,
}) async {
  final strings = AppStrings.of(context);
  final lock = context.read<NoteLockCubit>();
  if (lock.state.conceals) {
    final unlocked = await lock.unlock(strings.tagsReasonUnlock);
    if (!unlocked || !context.mounted) return;
  }
  final maintenance = context.read<TagMaintenanceUseCase>();
  final moods = context.read<MoodCubit>();
  final calendar = context.read<CalendarCubit>();
  final purchases = context.read<PurchasesCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: moods),
        BlocProvider.value(value: calendar),
        BlocProvider.value(value: purchases),
        BlocProvider.value(value: lock),
      ],
      child: _TagsSheet(
        tags: tags,
        date: date,
        entries: entries,
        maintenance: maintenance,
      ),
    ),
  );
}

class _TagsSheet extends StatefulWidget {
  const _TagsSheet({
    required this.tags,
    required this.date,
    required this.entries,
    required this.maintenance,
  });

  final ValueNotifier<List<String>> tags;
  final DateTime date;
  final List<MoodEntry> entries;
  final TagMaintenanceUseCase maintenance;

  @override
  State<_TagsSheet> createState() => _TagsSheetState();
}

class _TagsSheetState extends State<_TagsSheet> {
  final TextEditingController _field = TextEditingController();
  late List<MoodEntry> _entries = widget.entries;
  bool _editing = false;

  /// Says which limit stopped the last tag a subscriber tried to add.
  String? _notice;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  bool get _isPremium =>
      context.read<PurchasesCubit>().state.subscription.isActive;

  /// The names in use, counting the draft of this day instead of what is
  /// stored for it, so a name chosen but not saved yet already takes room.
  TagVocabulary _vocabulary() {
    final others = [
      for (final entry in _entries)
        if (!_sameDay(entry.date, widget.date)) entry,
    ];
    return TagVocabulary.fromEntries([
      ...others,
      MoodEntry(
        date: widget.date,
        mood: '',
        intensity: 0,
        tags: widget.tags.value,
      ),
    ]);
  }

  /// True when the draft of this day differs from what is stored for it.
  bool _hasUnsaved(List<String> draft) {
    final stored = <String>[
      for (final entry in _entries)
        if (_sameDay(entry.date, widget.date)) ...entry.tags,
    ];
    Set<String> keys(List<String> tags) =>
        {for (final tag in tags) TagNormalizer.key(tag)};
    final a = keys(stored);
    final b = keys(draft);
    return a.length != b.length || !a.containsAll(b);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _toggle(String name) {
    if (_notice != null) setState(() => _notice = null);
    final current = widget.tags.value;
    final index = current.indexWhere((t) => TagNormalizer.sameTag(t, name));
    if (index >= 0) {
      widget.tags.value = [...current]..removeAt(index);
      return;
    }
    _add(name);
  }

  void _add(String raw) {
    final cleaned = TagNormalizer.clean(raw);
    if (cleaned == null) return;
    final vocabulary = _vocabulary();
    final name = vocabulary.canonical(cleaned) ?? cleaned;
    final current = widget.tags.value;
    if (current.any((t) => TagNormalizer.sameTag(t, name))) return;
    final block = TagPolicy(isPremium: _isPremium).blockFor(
      name: name,
      dayTags: current,
    );
    if (block != null) {
      final policy = TagPolicy(isPremium: _isPremium);
      if (policy.isPremium) {
        // Premium cannot help someone who already has it: say which limit it was.
        final strings = AppStrings.of(context);
        setState(() {
          _notice = strings.tagsDayFullNotice(policy.tagsPerDay);
        });
        return;
      }
      showPremiumSheet(
        context,
        source: PremiumSource.tags,
        contextLabel: AppStrings.of(context).tagsPremiumCapsule,
      );
      return;
    }
    if (_notice != null) setState(() => _notice = null);
    widget.tags.value = [...current, name];
  }

  void _submitField() {
    final text = _field.text;
    if (TagNormalizer.clean(text) == null) return;
    _add(text);
    _field.clear();
  }

  Future<void> _refresh() async {
    await context.read<MoodCubit>().fetchAll();
    if (!mounted) return;
    await context.read<CalendarCubit>().refresh();
  }

  Future<void> _manage(String name) async {
    final strings = AppStrings.of(context);
    final choice = await showDialog<_TagAction>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => SimpleDialog(
        title: Text(name),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, _TagAction.rename),
            child: Text(strings.tagsRename),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, _TagAction.delete),
            child: Text(strings.tagsDelete),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case _TagAction.rename:
        await _rename(name);
      case _TagAction.delete:
        await _delete(name);
    }
  }

  Future<void> _rename(String from) async {
    final strings = AppStrings.of(context);
    final typed = await showDialog<String>(
      context: context,
      useRootNavigator: true,
      builder: (_) => _RenameDialog(initial: from),
    );
    if (typed == null || !mounted) return;
    final target = TagNormalizer.clean(typed);
    if (target == null || target == from) return;

    final merges = await widget.maintenance.wouldMerge(from, target);
    if (!mounted) return;
    if (merges) {
      final confirmed = await _confirm(
        message: strings.tagsMergeConfirm(target),
        action: strings.tagsMergeAction,
      );
      if (!confirmed || !mounted) return;
    }
    final newForm = _vocabulary().canonical(target) ?? target;
    await widget.maintenance.rename(from, target);
    if (!mounted) return;
    widget.tags.value = _renamedIn(widget.tags.value, from, newForm);
    await _refresh();
  }

  Future<void> _delete(String name) async {
    final strings = AppStrings.of(context);
    final days = await widget.maintenance.daysUsing(name);
    if (!mounted) return;
    final confirmed = await _confirm(
      message: strings.tagsDeleteConfirm(name, days),
      action: strings.tagsDelete,
    );
    if (!confirmed || !mounted) return;
    await widget.maintenance.delete(name);
    if (!mounted) return;
    widget.tags.value = [
      for (final tag in widget.tags.value)
        if (!TagNormalizer.sameTag(tag, name)) tag,
    ];
    await _refresh();
  }

  List<String> _renamedIn(List<String> tags, String from, String to) {
    final seen = <String>{};
    final result = <String>[];
    for (final tag in tags) {
      final replacement = TagNormalizer.sameTag(tag, from) ? to : tag;
      if (seen.add(TagNormalizer.key(replacement))) result.add(replacement);
    }
    return result;
  }

  Future<bool> _confirm(
      {required String message, required String action}) async {
    final strings = AppStrings.of(context);
    final result = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final palette = BrandPalette.of(context);
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocListener<MoodCubit, MoodState>(
      listener: (context, state) {
        state.maybeWhen(
          loaded: (entries) => setState(() => _entries = entries),
          orElse: () {},
        );
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: ValueListenableBuilder<List<String>>(
          valueListenable: widget.tags,
          builder: (context, dayTags, _) {
            final vocabulary = _vocabulary();
            final policy = TagPolicy(isPremium: _isPremium);
            final dayFull = dayTags.length >= policy.tagsPerDay;
            final inUse = vocabulary.orderedFor(dayTags);
            final inUseKeys = {for (final n in inUse) TagNormalizer.key(n)};
            final suggestions = [
              for (final s in strings.tagSuggestions)
                if (!inUseKeys.contains(TagNormalizer.key(s))) s,
            ];

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.tagsSheetTitle,
                          style: TextStyle(
                            fontSize: 20,
                            height: 26 / 20,
                            fontWeight: FontWeight.w600,
                            color: palette.text,
                          ),
                        ),
                      ),
                      if (inUse.isNotEmpty)
                        _TextAction(
                          label: _editing ? strings.tagsDone : strings.tagsEdit,
                          onTap: () => setState(() => _editing = !_editing),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.tagsUsage(dayTags.length, policy.tagsPerDay),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: dayFull ? FontWeight.w600 : FontWeight.w400,
                      color: dayFull ? palette.text : palette.textSecondary,
                    ),
                  ),
                  if (_hasUnsaved(dayTags)) ...[
                    const SizedBox(height: 4),
                    Text(
                      strings.tagsUnsavedHint,
                      style: TextStyle(
                        fontSize: 13,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (inUse.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final name in inUse)
                          _SheetChip(
                            label: name,
                            selected: !_editing &&
                                dayTags
                                    .any((t) => TagNormalizer.sameTag(t, name)),
                            editing: _editing,
                            dimmed: !_editing &&
                                dayFull &&
                                !dayTags
                                    .any((t) => TagNormalizer.sameTag(t, name)),
                            onTap: () =>
                                _editing ? _manage(name) : _toggle(name),
                          ),
                      ],
                    ),
                  if (!_editing) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _field,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                            TagNormalizer.maxLength),
                      ],
                      decoration: InputDecoration(
                        hintText: strings.tagsNewHint,
                        counterText: '',
                        suffixIcon: IconButton(
                          tooltip: strings.tagsNewHint,
                          icon: const Icon(Icons.add_rounded),
                          onPressed: _submitField,
                        ),
                      ),
                      onSubmitted: (_) => _submitField(),
                    ),
                    if (suggestions.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        strings.tagsSuggestions,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final name in suggestions)
                            _SheetChip(
                              label: name,
                              selected: false,
                              suggestion: true,
                              dimmed: dayFull,
                              onTap: () => _add(name),
                            ),
                        ],
                      ),
                    ],
                  ],
                  if (_notice != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _notice!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: palette.text,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  GradientPillButton(
                    label: strings.tagsDone,
                    semanticsLabel: strings.tagsDone,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

enum _TagAction { rename, delete }

/// Asks for the new name. It owns its controller: the dialog is still on
/// screen while it animates out, so it cannot be disposed by the caller.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      title: Text(strings.tagsRenameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        inputFormatters: [
          LengthLimitingTextInputFormatter(TagNormalizer.maxLength),
        ],
        decoration: const InputDecoration(counterText: ''),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(strings.tagsRename),
        ),
      ],
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = BrandPalette.of(context);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: palette.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetChip extends StatelessWidget {
  const _SheetChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.suggestion = false,
    this.editing = false,
    this.dimmed = false,
  });

  /// Still tappable (it explains the limit) but looks unavailable.
  final bool dimmed;
  final String label;
  final bool selected;
  final bool suggestion;
  final bool editing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = BrandPalette.of(context);
    final background = selected
        ? palette.ink
        : palette.ink.withValues(alpha: suggestion ? 0.04 : 0.08);
    final foreground = selected
        ? palette.onInk
        : suggestion
            ? palette.textSecondary
            : palette.text;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: dimmed ? 0.45 : 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(999),
                border: suggestion
                    ? Border.all(color: palette.ink.withValues(alpha: 0.12))
                    : null,
              ),
              // widthFactor keeps the chip as wide as its text inside a Wrap.
              child: Center(
                widthFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: foreground,
                        ),
                      ),
                    ),
                    if (editing) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.edit_outlined, size: 14, color: foreground),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
