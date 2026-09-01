import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vamos_app/models/circle_help_draft.dart';
import 'package:vamos_app/screens/circle_assign_person_screen.dart';
import 'package:vamos_app/screens/circle_request_summary_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/utils/task_due_date_label.dart';
import 'package:vamos_app/utils/task_option_pickers.dart';
import 'package:vamos_app/widgets/subtask_style_item_list.dart';

/// Shared configuration step for Circle ready-made and custom help tasks.
class CircleTaskConfigureScreen extends StatefulWidget {
  final CircleHelpDraft draft;

  const CircleTaskConfigureScreen({
    super.key,
    required this.draft,
  });

  @override
  State<CircleTaskConfigureScreen> createState() =>
      _CircleTaskConfigureScreenState();
}

class _CircleTaskConfigureScreenState extends State<CircleTaskConfigureScreen> {
  static const double _backButtonSize = 46;
  static const List<String> _durations = <String>[
    '15 min',
    '30 min',
    '45 min',
    '60 min',
    '90 min',
  ];

  CircleHelpDraft get _draft => widget.draft;
  final GlobalKey<SubtaskStyleItemListState> _shoppingListKey =
      GlobalKey<SubtaskStyleItemListState>();
  late final ScrollController _scrollController;
  late final TextEditingController _customNameController;
  late final TextEditingController _noteController;
  late final TextEditingController _extraController;
  late final TextEditingController _placeController;
  late final TextEditingController _fromController;
  late final TextEditingController _toController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _customNameController = TextEditingController(text: _draft.customName);
    _noteController = TextEditingController(text: _draft.note);
    _extraController = TextEditingController(text: _draft.extraInfo);
    _placeController = TextEditingController(text: _draft.place);
    _fromController = TextEditingController(text: _draft.fromPlace);
    _toController = TextEditingController(text: _draft.toPlace);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _customNameController.dispose();
    _noteController.dispose();
    _extraController.dispose();
    _placeController.dispose();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  void _syncTextFields() {
    _draft.customName = _customNameController.text;
    _draft.note = _noteController.text;
    _draft.extraInfo = _extraController.text;
    _draft.place = _placeController.text;
    _draft.fromPlace = _fromController.text;
    _draft.toPlace = _toController.text;
  }

  Future<void> _pickDateAndTime() async {
    final DateTime? pickedDate = await showCalendarDatePicker(
      context: context,
      initialDay: _draft.date ?? DateTime.now(),
    );
    if (!mounted || pickedDate == null) {
      return;
    }

    setState(() => _draft.date = pickedDate);

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _draft.time ?? TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (!mounted) {
      return;
    }
    if (pickedTime != null) {
      setState(() => _draft.time = pickedTime);
    }
  }

  String? _dateTimeLabel() {
    if (!_draft.hasWhen) {
      return null;
    }
    final List<String> parts = <String>[];
    if (_draft.date != null) {
      parts.add(_formatDate(_draft.date!));
    }
    if (_draft.time != null) {
      parts.add(_formatTime(_draft.time!));
    }
    if (parts.isEmpty) {
      return null;
    }
    return parts.join(' • ');
  }

