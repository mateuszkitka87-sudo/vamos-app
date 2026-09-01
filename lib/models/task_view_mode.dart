/// How Home task rows are presented.
enum TaskViewMode {
  comfortable,
  compact,
}

extension TaskViewModeX on TaskViewMode {
  String get storageValue => name;

  static TaskViewMode fromStorage(String? value) {
    for (final TaskViewMode mode in TaskViewMode.values) {
      if (mode.name == value) {
        return mode;
      }
    }
    return TaskViewMode.comfortable;
  }
}

/// Spacing / size tokens for a [TaskViewMode]. Shared by normal + support rows.
class TaskViewMetrics {
  final double cardVerticalPadding;
  final double cardHorizontalPadding;
  final double cardBottomSpacing;
  final double rowAfterTitleGap;
  final double dividerTopGap;
  final double supportVerticalPadding;
  final double supportPersonFontSize;
  final double supportTitleFontSize;
  final double supportMetaFontSize;
  final double supportLabelFontSize;
  final double avatarSize;
  final double checkboxHitSize;
  final double checkboxSize;
  final double taskTitleFontSize;

  const TaskViewMetrics({
    required this.cardVerticalPadding,
    required this.cardHorizontalPadding,
    required this.cardBottomSpacing,
    required this.rowAfterTitleGap,
    required this.dividerTopGap,
    required this.supportVerticalPadding,
    required this.supportPersonFontSize,
    required this.supportTitleFontSize,
    required this.supportMetaFontSize,
    required this.supportLabelFontSize,
    required this.avatarSize,
    required this.checkboxHitSize,
    required this.checkboxSize,
    required this.taskTitleFontSize,
  });

  static const TaskViewMetrics comfortable = TaskViewMetrics(
    cardVerticalPadding: 12,
    cardHorizontalPadding: 8,
    cardBottomSpacing: 10,
    rowAfterTitleGap: 6,
    dividerTopGap: 12,
    supportVerticalPadding: 16,
    supportPersonFontSize: 22,
    supportTitleFontSize: 15,
    supportMetaFontSize: 12,
    supportLabelFontSize: 13,
    avatarSize: 42,
    checkboxHitSize: 40,
    checkboxSize: 26,
    taskTitleFontSize: 17,
  );

  static const TaskViewMetrics compact = TaskViewMetrics(
    cardVerticalPadding: 4,
    cardHorizontalPadding: 4,
    cardBottomSpacing: 4,
    rowAfterTitleGap: 3,
    dividerTopGap: 6,
    supportVerticalPadding: 10,
    supportPersonFontSize: 17,
    supportTitleFontSize: 13,
    supportMetaFontSize: 11,
    supportLabelFontSize: 11,
    avatarSize: 32,
    checkboxHitSize: 32,
    checkboxSize: 22,
    taskTitleFontSize: 15,
  );

  static TaskViewMetrics of(TaskViewMode mode) {
    switch (mode) {
      case TaskViewMode.comfortable:
        return comfortable;
      case TaskViewMode.compact:
        return compact;
    }
  }
}
