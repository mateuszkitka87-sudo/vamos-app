import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/screens/category_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/utils/support_request_actions.dart';
import 'package:vamos_app/utils/task_option_pickers.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late bool isFavorite;
  late List<String> subtasks;
  late Set<int> completedSubtasks;
  late List<TaskAttachment> attachments;
  late String category;
  late DateTime selectedDay;
  TimeOfDay? selectedTime;
  late int reminderValue;
  late String reminderUnit;
  late String repeatType;
  late int repeatCount;
  String? person;
  late String notes;
  late String couponName;
  late String couponDetails;

  final TextEditingController _subtaskController = TextEditingController();
  final FocusNode _subtaskFocusNode = FocusNode();
  final TextEditingController _notesController = TextEditingController();
  final FocusNode _notesFocusNode = FocusNode();
  bool _isAddingSubtask = false;
  bool _ignoreSubtaskFocusLoss = false;
  bool _ignoreNotesFocusLoss = false;
  bool _subtaskCheckboxShifted = false;
  bool _isSubtaskEditorClosing = false;
  bool _subtaskEditorRevealed = false;

  static const Color _couponLime = Color(0xFFD4F56E);

  bool get _isGroceries => widget.task.isGroceriesTask;

  String get _subtasksSectionTitle =>
      _isGroceries ? 'Lista zakupów' : 'Podzadania';

  String _subtasksProgressLabel(int completed, int total) {
    if (_isGroceries) {
      return '$completed / $total produktów ukończonych';
    }
    return '$completed / $total podzadań ukończonych';
  }

  String get _addSubtaskLabel =>
      _isGroceries ? '+ Dodaj produkt' : '+ Dodaj podzadanie';

  String get _subtaskHint =>
      _isGroceries ? 'Wpisz produkt' : 'Wpisz podzadanie';

  @override
  void initState() {
    super.initState();
    isFavorite = widget.task.isFavorite;
    subtasks = List<String>.from(widget.task.subtasks);
    attachments = List<TaskAttachment>.from(widget.task.attachments);
    completedSubtasks = <int>{
      for (int i = 0; i < widget.task.safeCompletedSubtaskCount; i++) i,
    };
    category = widget.task.category;
    selectedDay = widget.task.dueDate ?? DateTime.now();
    selectedTime = const TimeOfDay(hour: 14, minute: 30);
    reminderValue = 15;
    reminderUnit = 'Min';
    repeatType = 'Brak';
    repeatCount = 1;
    if (widget.task.isSupportRequest) {
      final String relationship = widget.task.supportForPerson.trim();
      final String fullName = widget.task.supportPersonDisplayName.trim();
      if (fullName.isNotEmpty && relationship.isNotEmpty) {
        person = '$relationship · $fullName';
      } else if (relationship.isNotEmpty) {
        person = relationship;
      } else if (fullName.isNotEmpty) {
        person = fullName;
      } else {
        person = null;
      }
      if (widget.task.dueDate != null) {
        selectedTime = TimeOfDay(
          hour: widget.task.dueDate!.hour,
          minute: widget.task.dueDate!.minute,
        );
      }
    } else {
      person = null;
    }
    notes = '';
    couponName = 'Vamos Fresh';
    couponDetails = '−20% na usługę sprzątania';
    _notesController.text = notes;
    _subtaskFocusNode.addListener(_onSubtaskFocusChanged);
    _notesFocusNode.addListener(_onNotesFocusChanged);
  }

  String get _dateLabel => DateFormat('dd/MM/yyyy').format(selectedDay);

  String get _timeLabel {
    if (selectedTime == null) {
      return '—';
    }
    final hour = selectedTime!.hour.toString().padLeft(2, '0');
    final minute = selectedTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get _reminderLabel => '$reminderValue $reminderUnit';

  String get _personLabel => person ?? '—';

  Future<void> _openDatePicker() async {
    final DateTime? picked = await showCalendarDatePicker(
      context: context,
      initialDay: selectedDay,
    );

    if (picked != null) {
      setState(() {
        selectedDay = picked;
      });
    }
  }

  Future<void> _openTimePicker() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                  onPrimary: AppColors.card,
                  surface: AppColors.card,
                  onSurface: AppColors.text,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  Future<void> _openCategoryScreen() async {
    final String? result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryScreen(
          selectedCategory: category.trim().isEmpty ? null : category,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        category = result;
      });
    }
  }

  Future<void> _openReminderDialog() async {
    final ReminderSelection? result = await showReminderDialog(
      context: context,
      reminderValue: reminderValue,
      reminderUnit: reminderUnit,
    );

    if (result != null) {
      setState(() {
        reminderValue = result.value;
        reminderUnit = result.unit;
      });
    }
  }

  Future<void> _openRepeatDialog() async {
    final RepeatSelection? result = await showRepeatDialog(
      context: context,
      selectedDay: selectedDay,
      selectedTime: selectedTime,
      repeatType: repeatType,
      repeatCount: repeatCount,
    );

    if (result != null) {
      setState(() {
        repeatType = result.type;
        repeatCount = result.count;
      });
    }
  }

  Future<void> _openPersonPicker() async {
    final String? result = await showPersonPicker(
      context: context,
      selectedPerson: person,
    );

    if (result != null) {
      setState(() {
        person = result;
      });
    }
  }

  void _addAttachment() {
    showAttachmentPickerSheet(
      context: context,
      onAttachmentSelected: (TaskAttachment attachment) {
        setState(() {
          attachments.add(attachment);
        });
      },
    );
  }

  @override
  void dispose() {
    _subtaskFocusNode.removeListener(_onSubtaskFocusChanged);
    _notesFocusNode.removeListener(_onNotesFocusChanged);
    _subtaskController.dispose();
    _subtaskFocusNode.dispose();
    _notesController.dispose();
    _notesFocusNode.dispose();
    super.dispose();
  }

  void _onSubtaskFocusChanged() {
    if (_ignoreSubtaskFocusLoss || _isSubtaskEditorClosing) {
      return;
    }
    if (!_subtaskFocusNode.hasFocus && _isAddingSubtask) {
      _finishSubtaskEditing();
    }
  }

  void _onNotesFocusChanged() {
    if (_ignoreNotesFocusLoss) {
      return;
    }
    if (!_notesFocusNode.hasFocus) {
      _saveNotes();
    }
    setState(() {});
  }

  void _focusNotes() {
    _notesFocusNode.requestFocus();
  }

  void _saveNotes() {
    final String nextNotes = _notesController.text.trim();
    if (notes == nextNotes) {
      return;
    }
    setState(() {
      notes = nextNotes;
    });
  }

  void _finishNotesEditing() {
    _ignoreNotesFocusLoss = true;
    _saveNotes();
    _notesFocusNode.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ignoreNotesFocusLoss = false;
    });
  }

  void _startAddingSubtask() {
    _ignoreSubtaskFocusLoss = true;
    setState(() {
      _isAddingSubtask = true;
      _subtaskEditorRevealed = false;
      _isSubtaskEditorClosing = false;
      _subtaskCheckboxShifted = false;
      _subtaskController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isAddingSubtask) {
        return;
      }

      _subtaskFocusNode.requestFocus();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_isAddingSubtask) {
          return;
        }

        if (!_subtaskFocusNode.hasFocus) {
          _subtaskFocusNode.requestFocus();
        }

        setState(() {
          _subtaskEditorRevealed = true;
          _subtaskCheckboxShifted = true;
        });

        _ignoreSubtaskFocusLoss = false;
      });
    });
  }

  Future<void> _finishSubtaskEditing() async {
    if (!_isAddingSubtask || _isSubtaskEditorClosing) {
      return;
    }

    final String text = _subtaskController.text.trim();

    _ignoreSubtaskFocusLoss = true;
    _subtaskFocusNode.unfocus();

    setState(() {
      _isSubtaskEditorClosing = true;
      _subtaskCheckboxShifted = false;
      _subtaskEditorRevealed = false;
    });

    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) {
      return;
    }

    setState(() {
      if (text.isNotEmpty) {
        subtasks.add(text);
      }
      _isAddingSubtask = false;
      _isSubtaskEditorClosing = false;
      _subtaskEditorRevealed = false;
      _subtaskController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ignoreSubtaskFocusLoss = false;
    });
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.sm,
      );

  static const Color _inactiveDetailBorder = Color(0xFFE8E8E8);

  bool _isDetailCardActive(String value) {
    final String normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }
    if (normalized == '—' ||
        normalized == '–' ||
        normalized == '-' ||
        normalized == 'brak' ||
        normalized == 'none' ||
        normalized == 'kategoria') {
      return false;
    }
    return true;
  }

  BoxDecoration _detailCardDecoration({required bool isActive}) {
    return BoxDecoration(
      color: isActive ? AppColors.primaryLight : AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(
        color: isActive
            ? AppColors.primary.withValues(alpha: 0.28)
            : _inactiveDetailBorder,
      ),
      boxShadow: AppShadows.sm,
    );
  }

  Widget _iconButton({
    required Widget child,
    VoidCallback? onTap,
  }) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.md),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int completedCount = completedSubtasks.length;
    final int totalSubtasks = subtasks.length;
    final double progress =
        totalSubtasks == 0 ? 0 : completedCount / totalSubtasks;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        Navigator.of(context).pop(_buildUpdatedTask());
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (_isAddingSubtask) {
              _finishSubtaskEditing();
            } else if (_notesFocusNode.hasFocus) {
              _finishNotesEditing();
            } else {
              FocusScope.of(context).unfocus();
            }
          },
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      _buildHeader(),
                      const SizedBox(height: AppSpacing.xl),
                      _buildTaskTitle(),
                      if (widget.task.isAcceptedSupport) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _buildAcceptedHelpBadge(),
                      ],
                      const SizedBox(height: AppSpacing.xxxl),
                      _buildSubtasksCard(
                        progress,
                        completedCount,
                        totalSubtasks,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      _buildDetailsGrid(),
                      const SizedBox(height: AppSpacing.xxl),
                      _buildAttachmentsCard(),
                      const SizedBox(height: AppSpacing.xxl),
                      _buildCouponCard(),
                      const SizedBox(height: AppSpacing.xxl),
                      _buildNotesCard(),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),
              ClipRect(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    opacity: _isAddingSubtask ? 0 : 1,
                    child: IgnorePointer(
                      ignoring: _isAddingSubtask,
                      child: _isAddingSubtask
                          ? const SizedBox(width: double.infinity)
                          : widget.task.isAvailableSupport
                              ? _buildSupportAcceptButton()
                              : _buildSaveButton(),
                    ),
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

  Widget _buildHeader() {
    return Row(
      children: [
        _iconButton(
          onTap: () => Navigator.pop(context, _buildUpdatedTask()),
          child: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: AppColors.text,
          ),
        ),
        const Spacer(),
        _iconButton(
          onTap: () {
            setState(() {
              isFavorite = !isFavorite;
            });
          },
          child: Icon(
            isFavorite ? Icons.star : Icons.star_border,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _iconButton(
          child: PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            iconSize: 22,
            icon: const Icon(
              Icons.more_horiz,
              color: AppColors.text,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Text('Edytuj'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Usuń'),
              ),
            ],
            onSelected: (_) {},
          ),
        ),
      ],
    );
  }

  Widget _buildTaskTitle() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: double.infinity,
        child: Text(
          widget.task.isAcceptedSupport
              ? widget.task.acceptedHelpDisplayTitle
              : widget.task.title,
          softWrap: true,
          style: AppTextStyles.title.copyWith(
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildAcceptedHelpBadge() {
    return Row(
      children: [
        const Icon(
          Icons.volunteer_activism_rounded,
          size: 18,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'Zadanie z Pomocy',
          style: AppTextStyles.subtitle.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSubtaskCheckbox({required bool isChecked}) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<bool>(isChecked),
      tween: Tween<double>(begin: 0.90, end: 1.0),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: isChecked ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          opacity: isChecked ? 1 : 0,
          child: const Icon(
            Icons.done_rounded,
            size: 14,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildSubtasksCard(
    double progress,
    int completedCount,
    int totalSubtasks,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  _subtasksSectionTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  _subtasksProgressLabel(completedCount, totalSubtasks),
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            tween: Tween<double>(begin: 0, end: progress),
            builder: (context, value, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: AppColors.primaryLight,
                  color: AppColors.primary,
                ),
              );
            },
          ),
          if (subtasks.isNotEmpty || _isAddingSubtask) ...[
            const SizedBox(height: AppSpacing.xl),
            ...List.generate(subtasks.length, (index) {
              final bool isCompleted = completedSubtasks.contains(index);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isCompleted) {
                        completedSubtasks.remove(index);
                      } else {
                        completedSubtasks.add(index);
                      }
                    });
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildSubtaskCheckbox(isChecked: isCompleted),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          subtasks[index],
                          style: AppTextStyles.body.copyWith(
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: isCompleted
                                ? AppColors.subtitle
                                : AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            if (_isAddingSubtask)
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: _subtaskEditorRevealed ? 1 : 0,
                ),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) {
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(
                        -4 * (1 - t),
                        7 * (1 - t),
                      ),
                      child: child,
                    ),
                  );
                },
                child: Padding(
                  key: const ValueKey('subtask-editor'),
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    color: AppColors.primary.withValues(
                      alpha: _isSubtaskEditorClosing ? 0 : 0.08,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          AnimatedPadding(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            padding: EdgeInsets.only(
                              left: _subtaskCheckboxShifted ? 4 : 0,
                            ),
                            child: _buildSubtaskCheckbox(isChecked: false),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: TextField(
                              controller: _subtaskController,
                              focusNode: _subtaskFocusNode,
                              autofocus: true,
                              enabled: !_isSubtaskEditorClosing,
                              textInputAction: TextInputAction.done,
                              cursorColor: AppColors.primary,
                              style: AppTextStyles.body,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                isDense: true,
                                filled: false,
                                fillColor: Colors.transparent,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                hintText: _subtaskHint,
                                hintStyle: AppTextStyles.subtitle,
                              ),
                              onSubmitted: (_) {
                                _finishSubtaskEditing();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: _isAddingSubtask ? 0 : 1,
            child: IgnorePointer(
              ignoring: _isAddingSubtask,
              child: GestureDetector(
                onTap: _startAddingSubtask,
                child: Text(
                  _addSubtaskLabel,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsGrid() {
    final List<
        ({
          IconData icon,
          String label,
          String value,
          VoidCallback onTap,
        })> items = [
      (
        icon: Icons.calendar_month_outlined,
        label: 'Data',
        value: _dateLabel,
        onTap: _openDatePicker,
      ),
      (
        icon: Icons.access_time,
        label: 'Godzina',
        value: _timeLabel,
        onTap: _openTimePicker,
      ),
      (
        icon: Icons.sell_outlined,
        label: 'Kategoria',
        value: category.trim().isEmpty ? 'Kategoria' : category,
        onTap: _openCategoryScreen,
      ),
      (
        icon: Icons.notifications_none,
        label: 'Przypomnienie',
        value: _reminderLabel,
        onTap: _openReminderDialog,
      ),
      (
        icon: Icons.person_outline,
        label: 'Osoba',
        value: _personLabel,
        onTap: _openPersonPicker,
      ),
      (
        icon: Icons.repeat,
        label: 'Powtarzanie',
        value: repeatType,
        onTap: _openRepeatDialog,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final bool isActive = _isDetailCardActive(item.value);
        final Color iconColor =
            isActive ? AppColors.primary : AppColors.subtitle;
        final Color labelColor = AppColors.subtitle;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOutCubicEmphasized,
          decoration: _detailCardDecoration(isActive: isActive),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, color: iconColor, size: 20),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 12,
                        color: labelColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.value,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.text,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.attach_file,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Załączniki',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: _addAttachment,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add,
                    color: AppColors.card,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          if (attachments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            ...attachments.map(_buildAttachmentRow),
          ] else ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Brak załączników',
              style: AppTextStyles.subtitle,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttachmentRow(TaskAttachment attachment) {
    final String extension = attachment.name.contains('.')
        ? attachment.name.split('.').last.toUpperCase()
        : 'PLIK';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                attachment.isImage
                    ? Icons.image_outlined
                    : Icons.insert_drive_file_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attachment.name,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$extension · —',
                    style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert,
                color: AppColors.subtitle,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'open', child: Text('Otwórz')),
                PopupMenuItem(value: 'remove', child: Text('Usuń')),
              ],
              onSelected: (_) {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.12),
            _couponLime.withValues(alpha: 0.55),
            AppColors.primaryLight,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
          ...AppShadows.sm,
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _couponLime,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: AppShadows.sm,
            ),
            child: const Icon(
              Icons.confirmation_num_rounded,
              color: AppColors.primaryDark,
              size: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kupon',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  couponName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  couponDetails,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.text.withValues(alpha: 0.78),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              boxShadow: AppShadows.sm,
            ),
            child: Text(
              '−20%',
              style: AppTextStyles.body.copyWith(
                color: AppColors.card,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    final bool isEditingNotes = _notesFocusNode.hasFocus;

    return GestureDetector(
      onTap: _focusNotes,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: _cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.notes_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Notatki',
                  style: AppTextStyles.cardTitle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.input),
                border: Border.all(
                  color: isEditingNotes
                      ? AppColors.primary
                      : AppColors.border,
                ),
              ),
              child: TextField(
                controller: _notesController,
                focusNode: _notesFocusNode,
                minLines: 3,
                maxLines: 6,
                textInputAction: TextInputAction.done,
                cursorColor: AppColors.primary,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'Dodaj notatkę do tego zadania...',
                  hintStyle: AppTextStyles.subtitle,
                ),
                onSubmitted: (_) {
                  _finishNotesEditing();
                },
                onTapOutside: (_) {
                  _finishNotesEditing();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportAcceptButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxxl,
        AppSpacing.md,
        AppSpacing.xxxl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _acceptSupportTask,
            child: Container(
              width: double.infinity,
              height: AppSpacing.actionCardHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.94),
                    AppColors.primaryDark.withValues(alpha: 0.98),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.button),
                boxShadow: AppShadows.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Akceptuj zadanie',
                    style: AppTextStyles.button,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => Navigator.pop(context, _buildUpdatedTask()),
            child: Text(
              'Zapisz zmiany',
              style: AppTextStyles.subtitle.copyWith(
                color: AppColors.magenta,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _acceptSupportTask() {
    final bool ok = acceptSupportRequest(widget.task.supportRequestId);
    if (!ok || !mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Zadanie zostało przyjęte'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(milliseconds: 1600),
      ),
    );
    Navigator.pop(
      context,
      _buildUpdatedTask().copyWith(supportAccepted: true),
    );
  }

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxxl,
        AppSpacing.md,
        AppSpacing.xxxl,
        AppSpacing.xl,
      ),
      child: GestureDetector(
        onTap: () => Navigator.pop(context, _buildUpdatedTask()),
        child: Container(
          width: double.infinity,
          height: AppSpacing.actionCardHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.94),
                AppColors.primaryDark.withValues(alpha: 0.98),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.button),
            boxShadow: AppShadows.sm,
          ),
          child: Center(
            child: Text(
              'Zapisz',
              style: AppTextStyles.button,
            ),
          ),
        ),
      ),
    );
  }

  TaskModel _buildUpdatedTask() {
    return widget.task.copyWith(
      isFavorite: isFavorite,
      subtasks: List<String>.from(subtasks),
      attachments: List<TaskAttachment>.from(attachments),
      category: category,
      dueDate: selectedDay,
      completedSubtaskCount: completedSubtasks.length,
    );
  }
}
