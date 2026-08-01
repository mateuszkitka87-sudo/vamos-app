import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vamos_app/theme/app_colors.dart';

/// Smart due-date label for Home task card metadata.
class TaskDueDateLabel {
  final String text;
  final Color color;
  final bool useCalendarIcon;

  const TaskDueDateLabel({
    required this.text,
    required this.color,
    required this.useCalendarIcon,
  });

  static const Color overdueColor = AppColors.danger;
  static const Color todayColor = Color(0xFFF97316);
  static const Color tomorrowColor = AppColors.success;
  static const Color upcomingColor = Color(0xFF3B82F6);
  static const Color absoluteColor = AppColors.subtitle;

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static TaskDueDateLabel? forDate(
    DateTime? dueDate, {
    DateTime? now,
    bool suppressOverdue = false,
  }) {
    if (dueDate == null) {
      return null;
    }

    final DateTime today = _dateOnly(now ?? DateTime.now());
    final DateTime due = _dateOnly(dueDate);
    final int dayDiff = due.difference(today).inDays;

    // Completed tasks never show overdue urgency.
    if (suppressOverdue && dayDiff < 0) {
      return TaskDueDateLabel(
        text: DateFormat('dd.MM.yyyy').format(due),
        color: absoluteColor,
        useCalendarIcon: true,
      );
    }

    if (dayDiff < 0) {
      if (dayDiff == -1) {
        return const TaskDueDateLabel(
          text: 'Wczoraj',
          color: overdueColor,
          useCalendarIcon: false,
        );
      }
      final int daysOverdue = -dayDiff;
      return TaskDueDateLabel(
        text: '$daysOverdue ${_dayWord(daysOverdue)} po terminie',
        color: overdueColor,
        useCalendarIcon: false,
      );
    }

    if (dayDiff == 0) {
      return const TaskDueDateLabel(
        text: 'Dzisiaj',
        color: todayColor,
        useCalendarIcon: false,
      );
    }

    if (dayDiff == 1) {
      return const TaskDueDateLabel(
        text: 'Jutro',
        color: tomorrowColor,
        useCalendarIcon: false,
      );
    }

    if (dayDiff <= 7) {
      final String weekday = DateFormat.EEEE('pl_PL').format(due);
      final String capitalized =
          '${weekday[0].toUpperCase()}${weekday.substring(1)}';
      return TaskDueDateLabel(
        text: capitalized,
        color: upcomingColor,
        useCalendarIcon: false,
      );
    }

    return TaskDueDateLabel(
      text: DateFormat('dd.MM.yyyy').format(due),
      color: absoluteColor,
      useCalendarIcon: true,
    );
  }

  static String _dayWord(int count) {
    if (count == 1) {
      return 'dzień';
    }
    return 'dni';
  }
}
