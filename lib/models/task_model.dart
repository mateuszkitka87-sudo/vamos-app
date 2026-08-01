class TaskAttachment {
  final String name;
  final String path;
  final bool isImage;

  const TaskAttachment({
    required this.name,
    required this.path,
    required this.isImage,
  });
}

class TaskModel {
  static const int maxTitleLength = 200;

  /// Stable identity across [copyWith] updates (favorite, complete, etc.).
  final Object identity;

  final String title;
  final bool isFavorite;
  final List<String> subtasks;
  final List<TaskAttachment> attachments;
  final String category;
  final DateTime? dueDate;
  final int completedSubtaskCount;

  /// Single source of truth for completion state.
  final bool completed;

  /// When the task was marked completed. Null while active.
  final DateTime? completedAt;

  TaskModel({
    Object? identity,
    required this.title,
    required this.isFavorite,
    required this.subtasks,
    this.attachments = const [],
    this.category = '',
    this.dueDate,
    this.completedSubtaskCount = 0,
    this.completed = false,
    this.completedAt,
  }) : identity = identity ?? Object();

  int get totalSubtaskCount => subtasks.length;

  bool get hasSubtasks => totalSubtaskCount > 0;

  int get safeCompletedSubtaskCount {
    if (completedSubtaskCount < 0) {
      return 0;
    }
    if (completedSubtaskCount > totalSubtaskCount) {
      return totalSubtaskCount;
    }
    return completedSubtaskCount;
  }

  TaskModel copyWith({
    String? title,
    bool? isFavorite,
    List<String>? subtasks,
    List<TaskAttachment>? attachments,
    String? category,
    bool clearCategory = false,
    DateTime? dueDate,
    bool clearDueDate = false,
    int? completedSubtaskCount,
    bool? completed,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return TaskModel(
      identity: identity,
      title: title ?? this.title,
      isFavorite: isFavorite ?? this.isFavorite,
      subtasks: subtasks ?? this.subtasks,
      attachments: attachments ?? this.attachments,
      category: clearCategory ? '' : (category ?? this.category),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      completedSubtaskCount:
          completedSubtaskCount ?? this.completedSubtaskCount,
      completed: completed ?? this.completed,
      completedAt: clearCompletedAt
          ? null
          : (completedAt ?? this.completedAt),
    );
  }

  /// Marks this task completed, setting [completedAt] to now when not provided.
  TaskModel markCompleted({DateTime? at}) {
    return copyWith(
      completed: true,
      completedAt: at ?? DateTime.now(),
    );
  }

  /// Restores this task to the active list.
  TaskModel markActive() {
    return copyWith(
      completed: false,
      clearCompletedAt: true,
    );
  }
}
