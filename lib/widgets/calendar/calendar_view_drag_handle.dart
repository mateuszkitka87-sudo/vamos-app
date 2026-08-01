import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';

class CalendarViewDragHandle extends StatefulWidget {
  final bool isWeekMode;
  final ValueChanged<CalendarFormat> onFormatChanged;

  const CalendarViewDragHandle({
    super.key,
    required this.isWeekMode,
    required this.onFormatChanged,
  });

  @override
  State<CalendarViewDragHandle> createState() => _CalendarViewDragHandleState();
}

class _CalendarViewDragHandleState extends State<CalendarViewDragHandle> {
  double _dragDelta = 0;

  static const double _dragThreshold = 28;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (DragUpdateDetails details) {
        _dragDelta += details.delta.dy;
      },
      onVerticalDragEnd: (_) {
        if (_dragDelta <= -_dragThreshold && !widget.isWeekMode) {
          widget.onFormatChanged(CalendarFormat.week);
        } else if (_dragDelta >= _dragThreshold && widget.isWeekMode) {
          widget.onFormatChanged(CalendarFormat.month);
        }
        _dragDelta = 0;
      },
      onVerticalDragCancel: () {
        _dragDelta = 0;
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.subtitle.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ),
    );
  }
}
