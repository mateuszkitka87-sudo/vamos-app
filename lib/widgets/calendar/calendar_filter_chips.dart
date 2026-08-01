import 'package:flutter/material.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/calendar/calendar_indicator_colors.dart';

class CalendarFilterChips extends StatelessWidget {
  final bool showTasks;
  final bool showNearbyEvents;
  final bool showSuggestions;
  final ValueChanged<bool> onTasksChanged;
  final ValueChanged<bool> onNearbyEventsChanged;
  final ValueChanged<bool> onSuggestionsChanged;

  const CalendarFilterChips({
    super.key,
    required this.showTasks,
    required this.showNearbyEvents,
    required this.showSuggestions,
    required this.onTasksChanged,
    required this.onNearbyEventsChanged,
    required this.onSuggestionsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          _InlineFilterCheckbox(
            label: 'Zadania',
            value: showTasks,
            color: AppColors.text,
            onChanged: onTasksChanged,
          ),
          const Spacer(),
          _InlineFilterCheckbox(
            label: 'Wydarzenia',
            value: showNearbyEvents,
            color: CalendarIndicatorColors.eventBlue,
            onChanged: onNearbyEventsChanged,
          ),
          const Spacer(),
          _InlineFilterCheckbox(
            label: 'Sugestie',
            value: showSuggestions,
            color: CalendarIndicatorColors.suggestionMagenta,
            onChanged: onSuggestionsChanged,
          ),
        ],
      ),
    );
  }
}

class _InlineFilterCheckbox extends StatelessWidget {
  final String label;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _InlineFilterCheckbox({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            value ? Icons.check_box : Icons.check_box_outline_blank,
            size: 20,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            maxLines: 1,
            style: AppTextStyles.body.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
