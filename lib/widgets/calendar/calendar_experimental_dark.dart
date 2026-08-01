import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/calendar/calendar_experimental_dark_day_tile.dart';

/// Calendar screen calendar — Add Task open style with event/suggestion circles.
///
/// Restore previous design:
/// 1. In [CalendarScreen], replace [CalendarExperimentalDark] with [PremiumCalendar]
/// 2. Or use backup files:
///    - premium_calendar_backup.dart
///    - calendar_day_tile_backup.dart
///    - calendar_screen_backup.dart
class CalendarExperimentalDark extends StatefulWidget {
  final bool showTasks;
  final bool showNearbyEvents;
  final bool showSuggestions;
  final CalendarFormat calendarFormat;
  final ValueChanged<DateTime>? onDaySelected;

  const CalendarExperimentalDark({
    super.key,
    required this.showTasks,
    required this.showNearbyEvents,
    required this.showSuggestions,
    required this.calendarFormat,
    this.onDaySelected,
  });

  @override
  State<CalendarExperimentalDark> createState() =>
      _CalendarExperimentalDarkState();
}

class _CalendarExperimentalDarkState extends State<CalendarExperimentalDark> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  static const double _headerHeight = 52;
  static const double _daysOfWeekHeight = 28;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.hardEdge,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned(
                top: _headerHeight + _daysOfWeekHeight,
                left: 0,
                right: 0,
                bottom: 0,
                child: Row(
                  children: [
                    for (int i = 0; i < 7; i++)
                      Expanded(
                        child: (i == 5 || i == 6)
                            ? Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.02),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              )
                            : const SizedBox.expand(),
                      ),
                  ],
                ),
              ),
              TableCalendar<void>(
                key: ValueKey<CalendarFormat>(widget.calendarFormat),
                locale: 'pl_PL',
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                calendarFormat: widget.calendarFormat,
                startingDayOfWeek: StartingDayOfWeek.monday,
                sixWeekMonthsEnforced: false,
                rowHeight: 62,
                daysOfWeekHeight: _daysOfWeekHeight,
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: false,
                  headerPadding: const EdgeInsets.symmetric(vertical: 8),
                  leftChevronIcon: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.primary,
                  ),
                  rightChevronIcon: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                  ),
                  titleTextStyle: AppTextStyles.heading.copyWith(
                    fontSize: 18,
                    color: AppColors.text,
                  ),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: AppTextStyles.subtitle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.subtitle,
                  ),
                  weekendStyle: AppTextStyles.subtitle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                calendarStyle: const CalendarStyle(
                  outsideDaysVisible: true,
                  cellMargin: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
            ],
          );
        },
      ),
    );
  }

  Widget _buildTile(
    DateTime day,
    DateTime focusedDay, {
    required bool isOutside,
  }) {
    final bool isSelected = isSameDay(_selectedDay, day);
    final bool isToday = isSameDay(DateTime.now(), day);
    final CalendarDayInfo dayInfo = CalendarDemoData.forDay(day);

    return CalendarExperimentalDarkDayTile(
      day: day,
      isSelected: isSelected,
      isToday: isToday,
      isOutside: isOutside,
      dayInfo: dayInfo,
      showTasks: widget.showTasks,
      showNearbyEvents: widget.showNearbyEvents,
      showSuggestions: widget.showSuggestions,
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
