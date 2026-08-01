import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/screens/calendar_screen.dart';
import 'package:vamos_app/screens/date_time_screen.dart';
import 'package:vamos_app/screens/task_detail_screen.dart';
import 'package:vamos_app/data/calendar_demo_preview.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/widgets/calendar/calendar_empty_state.dart';
import 'package:vamos_app/widgets/calendar/calendar_list_divider.dart';
import 'package:vamos_app/widgets/calendar/calendar_task_row.dart';
import 'package:vamos_app/utils/task_due_date_label.dart';
import 'package:vamos_app/utils/task_option_pickers.dart';
import 'category_screen.dart';

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  final List<TaskModel> tasks = [];

  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  int _selectedNavIndex = 0;
  final Map<String, bool> _calendarTaskCompletion = <String, bool>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      floatingActionButton: GestureDetector(
        onTap: () {
          _showAddTaskModal(context);
        },

        child: Padding(
          padding: const EdgeInsets.only(bottom: 30, right: 4),

          child: Container(
            width: 48,
            height: 48,

            decoration: BoxDecoration(
              color: Colors.white,

              border: Border.all(color: const Color(0xFFB85FE5), width: 2),

              borderRadius: BorderRadius.circular(14),
            ),

            child: const Icon(Icons.add, size: 24, color: Color(0xFFB85FE5)),
          ),
        ),
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6FF),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),

        child: BottomNavigationBar(
          currentIndex: _selectedNavIndex,
          onTap: (index) => setState(() => _selectedNavIndex = index),

          type: BottomNavigationBarType.fixed,

          backgroundColor: Colors.transparent,

          elevation: 0,

          selectedItemColor: const Color(0xFFB85FE5),

          unselectedItemColor: const Color(0xFF777777),

          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),

          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.check_box_outlined),
              label: 'Zadania',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              label: 'Kalendarz',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.groups_outlined),
              label: 'Twój\nkrąg',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),

          child: Column(
            children: [
              const SizedBox(height: 14),

              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  Text(
                    'Vamos',

                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  Row(
                    children: [
                      const Icon(Icons.search, size: 22),

                      const SizedBox(width: 16),

                      const Icon(Icons.notifications_none, size: 22),

                      const SizedBox(width: 16),

                      Container(
                        width: 34,
                        height: 34,

                        decoration: BoxDecoration(
                          color: Colors.black,

                          borderRadius: BorderRadius.circular(6),
                        ),

                        child: const Icon(
                          Icons.pets,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              if (_selectedNavIndex == 0) ...[
                // CATEGORY BAR
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,

                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),

                        borderRadius: BorderRadius.circular(10),
                      ),

                      child: const Icon(Icons.star_border, size: 22),
                    ),

                    const SizedBox(width: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),

                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFB85FE5)),

                        borderRadius: BorderRadius.circular(10),
                      ),

                      child: Text(
                        'Wszystkie',

                        style: GoogleFonts.poppins(
                          color: const Color(0xFFB85FE5),

                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Icon(Icons.add, size: 26),
                  ],
                ),

                const SizedBox(height: 18),

                Container(height: 1, color: const Color(0xFFEAEAEA)),

                const SizedBox(height: 22),

                // FILTERS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Row(
                      children: [
                        const Icon(Icons.dashboard_customize_outlined, size: 24),

                        const SizedBox(width: 2),

                        const Icon(Icons.chevron_right, size: 22),
                      ],
                    ),

                    Row(
                      children: [
                        _topActionIcon(Icons.group_add_outlined),

                        const SizedBox(width: 8),

                        _topActionIcon(Icons.groups_2_outlined),

                        const SizedBox(width: 8),

                        _topActionIcon(Icons.sort),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Expanded(child: _buildTaskList()),
              ] else if (_selectedNavIndex == 1) ...[
                Expanded(
                  child: CalendarScreen(
                    taskListBuilder: _buildTaskListForCalendar,
                  ),
                ),
              ] else ...[
                Expanded(
                  child: Center(
                    child: Text(
                      'Wkrótce',
                      style: AppTextStyles.subtitle,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Image.asset(
                'assets/images/12223.png',
                width: 200,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Dodaj swoje pierwsze zadanie',

              textAlign: TextAlign.center,

              style: GoogleFonts.poppins(
                fontSize: 24,

                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Zorganizuj dzień i zacznij działać 🚀',

              textAlign: TextAlign.center,

              style: GoogleFonts.poppins(
                fontSize: 15,

                color: const Color(0xFF8A8A8A),
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedList(
      key: _listKey,

      initialItemCount: tasks.length,

      itemBuilder: (context, index, animation) {
        final task = tasks[index];

        return SizeTransition(
          sizeFactor: CurvedAnimation(
            parent: animation,

            curve: Curves.easeOutCubic,
          ),

          child: FadeTransition(
            opacity: animation,

            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, -0.04),

                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,

                      curve: Curves.easeOutQuart,
                    ),
                  ),

              child: _taskCard(task),
            ),
          ),
        );
      },
    );
  }

  String _calendarTaskKey(TaskModel task) => '${task.title}_${task.hashCode}';

  bool _isCalendarTaskCompleted(TaskModel task, DateTime selectedDay) {
    final String key = _calendarTaskKey(task);
    if (_calendarTaskCompletion.containsKey(key)) {
      return _calendarTaskCompletion[key]!;
    }

    final bool? previewCompletion =
        CalendarDemoPreview.initialCompletionFor(task, selectedDay);
    if (previewCompletion != null) {
      return previewCompletion;
    }

    return false;
  }

  void _toggleCalendarTaskCompleted(TaskModel task, bool completed) {
    setState(() {
      _calendarTaskCompletion[_calendarTaskKey(task)] = completed;
    });
  }

  Widget _buildTaskListForCalendar(DateTime selectedDay) {
    final List<TaskModel> previewTasks =
        CalendarDemoPreview.tasksForDay(selectedDay);
    final CalendarDayInfo dayInfo = CalendarDemoData.forDay(selectedDay);

    List<TaskModel> visibleTasks;
    Map<String, CalendarPreviewTaskItem> syntheticByTitle =
        <String, CalendarPreviewTaskItem>{};

    if (previewTasks.isNotEmpty) {
      visibleTasks = previewTasks;
    } else if (dayInfo.totalTaskCount > 0) {
      final List<CalendarPreviewTaskItem> synthetic =
          CalendarDemoPreview.syntheticItemsFor(
        selectedDay,
        dayInfo.overdueCount,
        dayInfo.plannedCount,
        dayInfo.completedCount,
      );
      for (final CalendarPreviewTaskItem item in synthetic) {
        syntheticByTitle[item.task.title] = item;
      }
      visibleTasks = synthetic.map((item) => item.task).toList();
    } else {
      visibleTasks = tasks;
    }

    if (visibleTasks.isEmpty) {
      return const CalendarEmptyState();
    }

    return Column(
      children: [
        for (int i = 0; i < visibleTasks.length; i++) ...[
          Builder(
            builder: (context) {
              final TaskModel task = visibleTasks[i];
              final CalendarPreviewTaskItem? previewItem =
                  CalendarDemoPreview.itemFor(task, selectedDay) ??
                      syntheticByTitle[task.title];

              return CalendarTaskRow(
                task: task,
                isCompleted: _isCalendarTaskCompleted(task, selectedDay),
                time: previewItem?.time,
                category: previewItem?.category,
                showReminder: previewItem?.hasReminder ?? false,
                onCompletedChanged: (completed) {
                  _toggleCalendarTaskCompleted(task, completed);
                },
                onOpen: () {
                  if (previewTasks.isNotEmpty ||
                      syntheticByTitle.isNotEmpty) {
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskDetailScreen(task: task),
                    ),
                  );
                },
              );
            },
          ),
          if (i < visibleTasks.length - 1) const CalendarListDivider(),
        ],
      ],
    );
  }

  Widget _taskCard(TaskModel task) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: () async {
            final int taskIndex = tasks.indexOf(task);
            final TaskModel? updated = await Navigator.push<TaskModel>(
              context,
              MaterialPageRoute(
                builder: (context) => TaskDetailScreen(task: task),
              ),
            );
            if (updated != null && mounted && taskIndex >= 0) {
              setState(() {
                tasks[taskIndex] = updated;
              });
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 5,
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  task.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Icon(
                                task.isFavorite
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.orange,
                                size: 24,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _buildTaskMetadata(task),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFEAEAEA),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskMetadata(TaskModel task) {
    final TaskDueDateLabel? dueLabel = TaskDueDateLabel.forDate(task.dueDate);
    final List<Widget> items = <Widget>[];

    if (dueLabel != null) {
      items.add(_metadataDueDate(dueLabel));
    }

    items.add(_metadataCategory(task.category));

    if (task.hasSubtasks) {
      items.add(
        _metadataSubtasks(
          completed: task.safeCompletedSubtaskCount,
          total: task.totalSubtaskCount,
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Flexible(child: items[i]),
        ],
      ],
    );
  }

  static const Color _categoryTeal = Color(0xFF2EC4B6);

  Widget _metadataDueDate(TaskDueDateLabel label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.useCalendarIcon)
          Icon(
            Icons.calendar_month,
            size: 14,
            color: label.color,
          )
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: label.color,
              shape: BoxShape.circle,
            ),
          ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.2,
              color: label.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metadataCategory(String category) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.apps,
          size: 14,
          color: _categoryTeal,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.2,
              color: AppColors.subtitle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metadataSubtasks({
    required int completed,
    required int total,
  }) {
    final Color color;
    if (completed <= 0) {
      color = AppColors.subtitle;
    } else if (completed >= total) {
      color = AppColors.success;
    } else {
      color = AppColors.primary;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_box_outlined,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          '$completed/$total',
          maxLines: 1,
          style: GoogleFonts.poppins(
            fontSize: 12,
            height: 1.2,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  static Widget _topActionIcon(IconData icon) {
    return Container(
      width: 30,
      height: 30,

      decoration: BoxDecoration(
        color: Colors.black,

        borderRadius: BorderRadius.circular(4),
      ),

      child: Icon(icon, color: Colors.white, size: 17),
    );
  }

  static BoxDecoration _addTaskCardDecoration() {
    return BoxDecoration(
      color: AppColors.card,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadius.card),
      boxShadow: AppShadows.sm,
    );
  }

  static Widget _addTaskActionCard({
    required IconData icon,
    required String title,
  }) {
    return Container(
      height: AppSpacing.actionCardHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: _addTaskCardDecoration(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.actionLabel,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _addTaskCreateButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: AppSpacing.actionCardHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.92),
              AppColors.primaryDark.withValues(alpha: 0.96),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: AppShadows.elevated,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppSpacing.xl,
              height: AppSpacing.xl,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.card, width: 1.5),
              ),
              child: const Icon(
                Icons.add,
                color: AppColors.card,
                size: 16,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Utwórz',
              style: AppTextStyles.actionLabel.copyWith(
                color: AppColors.card,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _smallActionTile({
    required IconData icon,
    required String title,
  }) {
    return _addTaskActionCard(icon: icon, title: title);
  }

  static Widget _attachmentCard({
    required TaskAttachment attachment,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.input),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: [
          Icon(
            attachment.isImage
                ? Icons.image_outlined
                : Icons.insert_drive_file_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              attachment.name,
              style: AppTextStyles.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: onRemove,
            child: const Padding(
              padding: EdgeInsets.only(left: AppSpacing.sm),
              child: Icon(
                Icons.close,
                color: AppColors.subtitle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskModal(BuildContext context) {
    final titleController = TextEditingController();

    final ScrollController scrollController = ScrollController();

    final List<TextEditingController> subtaskControllers = [];

    final List<FocusNode> subtaskFocusNodes = [];

    bool isFavorite = false;

    bool favoriteAnimation = false;

    bool addAnimation = false;

    String selectedCategory = 'Dom';

    DateTimeSelection? dateTimeSelection;

    String? selectedPerson;

    final List<TaskAttachment> selectedAttachments = [];

    showModalBottomSheet(
      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.transparent,

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> addSubtask() async {
              final controller = TextEditingController();

              final focusNode = FocusNode();

              subtaskControllers.add(controller);

              subtaskFocusNodes.add(focusNode);

              setModalState(() {
                addAnimation = true;
              });

              await Future.delayed(const Duration(milliseconds: 180));

              setModalState(() {
                addAnimation = false;
              });

              await Future.delayed(const Duration(milliseconds: 100));

              focusNode.requestFocus();

              await Future.delayed(const Duration(milliseconds: 250));

              scrollController.animateTo(
                scrollController.position.maxScrollExtent,

                duration: const Duration(milliseconds: 250),

                curve: Curves.easeOut,
              );
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),

              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  AppSpacing.md,
                  AppSpacing.xxl,
                  AppSpacing.xxxl,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.bottomSheet),
                  ),
                  boxShadow: AppShadows.card,
                ),

                child: SingleChildScrollView(
                  controller: scrollController,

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

                      // TITLE
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: titleController,
                                  autofocus: true,
                                  minLines: 1,
                                  maxLines: null,
                                  maxLength: TaskModel.maxTitleLength,
                                  buildCounter: (
                                    context, {
                                    required currentLength,
                                    required isFocused,
                                    maxLength,
                                  }) =>
                                      const SizedBox.shrink(),
                                  textInputAction: TextInputAction.done,
                                  keyboardType: TextInputType.multiline,
                                  cursorColor: AppColors.primary,
                                  style: AppTextStyles.taskTitle,
                                  decoration: InputDecoration(
                                    hintText: 'Wpisz nazwę zadania',
                                    hintStyle: AppTextStyles.taskTitleHint,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      vertical: AppSpacing.xs,
                                    ),
                                    isCollapsed: true,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Container(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          GestureDetector(
                            onTap: () async {
                              setModalState(() {
                                isFavorite = !isFavorite;
                                favoriteAnimation = true;
                              });

                              await Future.delayed(
                                const Duration(milliseconds: 260),
                              );

                              setModalState(() {
                                favoriteAnimation = false;
                              });
                            },
                            child: SizedBox(
                              width: AppSpacing.xxxl,
                              height: AppSpacing.xxxl,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AnimatedScale(
                                    duration:
                                        const Duration(milliseconds: 260),
                                    scale: favoriteAnimation ? 1.0 : 0.94,
                                    child: AnimatedOpacity(
                                      duration: const Duration(
                                        milliseconds: 260,
                                      ),
                                      opacity: favoriteAnimation ? 1 : 0,
                                      child: Container(
                                        width: AppSpacing.xxl,
                                        height: AppSpacing.xxl,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primaryLight,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    isFavorite
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: isFavorite
                                        ? AppColors.primary
                                        : AppColors.subtitle,
                                    size: 26,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      // SUBTASKS
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...List.generate(subtaskControllers.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                  vertical: AppSpacing.md,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.input,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: subtaskControllers[index],
                                        focusNode: subtaskFocusNodes[index],
                                        textInputAction: TextInputAction.done,
                                        cursorColor: AppColors.primary,
                                        style: AppTextStyles.body,
                                        decoration: InputDecoration(
                                          hintText: 'Wpisz podzadanie',
                                          hintStyle: AppTextStyles.subtitle,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          isCollapsed: true,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setModalState(() {
                                          subtaskControllers.removeAt(index);
                                          subtaskFocusNodes.removeAt(index);
                                        });
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.only(
                                          left: AppSpacing.sm,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          color: AppColors.subtitle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () async {
                                await addSubtask();
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOut,
                                width: double.infinity,
                                height: AppSpacing.actionCardHeight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xl,
                                ),
                                decoration: BoxDecoration(
                                  color: addAnimation
                                      ? AppColors.primary.withValues(
                                          alpha: 0.08,
                                        )
                                      : AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.input,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Dodaj podzadanie',
                                      style: AppTextStyles.subtitle,
                                    ),
                                    const Icon(
                                      Icons.add,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // ACTION BUTTONS
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.card),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CategoryScreen(
                                      selectedCategory: selectedCategory,
                                    ),
                                  ),
                                );

                                if (result != null) {
                                  setModalState(() {
                                    selectedCategory = result as String;
                                  });
                                }
                              },
                              child: _addTaskActionCard(
                                icon: Icons.sell_outlined,
                                title: selectedCategory,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),

                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final result =
                                    await Navigator.push<DateTimeSelection>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DateTimeScreen(
                                      initialDay:
                                          dateTimeSelection?.selectedDay,
                                      initialTime:
                                          dateTimeSelection?.selectedTime,
                                      initialReminderValue:
                                          dateTimeSelection?.reminderValue,
                                      initialReminderUnit:
                                          dateTimeSelection?.reminderUnit,
                                      initialRepeatType:
                                          dateTimeSelection?.repeatType,
                                      initialRepeatCount:
                                          dateTimeSelection?.repeatCount,
                                    ),
                                  ),
                                );

                                if (result != null) {
                                  setModalState(() {
                                    dateTimeSelection = result;
                                  });
                                }
                              },
                              child: _smallActionTile(
                                icon: Icons.calendar_month,
                                title: dateTimeSelection?.dateLabel ??
                                    'Data i czas',
                              ),
                            ),
                          ),

                          const SizedBox(width: AppSpacing.sm),

                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final result = await showPersonPicker(
                                  context: context,
                                  selectedPerson: selectedPerson,
                                );

                                if (result != null) {
                                  setModalState(() {
                                    selectedPerson = result;
                                  });
                                }
                              },
                              child: _smallActionTile(
                                icon: Icons.person_add_alt_1,
                                title: selectedPerson ?? 'Dodaj osobę',
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      Row(
                        children: [
                          Expanded(
                            child: _smallActionTile(
                              icon: Icons.confirmation_num_outlined,
                              title: 'Dodaj kupon',
                            ),
                          ),

                          const SizedBox(width: AppSpacing.sm),

                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                showAttachmentPickerSheet(
                                  context: context,
                                  onAttachmentSelected: (attachment) {
                                    setModalState(() {
                                      selectedAttachments.add(attachment);
                                    });
                                  },
                                );
                              },
                              child: _smallActionTile(
                                icon: Icons.attach_file,
                                title: 'Pliki',
                              ),
                            ),
                          ),

                          const SizedBox(width: AppSpacing.sm),

                          Expanded(
                            child: _addTaskCreateButton(
                              onTap: () {
                                final subtasks = subtaskControllers
                                    .map((e) => e.text)
                                    .where((e) => e.trim().isNotEmpty)
                                    .toList();

                                if (titleController.text.trim().isEmpty) {
                                  return;
                                }

                                final newTask = TaskModel(
                                  title: titleController.text.trim(),
                                  isFavorite: isFavorite,
                                  subtasks: subtasks,
                                  attachments:
                                      List<TaskAttachment>.from(
                                    selectedAttachments,
                                  ),
                                  category: selectedCategory,
                                  dueDate: dateTimeSelection?.selectedDay,
                                );

                                setState(() {
                                  tasks.insert(0, newTask);
                                });

                                _listKey.currentState?.insertItem(
                                  0,
                                  duration: const Duration(milliseconds: 850),
                                );

                                Navigator.pop(context);
                              },
                            ),
                          ),
                        ],
                      ),

                      if (selectedAttachments.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Column(
                          children: List.generate(
                            selectedAttachments.length,
                            (index) {
                              return _attachmentCard(
                                attachment: selectedAttachments[index],
                                onRemove: () {
                                  setModalState(() {
                                    selectedAttachments.removeAt(index);
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
