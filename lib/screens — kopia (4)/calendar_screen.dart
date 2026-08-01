import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/widgets/calendar/calendar_content_panel.dart';
import 'package:vamos_app/widgets/calendar/calendar_experimental_dark.dart';
import 'package:vamos_app/widgets/calendar/calendar_filter_chips.dart';
import 'package:vamos_app/widgets/calendar/calendar_view_drag_handle.dart';
// Restore previous calendar:
// import 'package:vamos_app/widgets/calendar/premium_calendar.dart';
// and replace CalendarExperimentalDark with PremiumCalendar below.
// Backup copies: premium_calendar_backup.dart, calendar_day_tile_backup.dart,
// calendar_screen_backup.dart

class CalendarScreen extends StatefulWidget {
  final Widget Function(DateTime selectedDay) taskListBuilder;

  const CalendarScreen({
    super.key,
    required this.taskListBuilder,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _showTasks = true;
  bool _showNearbyEvents = true;
  bool _showSuggestions = true;
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  bool get _isWeekMode => _calendarFormat == CalendarFormat.week;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double minPanelHeight = constraints.maxHeight * 0.48;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: CalendarExperimentalDark(
                calendarFormat: _calendarFormat,
                showTasks: _showTasks,
                showNearbyEvents: _showNearbyEvents,
                showSuggestions: _showSuggestions,
                onDaySelected: (day) {
                  setState(() {
                    _selectedDay = day;
                  });
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: CalendarFilterChips(
                  showTasks: _showTasks,
                  showNearbyEvents: _showNearbyEvents,
                  showSuggestions: _showSuggestions,
                  onTasksChanged: (value) => setState(() => _showTasks = value),
                  onNearbyEventsChanged: (value) =>
                      setState(() => _showNearbyEvents = value),
                  onSuggestionsChanged: (value) =>
                      setState(() => _showSuggestions = value),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: CalendarViewDragHandle(
                isWeekMode: _isWeekMode,
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Container(
                  height: 1,
                  color: AppColors.border.withValues(alpha: 0.6),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: ConstrainedBox(
                  key: ValueKey<DateTime>(_selectedDay),
                  constraints: BoxConstraints(minHeight: minPanelHeight),
                  child: CalendarContentPanel(
                    selectedDay: _selectedDay,
                    showTasks: _showTasks,
                    showNearbyEvents: _showNearbyEvents,
                    showSuggestions: _showSuggestions,
                    taskList: widget.taskListBuilder(_selectedDay),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
