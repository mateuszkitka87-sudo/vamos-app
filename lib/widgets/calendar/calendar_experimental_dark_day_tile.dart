import 'package:flutter/material.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/calendar/calendar_indicator_colors.dart';

enum _TaskDotKind { overdue, completed, planned }

enum _DayCircleStyle {
  none,
  selected,
  event,
  suggestion,
  selectedEvent,
  selectedSuggestion,
  eventAndSuggestion,
}

/// Open Add Task–style day cell: circle + task dots as one component.
class CalendarExperimentalDarkDayTile extends StatelessWidget {
  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final CalendarDayInfo? dayInfo;
  final bool showTasks;
  final bool showNearbyEvents;
  final bool showSuggestions;
  final VoidCallback? onTap;

  /// Previous 54 → ~4% smaller.
  static const double _circleSize = 52;
  static const double _taskDotSize = 5.5;
  /// Fraction of each dot that sits inside the circle (~35% + 2px upward).
  static const double _dotInsideFraction = 0.35;
  static const double _dotLift = 2;
  /// ~20% horizontal overlap between adjacent dots.
  static const double _dotOverlap = 0.20;

  static const Color _outsideDayNumber = Color(0xFFB0B0B0);
  static const Duration _selectAnimDuration = Duration(milliseconds: 180);

  const CalendarExperimentalDarkDayTile({
    super.key,
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isOutside,
    this.dayInfo,
    required this.showTasks,
    required this.showNearbyEvents,
    required this.showSuggestions,
    this.onTap,
  });

  bool get _isWeekend =>
      day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;

  bool get _hasVisibleEvent =>
      showNearbyEvents && dayInfo?.hasNearbyEvent == true && !isOutside;

  bool get _hasVisibleSuggestion =>
      showSuggestions && dayInfo?.hasSuggestion == true && !isOutside;

  bool get _hasDots => showTasks && (dayInfo?.hasTaskDots ?? false);

  double get _dotOutside => _taskDotSize * (1 - _dotInsideFraction);

  double get _totalHeight =>
      _circleSize + (_hasDots ? _dotOutside : 0);