  Future<void> _pickDuration() async {
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            AppSpacing.md,
            AppSpacing.xxl,
            AppSpacing.xxxl,
          ),
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.bottomSheet),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Jak długo?', style: AppTextStyles.heading),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final String label in _durations)
                  ListTile(
                    title: Text(label, style: AppTextStyles.body),
                    trailing: _draft.durationLabel == label
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () => Navigator.pop(sheetContext, label),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected == null) {
      return;
    }
    setState(() => _draft.durationLabel = selected);
  }

  String _formatTime(TimeOfDay time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime date) {
    return TaskDueDateLabel.forDate(date)?.text ??
        DateFormat('dd.MM.yyyy').format(date);
  }

  double _scrollBottomPadding(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    return AppSpacing.xl + media.viewInsets.bottom;
  }

  Widget _buildNextButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.sm,
        AppSpacing.xxl,
        AppSpacing.lg,
      ),
      child: SizedBox(
        width: double.infinity,
        height: AppSpacing.actionCardHeight,
        child: ElevatedButton(
          onPressed: _goNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.card,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            textStyle: AppTextStyles.button.copyWith(fontSize: 16),
          ),
          child: const Text('Dalej'),
        ),
      ),
    );
  }

  Future<void> _goNext() async {
    _syncTextFields();
    if (_draft.fields.shoppingList) {
      _shoppingListKey.currentState?.syncTo(_draft.subtasks);
    }
    if (!_draft.hasPerson) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CircleAssignPersonScreen(draft: _draft),
        ),
      );
      if (!mounted || !_draft.hasPerson) {
        return;
      }
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CircleRequestSummaryScreen(draft: _draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CircleTaskFields fields = _draft.fields;
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      bottomNavigationBar: ColoredBox(
        color: AppColors.background,
        child: SafeArea(
          top: false,
          child: _buildNextButton(),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            AppSpacing.xl,
            AppSpacing.xxl,
            _scrollBottomPadding(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: _backButtonSize,
                  height: _backButtonSize,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: AppShadows.sm,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                _draft.title,
                style: AppTextStyles.title.copyWith(fontSize: 26),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Uzupełnij szczegóły zadania',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: AppSpacing.xxl),
              if (fields.customName) ...[
                _SectionLabel('Nazwa zadania'),
                _BoxField(
                  controller: _customNameController,
                  hint: 'Np. Pomoc w domu',
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (fields.shoppingList) ...[
                SubtaskStyleItemList(
                  key: _shoppingListKey,
                  initialItems: List<String>.from(_draft.subtasks),
                  title: 'Lista zakupów',
                  hintText: 'Wpisz produkt...',
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (fields.extraInfo) ...[
                _SectionLabel(fields.extraInfoLabel),
                _BoxField(
                  controller: _extraController,
                  hint: 'Dodaj informację',
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (fields.fromPlace) ...[
                _SectionLabel('Skąd?'),
                _BoxField(
                  controller: _fromController,
                  hint: 'Dodaj miejsce',
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (fields.toPlace) ...[
                _SectionLabel('Dokąd?'),
                _BoxField(
                  controller: _toController,
                  hint: 'Dodaj miejsce',
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              _DateTimeRow(
                label: _dateTimeLabel(),
                onTap: _pickDateAndTime,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (fields.place) ...[
                _SectionLabel(fields.placeLabel),
                _BoxField(
                  controller: _placeController,
                  hint: 'Dodaj miejsce',
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (fields.duration) ...[
                _SectionLabel('Jak długo?'),
                _AddRow(
                  label: _draft.durationLabel ?? 'Wybierz czas',
                  trailing: Icons.expand_more,
                  emphasize: _draft.durationLabel == null,
                  onTap: _pickDuration,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (fields.note) ...[
                _SectionLabel('Notatka'),
                _BoxField(
                  controller: _noteController,
                  hint: 'Dodaj notatkę',
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _BoxField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  const _BoxField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.sm,
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.subtitle.copyWith(fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(AppSpacing.lg),
        ),
      ),
    );
  }
}

class _DateTimeRow extends StatelessWidget {
  final String? label;
  final VoidCallback onTap;

  const _DateTimeRow({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValue = label != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data i czas',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                hasValue ? label! : '+ Dodaj termin',
                style: AppTextStyles.body.copyWith(
                  color: hasValue ? AppColors.text : AppColors.primary,
                  fontWeight: hasValue ? FontWeight.w500 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? trailing;
  final bool emphasize;

  const _AddRow({
    required this.label,
    required this.onTap,
    this.trailing,
    this.emphasize = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent =
        emphasize ? AppColors.primary : AppColors.text;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                trailing ?? Icons.add,
                color: accent,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
