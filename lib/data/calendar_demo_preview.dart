import 'package:vamos_app/models/task_model.dart';

/// Preview-only demo content for evaluating the calendar task list layout.
/// Remove or replace when real per-day task data is wired up.
class CalendarPreviewTaskItem {
  final TaskModel task;
  final bool completed;
  final String time;
  final String category;
  final bool hasReminder;

  const CalendarPreviewTaskItem({
    required this.task,
    required this.completed,
    required this.time,
    required this.category,
    this.hasReminder = false,
  });
}

class CalendarDemoPreview {
  CalendarDemoPreview._();

  static bool isPreviewDay(DateTime day) => day.month == 7 && day.day == 8;

  static final List<CalendarPreviewTaskItem> july8Tasks =
      <CalendarPreviewTaskItem>[
    CalendarPreviewTaskItem(
      task: TaskModel(
        title: 'Kupić mleko',
        isFavorite: false,
        subtasks: const <String>[],
      ),
      completed: true,
      time: '08:30',
      category: 'Zakupy',
    ),
    CalendarPreviewTaskItem(
      task: TaskModel(
        title: 'Spotkanie z klientem',
        isFavorite: false,
        subtasks: const <String>[],
      ),
      completed: false,
      time: '11:00',
      category: 'Praca',
      hasReminder: true,
    ),
    CalendarPreviewTaskItem(
      task: TaskModel(
        title: 'Zapłacić rachunki',
        isFavorite: false,
        subtasks: const <String>[],
      ),
      completed: false,
      time: '14:00',
      category: 'Dom',
      hasReminder: true,
    ),
    CalendarPreviewTaskItem(
      task: TaskModel(
        title: 'Trening 18:00',
        isFavorite: false,
        subtasks: const <String>[],
      ),
      completed: true,
      time: '18:00',
      category: 'Zdrowie',
    ),
    CalendarPreviewTaskItem(
      task: TaskModel(
        title: 'Odebrać paczkę',
        isFavorite: false,
        subtasks: const <String>[],
      ),
      completed: false,
      time: '19:30',
      category: 'Dom',
    ),
  ];

  static List<TaskModel> tasksForDay(DateTime day) {
    if (isPreviewDay(day)) {
      return july8Tasks.map((entry) => entry.task).toList();
    }
    return const <TaskModel>[];
  }

  /// Builds lightweight demo rows when a day has indicator counts but no
  /// dedicated preview list, so the empty state is not shown incorrectly.
  static List<CalendarPreviewTaskItem> syntheticItemsFor(
    DateTime day,
    int overdueCount,
    int plannedCount,
    int completedCount,
  ) {
    final List<CalendarPreviewTaskItem> items = <CalendarPreviewTaskItem>[];
    var index = 0;

    for (int i = 0; i < overdueCount; i++) {
      index++;
      items.add(
        CalendarPreviewTaskItem(
          task: TaskModel(
            title: 'Zadanie przeterminowane $index',
            isFavorite: false,
            subtasks: const <String>[],
          ),
          completed: false,
          time: '09:${(i * 10).toString().padLeft(2, '0')}',
          category: 'Pilne',
        ),
      );
    }
    for (int i = 0; i < plannedCount; i++) {
      index++;
      items.add(
        CalendarPreviewTaskItem(
          task: TaskModel(
            title: 'Zadanie nadchodzące $index',
            isFavorite: false,
            subtasks: const <String>[],
          ),
          completed: false,
          time: '12:${(i * 15).toString().padLeft(2, '0')}',
          category: 'Plan',
        ),
      );
    }
    for (int i = 0; i < completedCount; i++) {
      index++;
      items.add(
        CalendarPreviewTaskItem(
          task: TaskModel(
            title: 'Zadanie ukończone $index',
            isFavorite: false,
            subtasks: const <String>[],
          ),
          completed: true,
          time: '16:${(i * 10).toString().padLeft(2, '0')}',
          category: 'Gotowe',
        ),
      );
    }

    return items;
  }

  static CalendarPreviewTaskItem? itemFor(TaskModel task, DateTime selectedDay) {
    if (isPreviewDay(selectedDay)) {
      for (final CalendarPreviewTaskItem entry in july8Tasks) {
        if (entry.task.title == task.title) {
          return entry;
        }
      }
      return null;
    }

    return null;
  }

  static bool? initialCompletionFor(TaskModel task, DateTime selectedDay) {
    if (isPreviewDay(selectedDay)) {
      return itemFor(task, selectedDay)?.completed;
    }
    // Synthetic demo tasks encode completion in the title prefix.
    if (task.title.startsWith('Zadanie ukończone')) {
      return true;
    }
    if (task.title.startsWith('Zadanie przeterminowane') ||
        task.title.startsWith('Zadanie nadchodzące')) {
      return false;
    }
    return null;
  }

  static ({int tasks, int events, int suggestions}) summaryFor(
    DateTime day, {
    required bool showTasks,
    required bool showNearbyEvents,
    required bool showSuggestions,
  }) {
    if (isPreviewDay(day)) {
      return (
        tasks: showTasks ? july8Tasks.length : 0,
        events: showNearbyEvents ? 1 : 0,
        suggestions: showSuggestions ? 2 : 0,
      );
    }

    return (tasks: 0, events: 0, suggestions: 0);
  }
}
