import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/calendar/calendar_day_tile.dart';

class PremiumCalendar extends StatefulWidget {
  final bool showTasks;
  final bool showNearbyEvents;
  final bool showSuggestions;
  final CalendarFormat calendarFormat;
  final ValueChanged<DateTime>? onDaySelected;

  const PremiumCalendar({
    super.key,
    required this.showTasks,
    required this.showNearbyEvents,
    required this.showSuggestions,
    required this.calendarFormat,
    this.onDaySelected,
  });

  @override
  State<PremiumCalendar> createState() => _PremiumCalendarState();
}

class _PremiumCalendarState extends State<PremiumCalendar> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  bool get _isWeekMode => widget.calendarFormat == CalendarFormat.week;

  CalendarDaySelectionStyle get _selectionStyle => _isWeekMode
      ? CalendarDaySelectionStyle.weekLime
      : CalendarDaySelectionStyle.monthGradient;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.hardEdge,
      child: TableCalendar<void>(
        key: ValueKey<CalendarFormat>(widget.calendarFormat),
        locale: 'pl_PL',
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2035, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: widget.calendarFormat,
        startingDayOfWeek: StartingDayOfWeek.monday,
        sixWeekMonthsEnforced: false,
        rowHeight: 58,
        daysOfWeekHeight: 28,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: false,
          leftChevronIcon: const Icon(
            Icons.chevron_left_rounded,
            color: AppColors.primary,
          ),
          rightChevronIcon: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.primary,
          ),
          titleTextStyle: AppTextStyles.heading.copyWith(fontSize: 18),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: AppTextStyles.subtitle.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          weekendStyle: AppTextStyles.subtitle.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        calendarStyle: const CalendarStyle(
          outsideDaysVisible: true,
          cellMargin: EdgeInsets.all(2),
          defaultTextStyle: TextStyle(fontSize: 0),
          weekendTextStyle: TextStyle(fontSize: 0),
          selectedTextStyle: TextStyle(fontSize: 0),
          todayTextStyle: TextStyle(fontSize: 0),
          outsideTextStyle: TextStyle(fontSize: 0),
        ),
        availableGestures: AvailableGestures.horizontalSwipe,
        pageAnimationEnabled: true,
        pageAnimationDuration: const Duration(milliseconds: 280),
        pageAnimationCurve: Curves.easeOutCubic,
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          widget.onDaySelected?.call(selectedDay);
        },
        onPageChanged: (focusedDay) {
          setState(() {
            _focusedDay = focusedDay;
          });
        },
        calendarBuilders: CalendarBuilders<void>(
          defaultBuilder: (context, day, focusedDay) {
            return _buildTile(day, focusedDay, isOutside: false);
          },
          selectedBuilder: (context, day, focusedDay) {
            return _buildTile(day, focusedDay, isOutside: false);
          },
          todayBuilder: (context, day, focusedDay) {
            return _buildTile(day, focusedDay, isOutside: false);
          },
          outsideBuilder: (context, day, focusedDay) {
            return _buildTile(day, focusedDay, isOutside: true);
          },
        ),
      ),
    );
  }

  Widget _buildTile(DateTime day, DateTime focusedDay, {required bool isOutside}) {
    final bool isSelected = isSameDay(_selectedDay, day);
    final bool isToday = isSameDay(DateTime.now(), day);
    final CalendarDayInfo dayInfo = CalendarDemoData.forDay(day);

    return CalendarDayTile(
      day: day,
      isSelected: isSelected,
      isToday: isToday,
      isOutside: isOutside,
      dayInfo: dayInfo,
      showTasks: widget.showTasks,
      showNearbyEvents: widget.showNearbyEvents,
      showSuggestions: widget.showSuggestions,
      selectionStyle: _selectionStyle,
      onTap: () {
        setState(() {
          _selectedDay = day;
          _focusedDay = focusedDay;
        });
        widget.onDaySelected?.call(day);
      },
    );
  }
}

/// Month title helper for external use.
String formatCalendarMonth(DateTime date) {
  return DateFormat('LLLL yyyy', 'pl_PL').format(date);
}
