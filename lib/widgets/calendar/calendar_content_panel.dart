import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vamos_app/data/calendar_demo_preview.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/calendar/calendar_event_card.dart';
import 'package:vamos_app/widgets/calendar/calendar_suggestion_card.dart';

class CalendarContentPanel extends StatelessWidget {
  final DateTime selectedDay;
  final bool showTasks;
  final bool showNearbyEvents;
  final bool showSuggestions;
  final Widget taskList;

  const CalendarContentPanel({
    super.key,
    required this.selectedDay,
    required this.showTasks,
    required this.showNearbyEvents,
    required this.showSuggestions,
    required this.taskList,
  });

  static const Duration _fadeDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final CalendarDayInfo dayInfo = CalendarDemoData.forDay(selectedDay);
    final String weekdayLabel = _formatWeekdayDate(selectedDay);
    final String summaryLabel = _buildSummaryLabel(selectedDay, dayInfo);
    final int eventCount = _eventCount(selectedDay, dayInfo);
    final int suggestionCount = _suggestionCount(selectedDay, dayInfo);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          weekdayLabel,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.cardTitle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (summaryLabel.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            summaryLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.subtitle.copyWith(fontSize: 12),
          ),
        ],
        if (showTasks) ...[
          const SizedBox(height: AppSpacing.lg),
          AnimatedSwitcher(
            duration: _fadeDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: KeyedSubtree(
              key: ValueKey<DateTime>(selectedDay),
              child: taskList,
            ),
          ),
        ],
        if (showNearbyEvents && eventCount > 0) ...[
          const SizedBox(height: AppSpacing.xl),
          _compactSectionHeader('🎉', 'Wydarzenia'),
          const SizedBox(height: AppSpacing.sm),
          AnimatedSwitcher(
            duration: _fadeDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: KeyedSubtree(
              key: ValueKey<String>('events-$selectedDay'),
              child: _buildEventCards(selectedDay, eventCount),
            ),
          ),
        ],
        if (showSuggestions && suggestionCount > 0) ...[
          const SizedBox(height: AppSpacing.xl),
          _compactSectionHeader('💡', 'Sugestie'),
          const SizedBox(height: AppSpacing.sm),
          AnimatedSwitcher(
            duration: _fadeDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: KeyedSubtree(
              key: ValueKey<String>('suggestions-$selectedDay'),
              child: _buildSuggestionCards(selectedDay, suggestionCount),
            ),
          ),
        ],
      ],
    );
  }

  Widget _compactSectionHeader(String emoji, String title, {int? count}) {
    final String label =
        count != null ? '$emoji $title ($count)' : '$emoji $title';

    return Text(
      label,
      style: AppTextStyles.body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
    );
  }

  Widget _buildEventCards(DateTime day, int count) {
    final List<
        ({
          String title,
          String time,
          String location,
        })> items = _eventItems(day, count);

    return Column(
      children: [
        for (final item in items)
          CalendarEventCard(
            title: item.title,
            time: item.time,
            location: item.location,
          ),
      ],
    );
  }

  Widget _buildSuggestionCards(DateTime day, int count) {
    final List<({String title, String description})> items =
        _suggestionItems(day, count);

    return Column(
      children: [
        for (final item in items)
          CalendarSuggestionCard(
            title: item.title,
            description: item.description,
          ),
      ],
    );
  }

  int _eventCount(DateTime day, CalendarDayInfo dayInfo) {
    final ({int tasks, int events, int suggestions}) summary =
        CalendarDemoPreview.summaryFor(
      day,
      showTasks: false,
      showNearbyEvents: true,
      showSuggestions: false,
    );
    return summary.events > 0
        ? summary.events
        : (dayInfo.hasNearbyEvent ? 1 : 0);
  }

  int _suggestionCount(DateTime day, CalendarDayInfo dayInfo) {
    final ({int tasks, int events, int suggestions}) summary =
        CalendarDemoPreview.summaryFor(
      day,
      showTasks: false,
      showNearbyEvents: false,
      showSuggestions: true,
    );
    return summary.suggestions > 0
        ? summary.suggestions
        : (dayInfo.hasSuggestion ? 1 : 0);
  }

  List<({String title, String time, String location})> _eventItems(
    DateTime day,
    int count,
  ) {
    const List<({String title, String time, String location})> templates =
        <({String title, String time, String location})>[
      (
        title: 'Koncert na Rynku',
        time: '19:00',
        location: 'Rynek Główny',
      ),
      (
        title: 'Festiwal food trucków',
        time: '15:30',
        location: 'Park Miejski',
      ),
      (
        title: 'Mecz lokalnej drużyny',
        time: '20:00',
        location: 'Stadion Miejski',
      ),
    ];

    return List<({String title, String time, String location})>.generate(
      count,
      (index) => templates[(day.day + index) % templates.length],
    );
  }

  List<({String title, String description})> _suggestionItems(
    DateTime day,
    int count,
  ) {
    const List<({String title, String description})> templates =
        <({String title, String description})>[
      (
        title: 'Dzień wolny od pracy',
        description: 'Dobry moment na odpoczynek lub spotkania.',
      ),
      (
        title: 'Sezonowe przypomnienie',
        description: 'Warto zaplanować zadania sezonowe na ten dzień.',
      ),
      (
        title: 'Lokalny festiwal',
        description: 'Sprawdź wydarzenia w okolicy tego dnia.',
      ),
    ];

    return List<({String title, String description})>.generate(
      count,
      (index) => templates[(day.day + index) % templates.length],
    );
  }

  String _formatWeekdayDate(DateTime day) {
    final String weekday = DateFormat('EEEE', 'pl_PL').format(day);
    final String date = DateFormat('d MMMM', 'pl_PL').format(day);
    final String capitalizedWeekday = weekday.isEmpty
        ? weekday
        : '${weekday[0].toUpperCase()}${weekday.substring(1)}';
    return '$capitalizedWeekday, $date';
  }

  String _buildSummaryLabel(DateTime day, CalendarDayInfo dayInfo) {
    final ({int tasks, int events, int suggestions}) summary =
        CalendarDemoPreview.summaryFor(
      day,
      showTasks: showTasks,
      showNearbyEvents: showNearbyEvents,
      showSuggestions: showSuggestions,
    );

    final int taskCount = summary.tasks > 0
        ? summary.tasks
        : (showTasks ? dayInfo.totalTaskCount : 0);
    final int eventCount = summary.events > 0
        ? summary.events
        : (showNearbyEvents && dayInfo.hasNearbyEvent ? 1 : 0);
    final int suggestionCount = summary.suggestions > 0
        ? summary.suggestions
        : (showSuggestions && dayInfo.hasSuggestion ? 1 : 0);

    final List<String> parts = <String>[];
    if (showTasks && taskCount > 0) {
      parts.add('$taskCount ${_pluralTasks(taskCount)}');
    }
    if (showNearbyEvents && eventCount > 0) {
      parts.add('$eventCount ${_pluralEvents(eventCount)}');
    }
    if (showSuggestions && suggestionCount > 0) {
      parts.add('$suggestionCount ${_pluralSuggestions(suggestionCount)}');
    }

    return parts.join(' • ');
  }

  String _pluralTasks(int count) => count == 1 ? 'zadanie' : 'zadań';

  String _pluralEvents(int count) => count == 1 ? 'wydarzenie' : 'wydarzenia';

  String _pluralSuggestions(int count) =>
      count == 1 ? 'sugestia' : 'sugestie';
}
