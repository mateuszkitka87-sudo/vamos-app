import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/data/calendar_demo_preview.dart';
import 'package:vamos_app/data/category_repository.dart';
import 'package:vamos_app/data/home_category_provider.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/screens/calendar_screen.dart';
import 'package:vamos_app/screens/date_time_screen.dart';
import 'package:vamos_app/screens/task_detail_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/calendar/calendar_empty_state.dart';
import 'package:vamos_app/widgets/calendar/calendar_list_divider.dart';
import 'package:vamos_app/widgets/calendar/calendar_task_row.dart';
import 'package:vamos_app/widgets/completed_tasks_section.dart';
import 'package:vamos_app/widgets/home_category_bar.dart';
import 'package:vamos_app/widgets/home_task_card.dart';
import 'package:vamos_app/utils/task_option_pickers.dart';
import 'category_screen.dart';

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  /// Single source of truth for all home tasks (active + completed).
  final List<TaskModel> tasks = [];

  /// AnimatedList source for currently visible active tasks.
  final List<TaskModel> _visibleTasks = [];

  final GlobalKey<SliverAnimatedListState> _activeListKey =
      GlobalKey<SliverAnimatedListState>();

  bool _completedExpanded = false;
  bool _isClearingCompleted = false;

  /// Home list filter: favorites, all, or a specific category.
  bool _showFavoritesOnly = false;
  String? _selectedCategory;

  /// Complete catalog of user-created categories (never filtered).
  final CategoryRepository _categoryRepository = CategoryRepository();

  /// Derives Home bar chips from repository + tasks.
  final HomeCategoryProvider _homeCategoryProvider = const HomeCategoryProvider();

  List<String> get _homeBarCategories =>
      _homeCategoryProvider.categoryNamesWithTasks(
        repository: _categoryRepository,
        tasks: tasks,
      );

  int _selectedNavIndex = 0;
  final Map<String, bool> _calendarTaskCompletion = <String, bool>{};

  List<TaskModel> get activeTasks =>
      tasks.where((TaskModel task) => !task.completed).toList();

  /// Active tasks matching the current Home filter (no copies).
  List<TaskModel> get displayedActiveTasks {
    Iterable<TaskModel> active = activeTasks;
    if (_showFavoritesOnly) {
      active = active.where((TaskModel task) => task.isFavorite);
    } else if (_selectedCategory != null) {
      active = active.where(
        (TaskModel task) => task.category == _selectedCategory,
      );
    }
    return active.toList();
  }

  List<TaskModel> get completedTasks {
    final List<TaskModel> completed =
        tasks.where((TaskModel task) => task.completed).toList();
    completed.sort((TaskModel a, TaskModel b) {
      final DateTime aAt = a.completedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime bAt = b.completedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bAt.compareTo(aAt);
    });
    return completed;
  }

  bool _isVisibleInCurrentFilter(TaskModel task) {
    if (task.completed) {
      return false;
    }
    if (_showFavoritesOnly) {
      return task.isFavorite;
    }
    if (_selectedCategory != null) {
      return task.category == _selectedCategory;
    }
    return true;
  }

  void _selectFavoritesFilter() {
    if (_showFavoritesOnly && _selectedCategory == null) {
      return;
    }
    setState(() {
      _showFavoritesOnly = true;
      _selectedCategory = null;
    });
    _reconcileVisibleTasks(animate: true);
  }

  void _selectAllFilter() {
    if (!_showFavoritesOnly && _selectedCategory == null) {
      return;
    }
    setState(() {
      _showFavoritesOnly = false;
      _selectedCategory = null;
    });
    _reconcileVisibleTasks(animate: true);
  }

  void _selectCategoryFilter(String category) {
    if (!_showFavoritesOnly && _selectedCategory == category) {
      return;
    }
    setState(() {
      _showFavoritesOnly = false;
      _selectedCategory = category;
    });
    _reconcileVisibleTasks(animate: true);
  }

  /// Diffs [_visibleTasks] toward [displayedActiveTasks] with light motion.
  void _reconcileVisibleTasks({required bool animate}) {
    final List<TaskModel> target = displayedActiveTasks;
    final SliverAnimatedListState? listState = _activeListKey.currentState;

    if (listState == null) {
      _visibleTasks
        ..clear()
        ..addAll(target);
      if (mounted) {
        setState(() {});
      }
      return;
    }

    final Duration removeDuration =
        animate ? const Duration(milliseconds: 200) : Duration.zero;
    final Duration insertDuration =
        animate ? const Duration(milliseconds: 220) : Duration.zero;

    for (int i = _visibleTasks.length - 1; i >= 0; i--) {
      final TaskModel task = _visibleTasks[i];
      final bool stillVisible = target.any(
        (TaskModel t) => identical(t.identity, task.identity),
      );
      if (!stillVisible) {
        final TaskModel removed = _visibleTasks.removeAt(i);
        listState.removeItem(
          i,
          (context, animation) => _buildFilterExitTransition(
            animation: animation,
            child: HomeTaskCard(
              key: ObjectKey(removed.identity),
              task: removed,
              onOpen: () {},
            ),
          ),
          duration: removeDuration,
        );
      }
    }

    for (int i = 0; i < target.length; i++) {
      final TaskModel task = target[i];
      if (i >= _visibleTasks.length ||
          !identical(_visibleTasks[i].identity, task.identity)) {
        final int existing = _visibleTasks.indexWhere(
          (TaskModel t) => identical(t.identity, task.identity),
        );
        if (existing >= 0) {
          _visibleTasks.removeAt(existing);
          listState.removeItem(
            existing,
            (context, animation) => const SizedBox.shrink(),
            duration: Duration.zero,
          );
        }
        _visibleTasks.insert(i, task);
        listState.insertItem(i, duration: insertDuration);
      } else {
        // Refresh reference after in-place model updates (favorite, edit).
        _visibleTasks[i] = task;
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _ensureHomeCategory(String? category) {
    final String name = (category ?? '').trim();
    if (name.isEmpty) {
      return;
    }
    _categoryRepository.add(name);
    if (mounted) {
      setState(() {});
    }
  }

  void _pruneCategoryFilterIfNeeded() {
    if (_selectedCategory != null &&
        !_homeBarCategories.contains(_selectedCategory)) {
      _selectedCategory = null;
      _showFavoritesOnly = false;
    }
  }

  Future<void> _addHomeCategory() async {
    final TextEditingController controller = TextEditingController();
    final String? result = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.dialog),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nowa kategoria', style: AppTextStyles.heading),
                const SizedBox(height: AppSpacing.xl),
                TextField(
                  controller: controller,
                  autofocus: true,
                  cursorColor: AppColors.primary,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: 'Nazwa kategorii',
                    hintStyle: AppTextStyles.subtitle,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.lg,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.text,
                          minimumSize: const Size(
                            double.infinity,
                            AppSpacing.actionCardHeight,
                          ),
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                          ),
                        ),
                        child: const Text('Anuluj'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, controller.text);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.card,
                          elevation: 0,
                          minimumSize: const Size(
                            double.infinity,
                            AppSpacing.actionCardHeight,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                          ),
                        ),
                        child: const Text('Dodaj'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    controller.dispose();
    final String name = (result ?? '').trim();
    if (name.isEmpty) {
      return;
    }
    _categoryRepository.add(name);
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _deleteHomeCategory(String category) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Usunąć kategorię?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Text(
            '„$category” zostanie usunięta z paska kategorii.',
            style: GoogleFonts.poppins(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Anuluj',
                style: GoogleFonts.poppins(color: AppColors.subtitle),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Usuń',
                style: GoogleFonts.poppins(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _categoryRepository.delete(category);
      for (int i = 0; i < tasks.length; i++) {
        if (tasks[i].category == category) {
          tasks[i] = tasks[i].copyWith(clearCategory: true);
        }
      }
      if (_selectedCategory == category) {
        _selectedCategory = null;
        _showFavoritesOnly = false;
      }
    });
    _reconcileVisibleTasks(animate: true);
  }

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
                HomeCategoryBar(
                  categories: _homeBarCategories,
                  showFavoritesOnly: _showFavoritesOnly,
                  selectedCategory: _selectedCategory,
                  onSelectFavorites: _selectFavoritesFilter,
                  onSelectAll: _selectAllFilter,
                  onSelectCategory: _selectCategoryFilter,
                  onAddCategory: _addHomeCategory,
                  onDeleteCategory: _deleteHomeCategory,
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
    final List<TaskModel> completed = completedTasks;

    if (activeTasks.isEmpty && completed.isEmpty) {
      _visibleTasks.clear();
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

    // Seed visible list when AnimatedList is about to mount fresh.
    if (_activeListKey.currentState == null && _visibleTasks.isEmpty) {
      _visibleTasks.addAll(displayedActiveTasks);
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          sliver: SliverAnimatedList(
            key: _activeListKey,
            initialItemCount: _visibleTasks.length,
            itemBuilder: (context, index, animation) {
              if (index < 0 || index >= _visibleTasks.length) {
                return const SizedBox.shrink();
              }
              final TaskModel task = _visibleTasks[index];
              return _buildActiveTaskInsertTransition(
                animation: animation,
                child: HomeTaskCard(
                  key: ObjectKey(task.identity),
                  task: task,
                  onOpen: () => _openTask(task),
                  onCompletionVisualDone: () => _markTaskCompleted(task),
                  onFavoriteChanged: (bool isFavorite) {
                    _setTaskFavorite(task, isFavorite);
                  },
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: CompletedTasksSection(
            completedTasks: completed,
            expanded: _completedExpanded,
            onExpandedChanged: (expanded) {
              setState(() {
                _completedExpanded = expanded;
              });
            },
            onOpenTask: _openTask,
            onRestoreTask: _markTaskActive,
            onClearRequested: _clearCompletedTasks,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 88)),
      ],
    );
  }

  Widget _buildActiveTaskInsertTransition({
    required Animation<double> animation,
    required Widget child,
  }) {
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return SizeTransition(
      sizeFactor: curved,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    );
  }

  Widget _buildFilterExitTransition({
    required Animation<double> animation,
    required Widget child,
  }) {
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.1),
          end: Offset.zero,
        ).animate(curved),
        child: SizeTransition(
          sizeFactor: curved,
          child: child,
        ),
      ),
    );
  }

  Future<void> _openTask(TaskModel task) async {
    final int taskIndex = tasks.indexWhere(
      (TaskModel t) => identical(t.identity, task.identity),
    );

    final TaskModel? updated = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(
          task: task,
          categoryRepository: _categoryRepository,
        ),
      ),
    );
    if (updated == null || !mounted || taskIndex < 0) {
      return;
    }

    setState(() {
      // Preserve completion fields from the single source of truth.
      tasks[taskIndex] = updated.copyWith(
        completed: tasks[taskIndex].completed,
        completedAt: tasks[taskIndex].completedAt,
      );
    });

    _ensureHomeCategory(tasks[taskIndex].category);
    _pruneCategoryFilterIfNeeded();
    _reconcileVisibleTasks(animate: true);
  }

  void _setTaskFavorite(TaskModel task, bool isFavorite) {
    final int tasksIndex = tasks.indexWhere(
      (TaskModel t) => identical(t.identity, task.identity),
    );
    if (tasksIndex < 0 || tasks[tasksIndex].isFavorite == isFavorite) {
      return;
    }

    setState(() {
      tasks[tasksIndex] =
          tasks[tasksIndex].copyWith(isFavorite: isFavorite);
    });

    _reconcileVisibleTasks(animate: true);
  }

  void _markTaskCompleted(TaskModel task) {
    final int tasksIndex = tasks.indexWhere(
      (TaskModel t) => identical(t.identity, task.identity),
    );
    if (tasksIndex < 0 || tasks[tasksIndex].completed) {
      return;
    }

    final int visibleIndex = _visibleTasks.indexWhere(
      (TaskModel t) => identical(t.identity, task.identity),
    );

    setState(() {
      tasks[tasksIndex] = tasks[tasksIndex].markCompleted();
    });

    // Keep SliverAnimatedList item count in sync (card already exited).
    if (visibleIndex >= 0) {
      _visibleTasks.removeAt(visibleIndex);
      _activeListKey.currentState?.removeItem(
        visibleIndex,
        (context, animation) => const SizedBox.shrink(),
        duration: Duration.zero,
      );
    }
  }

  void _markTaskActive(TaskModel task) {
    final int tasksIndex = tasks.indexWhere(
      (TaskModel t) => identical(t.identity, task.identity),
    );
    if (tasksIndex < 0 || !tasks[tasksIndex].completed) {
      return;
    }

    setState(() {
      tasks[tasksIndex] = tasks[tasksIndex].markActive();
      if (completedTasks.isEmpty) {
        _completedExpanded = false;
      }
    });

    _reconcileVisibleTasks(animate: true);
  }

  Future<void> _clearCompletedTasks() async {
    if (_isClearingCompleted || completedTasks.isEmpty) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Usunąć wszystkie ukończone zadania?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Text(
            'Tej operacji nie można cofnąć.',
            style: GoogleFonts.poppins(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Anuluj',
                style: GoogleFonts.poppins(color: AppColors.subtitle),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Usuń',
                style: GoogleFonts.poppins(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    _isClearingCompleted = true;
    setState(() {
      _completedExpanded = true;
    });

    while (mounted && tasks.any((TaskModel task) => task.completed)) {
      final int index = tasks.indexWhere((TaskModel task) => task.completed);
      if (index < 0) {
        break;
      }
      setState(() {
        tasks.removeAt(index);
      });
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _completedExpanded = false;
      _isClearingCompleted = false;
      if (_selectedCategory != null &&
          !_homeBarCategories.contains(_selectedCategory)) {
        _selectedCategory = null;
        _showFavoritesOnly = false;
      }
    });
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
                      builder: (context) => TaskDetailScreen(
                        task: task,
                        categoryRepository: _categoryRepository,
                      ),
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

    String selectedCategory = '';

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
                                final String? result =
                                    await Navigator.push<String>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CategoryScreen(
                                      repository: _categoryRepository,
                                      selectedCategory:
                                          selectedCategory.isEmpty
                                              ? null
                                              : selectedCategory,
                                    ),
                                  ),
                                );

                                if (result != null) {
                                  setModalState(() {
                                    selectedCategory = result;
                                  });
                                  if (mounted) {
                                    setState(() {});
                                  }
                                }
                              },
                              child: _addTaskActionCard(
                                icon: Icons.sell_outlined,
                                title: selectedCategory.isEmpty
                                    ? 'Kategoria'
                                    : selectedCategory,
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
                                  category: selectedCategory.trim(),
                                  dueDate: dateTimeSelection?.selectedDay,
                                );

                                final bool animateIntoExistingList =
                                    _activeListKey.currentState != null &&
                                        _isVisibleInCurrentFilter(newTask);

                                setState(() {
                                  tasks.insert(0, newTask);
                                });

                                _ensureHomeCategory(newTask.category);

                                if (animateIntoExistingList) {
                                  final int insertIndex =
                                      displayedActiveTasks.indexWhere(
                                    (TaskModel t) =>
                                        identical(t.identity, newTask.identity),
                                  );
                                  if (insertIndex >= 0) {
                                    _visibleTasks.insert(insertIndex, newTask);
                                    _activeListKey.currentState?.insertItem(
                                      insertIndex,
                                      duration:
                                          const Duration(milliseconds: 850),
                                    );
                                  }
                                } else if (_isVisibleInCurrentFilter(newTask) &&
                                    _activeListKey.currentState == null) {
                                  // Empty → first visible task: seed for mount.
                                  _visibleTasks
                                    ..clear()
                                    ..addAll(displayedActiveTasks);
                                }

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