  _DayCircleStyle get _circleStyle {
    if (isOutside) {
      return _DayCircleStyle.none;
    }

    final bool event = _hasVisibleEvent;
    final bool suggestion = _hasVisibleSuggestion;

    if (event && suggestion) {
      return _DayCircleStyle.eventAndSuggestion;
    }
    if (isSelected && event) {
      return _DayCircleStyle.selectedEvent;
    }
    if (isSelected && suggestion) {
      return _DayCircleStyle.selectedSuggestion;
    }
    if (isSelected) {
      return _DayCircleStyle.selected;
    }
    if (event) {
      return _DayCircleStyle.event;
    }
    if (suggestion) {
      return _DayCircleStyle.suggestion;
    }
    return _DayCircleStyle.none;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: TweenAnimationBuilder<double>(
          key: ValueKey<String>('${day.toIso8601String()}_$isSelected'),
          tween: Tween<double>(
            begin: isSelected ? 0.92 : 1.0,
            end: 1.0,
          ),
          duration: _selectAnimDuration,
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: SizedBox(
            width: _circleSize,
            height: _totalHeight,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 0,
                  width: _circleSize,
                  height: _circleSize,
                  child: _buildCircleLayer(),
                ),
                Positioned(
                  top: 0,
                  width: _circleSize,
                  height: _circleSize,
                  child: Center(child: _buildDayNumber()),
                ),
                if (_hasDots)
                  Positioned(
                    top: _circleSize -
                        (_taskDotSize * _dotInsideFraction) -
                        _dotLift,
                    width: _circleSize,
                    height: _taskDotSize,
                    child: AnimatedOpacity(
                      duration: _selectAnimDuration,
                      curve: Curves.easeOutCubic,
                      opacity: 1,
                      child: Center(child: _buildTaskDots(dayInfo!)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleLayer() {
    final _DayCircleStyle style = _circleStyle;

    if (style == _DayCircleStyle.none) {
      return const SizedBox.shrink();
    }

    if (style == _DayCircleStyle.eventAndSuggestion) {
      return SizedBox(
        width: _circleSize,
        height: _circleSize,
        child: ClipOval(
          child: Row(
            children: const [
              Expanded(
                child: ColoredBox(color: CalendarIndicatorColors.eventBlue),
              ),
              Expanded(
                child: ColoredBox(
                  color: CalendarIndicatorColors.suggestionMagenta,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: _selectAnimDuration,
      curve: Curves.easeOutCubic,
      width: _circleSize,
      height: _circleSize,
      decoration: _circleDecoration(style),
    );
  }

  Widget _buildDayNumber() {
    final bool hasCircle = _circleStyle != _DayCircleStyle.none;

    return Text(
      '${day.day}',
      textAlign: TextAlign.center,
      style: AppTextStyles.body.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1,
        color: _numberColor(hasCircle: hasCircle),
      ),
    );
  }

  BoxDecoration _circleDecoration(_DayCircleStyle style) {
    switch (style) {
      case _DayCircleStyle.selected:
        return const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        );
      case _DayCircleStyle.event:
        return const BoxDecoration(
          color: CalendarIndicatorColors.eventBlue,
          shape: BoxShape.circle,
        );
      case _DayCircleStyle.suggestion:
        return const BoxDecoration(
          color: CalendarIndicatorColors.suggestionMagenta,
          shape: BoxShape.circle,
        );
      case _DayCircleStyle.selectedEvent:
        return const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.primary,
              CalendarIndicatorColors.eventBlue,
            ],
          ),
        );
      case _DayCircleStyle.selectedSuggestion:
        return const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.primary,
              CalendarIndicatorColors.suggestionMagenta,
            ],
          ),
        );
      case _DayCircleStyle.eventAndSuggestion:
      case _DayCircleStyle.none:
        return const BoxDecoration();
    }
  }

  Color _numberColor({required bool hasCircle}) {
    if (hasCircle) {
      return Colors.white;
    }
    if (isOutside) {
      return _outsideDayNumber;
    }
    if (isToday) {
      return AppColors.primary;
    }
    if (_isWeekend) {
      return AppColors.primary;
    }
    return AppColors.text;
  }

  Widget _buildTaskDots(CalendarDayInfo info) {
    final List<_TaskDotKind> kinds = <_TaskDotKind>[];
    for (int i = 0; i < info.overdueCount; i++) {
      kinds.add(_TaskDotKind.overdue);
    }
    for (int i = 0; i < info.plannedCount; i++) {
      kinds.add(_TaskDotKind.planned);
    }
    for (int i = 0; i < info.completedCount; i++) {
      kinds.add(_TaskDotKind.completed);
    }

    final bool hasOverflow = kinds.length > 3;
    final List<_TaskDotKind> visible = kinds.take(3).toList();
    final double step = _taskDotSize * (1 - _dotOverlap);
    final double groupWidth = visible.isEmpty
        ? 0
        : _taskDotSize +
            (visible.length - 1) * step +
            (hasOverflow ? 8 : 0);

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('dots_${day.toIso8601String()}_$isSelected'),
      tween: Tween<double>(begin: 0, end: 1),
      duration: _selectAnimDuration,
      curve: Curves.easeOutCubic,
      builder: (context, opacity, child) {
        return Opacity(opacity: opacity, child: child);
      },
      child: SizedBox(
        width: groupWidth,
        height: _taskDotSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (int i = 0; i < visible.length; i++)
              Positioned(
                left: i * step,
                top: 0,
                child: _taskDot(visible[i]),
              ),
            if (hasOverflow)
              Positioned(
                left: visible.length * step,
                top: 0,
                bottom: 0,
                child: const Align(
                  alignment: Alignment.center,
                  child: Text(
                    '+',
                    style: TextStyle(
                      fontSize: 7,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: AppColors.subtitle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _taskDot(_TaskDotKind kind) {
    switch (kind) {
      case _TaskDotKind.overdue:
        return _dot(AppColors.danger);
      case _TaskDotKind.completed:
        return _dot(AppColors.success);
      case _TaskDotKind.planned:
        return Container(
          width: _taskDotSize,
          height: _taskDotSize,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black,
              width: 1,
            ),
          ),
        );
    }
  }

  Widget _dot(Color color) {
    return Container(
      width: _taskDotSize,
      height: _taskDotSize,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
