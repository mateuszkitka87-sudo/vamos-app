import 'package:vamos_app/data/calendar_demo_preview.dart';

class CalendarDayInfo {
  final int overdueCount;
  final int completedCount;
  final int plannedCount;
  final bool hasNearbyEvent;
  final bool hasSuggestion;

  const CalendarDayInfo({
    this.overdueCount = 0,
    this.completedCount = 0,
    this.plannedCount = 0,
    this.hasNearbyEvent = false,
    this.hasSuggestion = false,
  });

  int get totalTaskCount =>
      overdueCount + completedCount + plannedCount;

  bool get hasTaskDots => totalTaskCount > 0;
}

/// Demo calendar data keyed by date. Replace with real task data when available.
class CalendarDemoData {
  /// Prototype: Event-only day — blue border (12 July).
  static bool isEventDemoDay(DateTime day) => day.month == 7 && day.day == 12;

  /// Prototype: Suggestion-only day — magenta border (22 July).
  static bool isSuggestionDemoDay(DateTime day) =>
      day.month == 7 && day.day == 22;

  /// Prototype: Event + Suggestion day — gradient border (15 July).
  static bool isBothDemoDay(DateTime day) => day.month == 7 && day.day == 15;

  static CalendarDayInfo forDay(DateTime day) {
    if (CalendarDemoPreview.isPreviewDay(day)) {
      return const CalendarDayInfo(
        overdueCount: 1,
        completedCount: 2,
        plannedCount: 2,
      );
    }

    if (isBothDemoDay(day)) {
      return const CalendarDayInfo(
        plannedCount: 1,
        hasNearbyEvent: true,
        hasSuggestion: true,
      );
    }

    if (isEventDemoDay(day)) {
      return const CalendarDayInfo(
        plannedCount: 1,
        hasNearbyEvent: true,
      );
    }

    if (isSuggestionDemoDay(day)) {
      return const CalendarDayInfo(
        completedCount: 1,
        hasSuggestion: true,
      );
    }

    final int seed = day.year * 10000 + day.month * 100 + day.day;
    final int mod = seed % 17;

    if (mod == 0) {
      return const CalendarDayInfo(
        overdueCount: 2,
        plannedCount: 1,
      );
    }
    if (mod == 1 || mod == 2) {
      return const CalendarDayInfo(completedCount: 2);
    }
    if (mod == 3) {
      return const CalendarDayInfo(plannedCount: 3);
    }
    if (mod == 4) {
      return const CalendarDayInfo(
        overdueCount: 1,
        completedCount: 1,
        plannedCount: 2,
      );
    }
    if (mod == 5) {
      return const CalendarDayInfo(plannedCount: 1);
    }
    if (mod == 6) {
      return const CalendarDayInfo(completedCount: 1);
    }
    if (mod == 7) {
      return const CalendarDayInfo(plannedCount: 1);
    }
    if (mod == 8) {
      return const CalendarDayInfo(overdueCount: 1);
    }

    return const CalendarDayInfo();
  }
}
