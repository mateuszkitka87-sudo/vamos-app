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

/// Who a personal task is assigned to (Home filters).
enum TaskAssignment {
  none,
  toMe,
  toOthers,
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

  /// Circle support request shown in the Home list (UI only).
  final bool isSupportRequest;

  /// Links a support card to [HelpRequestStore] (UI only).
  final String? supportRequestId;

  /// Stable person id for Dobro / Circle reference (UI only).
  final String? supportPersonId;

  /// Person who needs help, e.g. "Tata".
  final String supportForPerson;

  /// Full person name when known, e.g. "Jan Kowalski".
  final String supportPersonDisplayName;

  /// Animal key: rabbit, fox, owl, bear, cat, turtle.
  final String supportAnimal;

  /// Recipient group label, e.g. "Rodzina".
  final String supportGroupLabel;

  /// True after the user accepts a support offer (becomes a personal task).
  final bool supportAccepted;

  /// Palette index inherited from the Support Request. `-1` means unset.
  final int supportGradientIndex;

  /// Home assignment: to me, to others, or unassigned.
  final TaskAssignment assignment;

  /// When the task was created. Used by Home newest/oldest sort.
  final DateTime createdAt;

  /// Circle preset kind, e.g. `groceries` for shopping-list tasks.
  final String? circlePresetKind;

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
    this.isSupportRequest = false,
    this.supportRequestId,
    this.supportPersonId,
    this.supportForPerson = '',
    this.supportPersonDisplayName = '',
    this.supportAnimal = 'rabbit',
    this.supportGroupLabel = '',
    this.supportAccepted = false,
    this.supportGradientIndex = -1,
    this.assignment = TaskAssignment.none,
    DateTime? createdAt,
    this.circlePresetKind,
  })  : identity = identity ?? Object(),
        createdAt = createdAt ?? DateTime.now();

  /// Offer still waiting in the Pomoc carousel.
  bool get isAvailableSupport => isSupportRequest && !supportAccepted;

  /// Accepted help shown in Moje zadania.
  bool get isAcceptedSupport => isSupportRequest && supportAccepted;

  /// Assigned to the current user by someone else (includes accepted Pomoc).
  bool get isAssignedToMe =>
      assignment == TaskAssignment.toMe || isAcceptedSupport;

  /// Assigned by the current user to someone else.
  bool get isAssignedToOthers => assignment == TaskAssignment.toOthers;

  /// Stable key for remembering manual Home order.
  String get orderKey {
    if (identity is String) {
      return identity as String;
    }
    final String? supportId = supportRequestId;
    if (supportId != null && supportId.isNotEmpty) {
      return 'support_$supportId';
    }
    return 'anon_${identity.hashCode}';
  }

  String get acceptedHelpDisplayTitle {
    final String person = supportForPerson.trim();
    if (person.isEmpty) {
      return title;
    }
    return '$title dla $person';
  }

  int get totalSubtaskCount => subtasks.length;

  bool get hasSubtasks => totalSubtaskCount > 0;

  bool get isGroceriesTask =>
      circlePresetKind == 'groceries' || title.trim() == 'Zakupy spożywcze';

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
    bool? isSupportRequest,
    String? supportRequestId,
    String? supportPersonId,
    String? supportForPerson,
    String? supportPersonDisplayName,
    String? supportAnimal,
    String? supportGroupLabel,
    bool? supportAccepted,
    int? supportGradientIndex,
    TaskAssignment? assignment,
    DateTime? createdAt,
    String? circlePresetKind,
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
      isSupportRequest: isSupportRequest ?? this.isSupportRequest,
      supportRequestId: supportRequestId ?? this.supportRequestId,
      supportPersonId: supportPersonId ?? this.supportPersonId,
      supportForPerson: supportForPerson ?? this.supportForPerson,
      supportPersonDisplayName:
          supportPersonDisplayName ?? this.supportPersonDisplayName,
      supportAnimal: supportAnimal ?? this.supportAnimal,
      supportGroupLabel: supportGroupLabel ?? this.supportGroupLabel,
      supportAccepted: supportAccepted ?? this.supportAccepted,
      supportGradientIndex:
          supportGradientIndex ?? this.supportGradientIndex,
      assignment: assignment ?? this.assignment,
      createdAt: createdAt ?? this.createdAt,
      circlePresetKind: circlePresetKind ?? this.circlePresetKind,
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
