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
import 'package:vamos_app/data/help_request_store.dart';
import 'package:vamos_app/data/app_settings_store.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/widgets/calendar/calendar_empty_state.dart';
import 'package:vamos_app/widgets/calendar/calendar_list_divider.dart';
import 'package:vamos_app/widgets/calendar/calendar_task_row.dart';
import 'package:vamos_app/widgets/circle/circle_module_view.dart';
import 'package:vamos_app/widgets/completed_tasks_section.dart';
import 'package:vamos_app/widgets/home_help_section.dart';
import 'package:vamos_app/widgets/home_task_card.dart';
import 'package:vamos_app/widgets/inline_subtask_list_editor.dart';
import 'package:vamos_app/utils/support_request_actions.dart';
import 'package:vamos_app/utils/task_option_pickers.dart';
import 'category_screen.dart';

enum _HomeAssignmentFilter { off, toMe, toOthers }

enum _HomeSortMode { off, newest, oldest }

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  /// Single source of truth for all home tasks (active + completed).
  final List<TaskModel> tasks = [];

  Key _activeListKey = UniqueKey();

  bool _completedExpanded = false;
  bool _isClearingCompleted = false;

  /// Home list filter: all active tasks or favorites only.
  bool _showFavoritesOnly = false;

  /// Pomoc section visibility toggle (local Home state, default ON).
  bool _helpSectionVisible = true;

  _HomeAssignmentFilter _assignmentFilter = _HomeAssignmentFilter.off;
  _HomeSortMode _sortMode = _HomeSortMode.off;
  bool _isReorderDragging = false;
  final Set<Object> _entranceIdentities = <Object>{};
  final Set<Object> _pomocEntranceIdentities = <Object>{};
  final Map<Object, Duration> _entranceDurations = <Object, Duration>{};
  Object? _acceptHighlightIdentity;
  final GlobalKey _acceptHighlightKey = GlobalKey();

  final HelpRequestStore _helpStore = HelpRequestStore.shared;

  int _selectedNavIndex = 0;
  final Map<String, bool> _calendarTaskCompletion = <String, bool>{};

  List<TaskModel> get activeTasks =>
      tasks.where((TaskModel task) => !task.completed).toList();

  /// Pending support requests for the top Pomoc section only.
  List<TaskModel> get supportRequests => activeTasks
      .where((TaskModel task) => task.isAvailableSupport)
      .toList();

  /// Active personal tasks, including accepted help.
  List<TaskModel> get displayedActiveTasks {
    List<TaskModel> mine = activeTasks
        .where((TaskModel task) => !task.isAvailableSupport)
        .toList();
    if (_showFavoritesOnly) {
      mine = mine.where((TaskModel task) => task.isFavorite).toList();
    }
    switch (_assignmentFilter) {
      case _HomeAssignmentFilter.toMe:
        mine = mine.where((TaskModel task) => task.isAssignedToMe).toList();
      case _HomeAssignmentFilter.toOthers:
        mine =
            mine.where((TaskModel task) => task.isAssignedToOthers).toList();
      case _HomeAssignmentFilter.off:
        break;
    }
    return _sortedDisplayedTasks(mine);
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

  bool get _showHelpSection =>
      _helpSectionVisible && supportRequests.isNotEmpty;

  bool _isVisibleInCurrentFilter(TaskModel task) {
    if (task.completed || task.isAvailableSupport) {
      return false;
    }
    if (_showFavoritesOnly && !task.isFavorite) {
      return false;
    }
    switch (_assignmentFilter) {
      case _HomeAssignmentFilter.toMe:
        return task.isAssignedToMe;
      case _HomeAssignmentFilter.toOthers:
        return task.isAssignedToOthers;
      case _HomeAssignmentFilter.off:
        return true;
    }
  }

  List<TaskModel> _sortedDisplayedTasks(List<TaskModel> input) {
    if (_isReorderDragging ||
        _sortMode == _HomeSortMode.off ||
        input.length < 2) {
      return input;
    }
    final bool newestFirst = _sortMode == _HomeSortMode.newest;
    final List<MapEntry<int, TaskModel>> indexed =
        input.asMap().entries.toList();
    indexed.sort((MapEntry<int, TaskModel> a, MapEntry<int, TaskModel> b) {
      final int byCreated = newestFirst
          ? b.value.createdAt.compareTo(a.value.createdAt)
          : a.value.createdAt.compareTo(b.value.createdAt);
      if (byCreated != 0) {
        return byCreated;
      }
      return a.key.compareTo(b.key);
    });
    return indexed.map((MapEntry<int, TaskModel> e) => e.value).toList();
  }

  void _remountActiveList() {
    _activeListKey = UniqueKey();
  }

  void _playTaskEntrance(
    Object identity, {
    Duration duration = const Duration(milliseconds: 850),
    bool fromPomoc = false,
  }) {
    _entranceIdentities.add(identity);
    _entranceDurations[identity] = duration;
    if (fromPomoc) {
      _pomocEntranceIdentities.add(identity);
    }
    Future<void>.delayed(duration + const Duration(milliseconds: 80), () {
      _entranceIdentities.remove(identity);
      _pomocEntranceIdentities.remove(identity);
      _entranceDurations.remove(identity);
    });
  }

  void _setShowFavoritesOnly(bool favoritesOnly) {
    if (_showFavoritesOnly == favoritesOnly) {
      return;
    }
    setState(() {
      _showFavoritesOnly = favoritesOnly;
      _remountActiveList();
    });
  }

  void _toggleHelpSection() {
    setState(() {
      _helpSectionVisible = !_helpSectionVisible;
    });
  }

  void _toggleAssignedToMeFilter() {
    setState(() {
      _assignmentFilter = _assignmentFilter == _HomeAssignmentFilter.toMe
          ? _HomeAssignmentFilter.off
          : _HomeAssignmentFilter.toMe;
      _remountActiveList();
    });
  }

  void _toggleAssignedToOthersFilter() {
    setState(() {
      _assignmentFilter = _assignmentFilter == _HomeAssignmentFilter.toOthers
          ? _HomeAssignmentFilter.off
          : _HomeAssignmentFilter.toOthers;
      _remountActiveList();
    });
  }

  void _applySavedHomeTaskOrder() {
    final List<String> saved = AppSettingsStore.shared.homeTaskOrder;
    if (saved.isEmpty || tasks.isEmpty) {
      return;
    }
    final Map<String, int> rank = <String, int>{
      for (int i = 0; i < saved.length; i++) saved[i]: i,
    };
    final List<MapEntry<int, TaskModel>> indexed = tasks.asMap().entries.toList();
    indexed.sort((MapEntry<int, TaskModel> a, MapEntry<int, TaskModel> b) {
      final int? aRank = rank[a.value.orderKey];
      final int? bRank = rank[b.value.orderKey];
      if (aRank == null && bRank == null) {
        return a.key.compareTo(b.key);
      }
      if (aRank == null) {
        return 1;
      }
      if (bRank == null) {
        return -1;
      }
      if (aRank != bRank) {
        return aRank.compareTo(bRank);
      }
      return a.key.compareTo(b.key);
    });
    tasks
      ..clear()
      ..addAll(indexed.map((MapEntry<int, TaskModel> e) => e.value));
  }

  void _persistHomeTaskOrder() {
    final List<String> ids = tasks
        .where((TaskModel task) => !task.isAvailableSupport)
        .map((TaskModel task) => task.orderKey)
        .toList();
    AppSettingsStore.shared.setHomeTaskOrder(ids);
  }

  void _applyVisibleOrderToTasks(List<TaskModel> visible) {
    int visibleIndex = 0;
    final List<TaskModel> next = <TaskModel>[];
    for (final TaskModel task in List<TaskModel>.from(tasks)) {
      if (_isVisibleInCurrentFilter(task)) {
        if (visibleIndex < visible.length) {
          next.add(visible[visibleIndex]);
          visibleIndex += 1;
        }
      } else {
        next.add(task);
      }
    }
    tasks
      ..clear()
      ..addAll(next);
  }

  void _onReorderDragStart(int index) {
    final List<TaskModel> visible = List<TaskModel>.from(displayedActiveTasks);
    _isReorderDragging = true;
    if (_sortMode != _HomeSortMode.off) {
      _applyVisibleOrderToTasks(visible);
    }
  }

  void _onReorderDragEnd(int index) {
    _isReorderDragging = false;
  }

  void _onReorderActiveTasks(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final List<TaskModel> visible = List<TaskModel>.from(displayedActiveTasks);
    if (oldIndex < 0 ||
        oldIndex >= visible.length ||
        newIndex < 0 ||
        newIndex > visible.length) {
      _isReorderDragging = false;
      return;
    }
    if (oldIndex == newIndex) {
      _isReorderDragging = false;
      return;
    }
    final TaskModel moved = visible.removeAt(oldIndex);
    visible.insert(newIndex, moved);
    _isReorderDragging = false;
    setState(() {
      _applyVisibleOrderToTasks(visible);
      _sortMode = _HomeSortMode.off;
    });
    _persistHomeTaskOrder();
  }

  Future<void> _openSortSheet() async {
    final _HomeSortMode? selected = await showModalBottomSheet<_HomeSortMode>(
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
              Text(
                'Sortuj zadania',
                style: AppTextStyles.heading,
              ),
              const SizedBox(height: AppSpacing.lg),
              _sortOptionTile(
                sheetContext: sheetContext,
                mode: _HomeSortMode.newest,
                label: 'Od najnowszych',
              ),
              _sortOptionTile(
                sheetContext: sheetContext,
                mode: _HomeSortMode.oldest,
                label: 'Od najstarszych',
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || selected == null) {
      return;
    }
    setState(() {
      _sortMode = selected;
    });
  }

  Widget _sortOptionTile({
    required BuildContext sheetContext,
    required _HomeSortMode mode,
    required String label,
  }) {
    final bool selected = _sortMode == mode;
    return InkWell(
      onTap: () => Navigator.pop(sheetContext, mode),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 22,
              color: selected ? const Color(0xFFB85FE5) : AppColors.subtitle,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _helpStore.addListener(_onHelpStoreChanged);
    _seedDemoHomeList();
    _applySavedHomeTaskOrder();
  }

  @override
  void dispose() {
    _helpStore.removeListener(_onHelpStoreChanged);
    super.dispose();
  }

  void _onHelpStoreChanged() {
    if (!mounted) {
      return;
    }
    _syncSupportTasksFromStore(animateNewMyTasks: true);
  }

  void _seedDemoHomeList() {
    final DateTime now = DateTime.now();
    final List<HelpRequest> pending = _helpStore.pending;
    tasks.addAll(<TaskModel>[
      TaskModel(
        identity: 'home_spotkanie',
        title: 'Spotkanie z klientem',
        isFavorite: false,
        subtasks: const <String>[],
        dueDate: now,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      for (int i = 0; i < pending.length; i++)
        _taskFromHelpRequest(
          pending[i],
          createdAt: now.subtract(Duration(hours: 6 + i)),
        ),
      TaskModel(
        identity: 'home_pranie',
        title: 'Pranie',
        isFavorite: false,
        subtasks: const <String>[],
        assignment: TaskAssignment.toOthers,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      TaskModel(
        identity: 'home_silownia',
        title: 'Siłownia',
        isFavorite: true,
        subtasks: const <String>[],
        dueDate: now.add(const Duration(hours: 3)),
        assignment: TaskAssignment.toMe,
        createdAt: now,
      ),
    ]);
  }

  TaskModel _taskFromHelpRequest(HelpRequest request, {DateTime? createdAt}) {
    return TaskModel(
      identity: 'support_${request.id}',
      title: request.title,
      isFavorite: false,
      subtasks: List<String>.from(request.subtasks),
      dueDate: request.dueDate,
      isSupportRequest: true,
      supportRequestId: request.id,
      supportPersonId: request.personId,
      supportForPerson: request.forPerson,
      supportPersonDisplayName: request.displayName,
      supportAnimal: request.animal,
      supportGroupLabel: request.groupLabel,
      supportGradientIndex: request.gradientIndex,
      circlePresetKind: request.circlePresetKind,
      createdAt: createdAt,
    );
  }

  void _syncSupportTasksFromStore({bool animateNewMyTasks = false}) {
    final Set<String> pendingIds = _helpStore.pending
        .map((HelpRequest request) => request.id)
        .toSet();
    final Set<String> helpingIds = _helpStore.helping
        .map((HelpRequest request) => request.id)
        .toSet();

    final Set<Object> previouslyVisible = displayedActiveTasks
        .map((TaskModel task) => task.identity)
        .toSet();

    for (int i = 0; i < tasks.length; i++) {
      final TaskModel task = tasks[i];
      final String? id = task.supportRequestId;
      if (task.isAvailableSupport &&
          id != null &&
          helpingIds.contains(id)) {
        tasks[i] = task.copyWith(supportAccepted: true);
      }
    }

    tasks.removeWhere(
      (TaskModel task) =>
          task.isAvailableSupport &&
          (task.supportRequestId == null ||
              !pendingIds.contains(task.supportRequestId)),
    );

    for (final HelpRequest request in _helpStore.pending) {
      final bool exists = tasks.any(
        (TaskModel task) => task.supportRequestId == request.id,
      );
      if (exists) {
        continue;
      }
      final int pranieIndex = tasks.indexWhere(
        (TaskModel task) => !task.isSupportRequest && task.title == 'Pranie',
      );
      final TaskModel supportTask = _taskFromHelpRequest(request);
      if (pranieIndex >= 0) {
        tasks.insert(pranieIndex, supportTask);
      } else {
        tasks.add(supportTask);
      }
    }

    _persistHomeTaskOrder();

    if (animateNewMyTasks && !_isReorderDragging) {
      for (final TaskModel task in displayedActiveTasks) {
        if (previouslyVisible.contains(task.identity)) {
          continue;
        }
        _playTaskEntrance(
          task.identity,
          duration: const Duration(milliseconds: 480),
          fromPomoc: true,
        );
      }
    }

    setState(() {});

    if (_acceptHighlightIdentity != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToAcceptedTaskIfNeeded();
      });
    }
  }

  /// Matches Home body horizontal inset; applied to normal tasks so support
  /// requests can be full-bleed without changing their visual padding.
  static const double _homeHorizontalInset = 24;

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
              label: 'Dobro',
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _homeHorizontalInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                        GestureDetector(
                          onTap: () => _setShowFavoritesOnly(true),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _showFavoritesOnly
                                    ? const Color(0xFFB85FE5)
                                    : Colors.black,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _showFavoritesOnly
                                  ? Icons.star
                                  : Icons.star_border,
                              size: 22,
                              color: _showFavoritesOnly
                                  ? const Color(0xFFB85FE5)
                                  : Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => _setShowFavoritesOnly(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: !_showFavoritesOnly
                                    ? const Color(0xFFB85FE5)
                                    : const Color(0xFFEAEAEA),
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Wszystkie',
                              style: GoogleFonts.poppins(
                                color: !_showFavoritesOnly
                                    ? const Color(0xFFB85FE5)
                                    : const Color(0xFF8A8A8A),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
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
                        _buildPomocFilterButton(),
                        Row(
                          children: [
                            _topActionIcon(
                              Icons.group_add_outlined,
                              isActive: _assignmentFilter ==
                                  _HomeAssignmentFilter.toMe,
                              onTap: _toggleAssignedToMeFilter,
                            ),
                            const SizedBox(width: 8),
                            _topActionIcon(
                              Icons.groups_2_outlined,
                              isActive: _assignmentFilter ==
                                  _HomeAssignmentFilter.toOthers,
                              onTap: _toggleAssignedToOthersFilter,
                            ),
                            const SizedBox(width: 8),
                            _topActionIcon(
                              Icons.sort,
                              isActive: _sortMode != _HomeSortMode.off,
                              onTap: _openSortSheet,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),
                  ],
                ],
              ),
            ),

            if (_selectedNavIndex == 0)
              Expanded(child: _buildTaskList())
            else if (_selectedNavIndex == 1)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _homeHorizontalInset,
                  ),
                  child: CalendarScreen(
                    taskListBuilder: _buildTaskListForCalendar,
                  ),
                ),
              )
            else if (_selectedNavIndex == 2)
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: _homeHorizontalInset,
                  ),
                  child: CircleModuleView(),
                ),
              )
            else
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _homeHorizontalInset,
                  ),
                  child: Center(
                    child: Text(
                      'Wkrótce',
                      style: AppTextStyles.subtitle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    final List<TaskModel> active = displayedActiveTasks;
    final List<TaskModel> completed = completedTasks;

    if (activeTasks.isEmpty && completedTasks.isEmpty) {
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

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      child: CustomScrollView(
        key: ValueKey<String>(
          '${_assignmentFilter.index}_${_sortMode.index}',
        ),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SizeTransition(
                    sizeFactor: animation,
                    axisAlignment: -1,
                    child: child,
                  ),
                );
              },
              child: _showHelpSection
                  ? HomeHelpSection(
                      key: const ValueKey<String>('help-section-on'),
                      requests: supportRequests,
                      onOpen: _openTask,
                      onAccept: _acceptSupportFromHome,
                      horizontalInset: _homeHorizontalInset,
                    )
                  : const SizedBox(
                      key: ValueKey<String>('help-section-off'),
                      width: double.infinity,
                    ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            sliver: SliverReorderableList(
              key: _activeListKey,
              itemCount: active.length,
              onReorder: _onReorderActiveTasks,
              onReorderStart: _onReorderDragStart,
              onReorderEnd: _onReorderDragEnd,
              proxyDecorator: _reorderProxyDecorator,
              itemBuilder: (BuildContext context, int index) {
                if (index < 0 || index >= active.length) {
                  return const SizedBox.shrink();
                }
                final TaskModel task = active[index];
                final bool playHighlight = identical(
                  task.identity,
                  _acceptHighlightIdentity,
                );
                final bool playEntrance =
                    _entranceIdentities.contains(task.identity);
                final bool fromPomoc =
                    _pomocEntranceIdentities.contains(task.identity);
                return ReorderableDelayedDragStartListener(
                  key: ValueKey<String>(task.orderKey),
                  index: index,
                  child: KeyedSubtree(
                    key: playHighlight
                        ? _acceptHighlightKey
                        : ValueKey<String>('card-${task.orderKey}'),
                    child: _HomeTaskEntrance(
                      play: playEntrance,
                      fromPomoc: fromPomoc,
                      duration: _entranceDurations[task.identity] ??
                          const Duration(milliseconds: 850),
                      child: HomeTaskCard(
                        task: task,
                        playAcceptHighlight: playHighlight,
                        onOpen: () => _openTask(task),
                        supportContentInset: _homeHorizontalInset,
                        onCompletionVisualDone: () =>
                            _markTaskCompleted(task),
                        onFavoriteChanged: (bool isFavorite) {
                          _setTaskFavorite(task, isFavorite);
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: CompletedTasksSection(
              completedTasks: completed,
              expanded: _completedExpanded,
              contentHorizontalInset: _homeHorizontalInset,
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
      ),
    );
  }

  Widget _reorderProxyDecorator(
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? _) {
        final double t = Curves.easeOut.transform(animation.value);
        return Transform.scale(
          scale: 1.0 + (0.01 * t),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14 * t),
                  blurRadius: 10 * t,
                  offset: Offset(0, 3 * t),
                ),
              ],
            ),
            child: child,
          ),
        );
      },
    );
  }

  void _acceptSupportFromHome(TaskModel task) {
    _acceptHighlightIdentity = task.identity;
    _showAddedToMyTasksFeedback();
    acceptSupportRequest(task.supportRequestId);
    Future<void>.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) {
        return;
      }
      if (identical(_acceptHighlightIdentity, task.identity)) {
        setState(() {
          _acceptHighlightIdentity = null;
        });
      }
    });
  }

  void _showAddedToMyTasksFeedback() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1600),
        backgroundColor: Colors.white,
        elevation: 3,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE9DFFF)),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: Color(0xFFB85FE5),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Dodano do Twoich zadań',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _scrollToAcceptedTaskIfNeeded() {
    if (!mounted || _isReorderDragging) {
      return;
    }
    final BuildContext? target = _acceptHighlightKey.currentContext;
    if (target == null || !target.mounted) {
      return;
    }
    if (_isContextVisibleOnHome(target)) {
      return;
    }
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      alignment: 0.18,
    );
  }

  bool _isContextVisibleOnHome(BuildContext context) {
    final RenderObject? object = context.findRenderObject();
    if (object is! RenderBox || !object.hasSize) {
      return true;
    }
    final Offset topLeft = object.localToGlobal(Offset.zero);
    final Offset bottomRight = object.localToGlobal(
      Offset(object.size.width, object.size.height),
    );
    final Size screen = MediaQuery.sizeOf(this.context);
    const double topSafe = 72;
    const double bottomSafe = 120;
    return topLeft.dy >= topSafe && bottomRight.dy <= screen.height - bottomSafe;
  }

  Future<void> _openTask(TaskModel task) async {
    final int taskIndex = tasks.indexOf(task);

    final TaskModel? updated = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    );
    if (!mounted) {
      return;
    }

    if (updated == null || taskIndex < 0) {
      return;
    }

    final TaskModel current = tasks[taskIndex];
    final bool alreadyVisibleNow = _isVisibleInCurrentFilter(current);
    final TaskModel saved = updated.copyWith(
      completed: current.completed,
      completedAt: current.completedAt,
      supportAccepted: current.supportAccepted || updated.supportAccepted,
      isSupportRequest: current.isSupportRequest || updated.isSupportRequest,
    );
    final bool isVisible = _isVisibleInCurrentFilter(saved);
    if (!alreadyVisibleNow && isVisible) {
      _playTaskEntrance(
        saved.identity,
        duration: const Duration(milliseconds: 320),
      );
    }

    setState(() {
      tasks[taskIndex] = saved;
    });
  }

  void _setTaskFavorite(TaskModel task, bool isFavorite) {
    final int tasksIndex = tasks.indexWhere(
      (TaskModel t) => identical(t.identity, task.identity),
    );
    if (tasksIndex < 0 || tasks[tasksIndex].isFavorite == isFavorite) {
      return;
    }

    final TaskModel current = tasks[tasksIndex];
    final bool wasVisible = _isVisibleInCurrentFilter(current);
    final TaskModel saved = current.copyWith(isFavorite: isFavorite);
    final bool isVisible = _isVisibleInCurrentFilter(saved);
    if (!wasVisible && isVisible) {
      _playTaskEntrance(saved.identity);
    }

    setState(() {
      tasks[tasksIndex] = saved;
    });
  }

  void _markTaskCompleted(TaskModel task) {
    final int tasksIndex = tasks.indexOf(task);
    if (tasksIndex < 0 || tasks[tasksIndex].completed) {
      return;
    }

    setState(() {
      tasks[tasksIndex] = tasks[tasksIndex].markCompleted();
    });
  }

  void _markTaskActive(TaskModel task) {
    final int tasksIndex = tasks.indexOf(task);
    if (tasksIndex < 0 || !tasks[tasksIndex].completed) {
      return;
    }

    final TaskModel restored = tasks[tasksIndex].markActive();
    if (_isVisibleInCurrentFilter(restored)) {
      _playTaskEntrance(restored.identity);
    }

    setState(() {
      tasks[tasksIndex] = restored;
      if (completedTasks.isEmpty) {
        _completedExpanded = false;
      }
    });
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

  Widget _buildPomocFilterButton() {
    final bool isOn = _helpSectionVisible;
    const Color activeFill = Color(0xFFB85FE5);
    final Color idleAccent = const Color(0xFF8A8A8A);

    return GestureDetector(
      onTap: _toggleHelpSection,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isOn ? activeFill : Colors.white,
          border: Border.all(
            color: isOn ? activeFill : const Color(0xFFEAEAEA),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.volunteer_activism_rounded,
              size: 20,
              color: isOn ? Colors.white : idleAccent,
            ),
            if (_helpStore.activeRequestCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isOn ? Colors.white : idleAccent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_helpStore.activeRequestCount}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: isOn ? activeFill : Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _topActionIcon(
    IconData icon, {
    required bool isActive,
    required VoidCallback onTap,
  }) {
    const Color activeAccent = Color(0xFFB85FE5);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: isActive ? activeAccent : Colors.black,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 17,
        ),
      ),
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

    final GlobalKey<InlineSubtaskListEditorState> subtaskListKey =
        GlobalKey<InlineSubtaskListEditorState>();

    bool isFavorite = false;

    bool favoriteAnimation = false;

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

                      InlineSubtaskListEditor(
                        key: subtaskListKey,
                        scrollController: scrollController,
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
                                      selectedCategory:
                                          selectedCategory.isEmpty
                                              ? null
                                              : selectedCategory,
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
                                final subtasks =
                                    subtaskListKey.currentState?.collectItems() ??
                                        <String>[];

                                if (titleController.text.trim().isEmpty) {
                                  return;
                                }

                                final newTask = TaskModel(
                                  identity:
                                      'task_${DateTime.now().microsecondsSinceEpoch}',
                                  title: titleController.text.trim(),
                                  isFavorite: isFavorite,
                                  subtasks: subtasks,
                                  attachments:
                                      List<TaskAttachment>.from(
                                    selectedAttachments,
                                  ),
                                  category: selectedCategory.trim(),
                                  dueDate: dateTimeSelection?.selectedDay,
                                  assignment: selectedPerson != null &&
                                          selectedPerson!.trim().isNotEmpty
                                      ? TaskAssignment.toOthers
                                      : TaskAssignment.none,
                                );

                                final bool animateIntoExistingList =
                                    !_isReorderDragging &&
                                        _isVisibleInCurrentFilter(newTask) &&
                                        (activeTasks.isNotEmpty ||
                                            completedTasks.isNotEmpty);

                                if (animateIntoExistingList) {
                                  _playTaskEntrance(newTask.identity);
                                }

                                setState(() {
                                  tasks.insert(0, newTask);
                                });
                                _persistHomeTaskOrder();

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

class _HomeTaskEntrance extends StatefulWidget {
  const _HomeTaskEntrance({
    required this.child,
    required this.play,
    required this.fromPomoc,
    required this.duration,
  });

  final Widget child;
  final bool play;
  final bool fromPomoc;
  final Duration duration;

  @override
  State<_HomeTaskEntrance> createState() => _HomeTaskEntranceState();
}

class _HomeTaskEntranceState extends State<_HomeTaskEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: widget.play ? 0 : 1,
    );
    if (widget.play) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _HomeTaskEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }
    if (widget.play && !oldWidget.play) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
      child: FadeTransition(
        opacity: _controller,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(0, widget.fromPomoc ? -0.08 : -0.04),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Curves.easeOutQuart,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
