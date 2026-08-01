import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/widgets/calendar/vamos_calendar_day_tile.dart';
import 'package:vamos_app/widgets/calendar/vamos_calendar_theme.dart';

/// Reusable Vamos calendar — single source of truth for all calendar visuals.
class VamosCalendar extends StatefulWidget {
  final bool showTaskIndicators;
  final bool showEventIcons;
  final bool showSuggestionIcons;
  final bool showWeekendHighlight;
  final bool enableSelectionAnimation;
  final CalendarFormat calendarFormat;
  final DateTime? selectedDate;
  final DateTime? focusedDay;
  final CalendarDayInfo Function(DateTime day)? dayInfoProvider;
  final void Function(DateTime selectedDay, DateTime focusedDay)? onDaySelected;
  final ValueChanged<DateTime>? onPageChanged;

  const VamosCalendar({
    super.key,
    this.showTaskIndicators = true,
    this.showEventIcons = true,
    this.showSuggestionIcons = true,
    this.showWeekendHighlight = true,
    this.enableSelectionAnimation = true,
    required this.calendarFormat,
    this.selectedDate,
    this.focusedDay,
    this.dayInfoProvider,
    this.onDaySelected,
    this.onPageChanged,
  });

  /// Home calendar — full indicators, filters, and weekend highlight.
  const VamosCalendar.home({
    super.key,
    required this.calendarFormat,
    required this.showTaskIndicators,
    required this.showEventIcons,
    required this.showSuggestionIcons,
    this.onDaySelected,
  })  : showWeekendHighlight = true,
        enableSelectionAnimation = true,
        selectedDate = null,
        focusedDay = null,
        dayInfoProvider = null,
        onPageChanged = null;

  /// Add Task calendar — clean date picker without indicators.
  const VamosCalendar.picker({
    super.key,
    required this.calendarFormat,
    required this.selectedDate,
    required this.focusedDay,
    this.onDaySelected,
    this.onPageChanged,
  })  : showTaskIndicators = false,
        showEventIcons = false,
        showSuggestionIcons = false,
        showWeekendHighlight = true,
        enableSelectionAnimation = true,
        dayInfoProvider = _emptyDayInfo;

  static CalendarDayInfo _emptyDayInfo(DateTime _) => const CalendarDayInfo();

  @override
  State<VamosCalendar> createState() => _VamosCalendarState();
}

class _VamosCalendarState extends State<VamosCalendar> {
  late DateTime _internalFocusedDay;
  late DateTime _internalSelectedDay;
  bool _wasShowingEvents = false;
  bool _wasShowingSuggestions = false;

  bool get _isControlled =>
      widget.selectedDate != null && widget.focusedDay != null;

  DateTime get _effectiveSelectedDay =>
      widget.selectedDate ?? _internalSelectedDay;

  DateTime get _effectiveFocusedDay =>
      widget.focusedDay ?? _internalFocusedDay;

  CalendarDayInfo Function(DateTime day) get _dayInfo =>
      widget.dayInfoProvider ?? CalendarDemoData.forDay;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _internalFocusedDay = widget.focusedDay ?? now;
    _internalSelectedDay = widget.selectedDate ?? now;
    _wasShowingEvents = widget.showEventIcons;
    _wasShowingSuggestions = widget.showSuggestionIcons;
  }

  @override
  void didUpdateWidget(VamosCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _wasShowingEvents = oldWidget.showEventIcons;
    _wasShowingSuggestions = oldWidget.showSuggestionIcons;
  }

  bool get _animateEventReveal =>
      widget.showEventIcons && !_wasShowingEvents;

  bool get _animateSuggestionReveal =>
      widget.showSuggestionIcons && !_wasShowingSuggestions;

  void _handleDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!_isControlled) {
      setState(() {
        _internalSelectedDay = selectedDay;
        _internalFocusedDay = focusedDay;
      });
    }
    widget.onDaySelected?.call(selectedDay, focusedDay);
  }

  void _handlePageChanged(DateTime focusedDay) {
    if (!_isControlled) {
      setState(() {
        _internalFocusedDay = focusedDay;
      });
    }
    widget.onPageChanged?.call(focusedDay);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: VamosCalendarTheme.sizeAnimationDuration,
      curve: VamosCalendarTheme.sizeAnimationCurve,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.hardEdge,
      child: TableCalendar<void>(
        key: ValueKey<CalendarFormat>(widget.calendarFormat),
        locale: 'pl_PL',
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2035, 12, 31),
        focusedDay: _effectiveFocusedDay,
        selectedDayPredicate: (day) =>
            isSameDay(_effectiveSelectedDay, day),
        calendarFormat: widget.calendarFormat,
        startingDayOfWeek: StartingDayOfWeek.monday,
        sixWeekMonthsEnforced: false,
        rowHeight: VamosCalendarTheme.rowHeight,
        daysOfWeekHeight: VamosCalendarTheme.daysOfWeekHeight,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: false,
          headerPadding: VamosCalendarTheme.headerPadding,
          leftChevronIcon: const Icon(
            Icons.chevron_left_rounded,
            color: AppColors.primary,
          ),
          rightChevronIcon: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.primary,
          ),
          titleTextStyle: VamosCalendarTheme.headerTitleStyle,
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: VamosCalendarTheme.weekdayLabelStyle,
          weekendStyle: VamosCalendarTheme.weekendLabelStyle,
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: true,
          tablePadding: VamosCalendarTheme.tablePadding,
          cellMargin: VamosCalendarTheme.cellMarginInsets,
          defaultTextStyle: const TextStyle(fontSize: 0),
          weekendTextStyle: const TextStyle(fontSize: 0),
          selectedTextStyle: const TextStyle(fontSize: 0),
          todayTextStyle: const TextStyle(fontSize: 0),
          outsideTextStyle: const TextStyle(fontSize: 0),
        ),
        availableGestures: AvailableGestures.horizontalSwipe,
        pageAnimationEnabled: true,
        pageAnimationDuration: VamosCalendarTheme.pageAnimationDuration,
        pageAnimationCurve: VamosCalendarTheme.pageAnimationCurve,
        onDaySelected: _handleDaySelected,
        onPageChanged: _handlePageChanged,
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

  Widget _buildTile(
    DateTime day,
    DateTime focusedDay, {
    required bool isOutside,
  }) {
    final bool isSelected = isSameDay(_effectiveSelectedDay, day);
    final bool isToday = isSameDay(DateTime.now(), day);
    final bool isWeekend =
        day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;

    return VamosCalendarDayTile(
      key: ValueKey<DateTime>(DateTime(day.year, day.month, day.day)),
      day: day,
      isSelected: isSelected,
      isToday: isToday,
      isOutside: isOutside,
      isWeekend: isWeekend,
      dayInfo: _dayInfo(day),
      showTaskIndicators: widget.showTaskIndicators,
      showEventIcons: widget.showEventIcons,
      showSuggestionIcons: widget.showSuggestionIcons,
      showWeekendHighlight: widget.showWeekendHighlight,
      enableSelectionAnimation: widget.enableSelectionAnimation,
      animateEventReveal: _animateEventReveal,
      animateSuggestionReveal: _animateSuggestionReveal,
      onTap: () => _handleDaySelected(day, focusedDay),
    );
  }
}
