import 'package:flutter/material.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/widgets/calendar/calendar_indicator_colors.dart';
import 'package:vamos_app/widgets/calendar/spark_trail_icon.dart';
import 'package:vamos_app/widgets/calendar/vamos_calendar_theme.dart';

enum _TaskDotKind { overdue, completed, planned }

/// Signature Vamos day cell — rounded square tile with corner icons.
class VamosCalendarDayTile extends StatefulWidget {
  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final bool isWeekend;
  final CalendarDayInfo? dayInfo;
  final bool showTaskIndicators;
  final bool showEventIcons;
  final bool showSuggestionIcons;
  final bool showWeekendHighlight;
  final bool enableSelectionAnimation;
  final bool animateEventReveal;
  final bool animateSuggestionReveal;
  final VoidCallback? onTap;

  const VamosCalendarDayTile({
    super.key,
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isOutside,
    required this.isWeekend,
    this.dayInfo,
    required this.showTaskIndicators,
    required this.showEventIcons,
    required this.showSuggestionIcons,
    required this.showWeekendHighlight,
    required this.enableSelectionAnimation,
    this.animateEventReveal = false,
    this.animateSuggestionReveal = false,
    this.onTap,
  });

  @override
  State<VamosCalendarDayTile> createState() => _VamosCalendarDayTileState();
}

class _VamosCalendarDayTileState extends State<VamosCalendarDayTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _selectController;
  late Animation<double> _selectScale;

  @override
  void initState() {
    super.initState();
    _selectController = AnimationController(
      vsync: this,
      duration: VamosCalendarTheme.selectDuration,
    );
    _selectScale = Tween<double>(
      begin: VamosCalendarTheme.selectScaleBegin,
      end: VamosCalendarTheme.selectScaleEnd,
    ).animate(
      CurvedAnimation(
        parent: _selectController,
        curve: VamosCalendarTheme.selectCurve,
      ),
    );
    if (widget.isSelected) {
      _selectController.value = 1;
    }
  }

  @override
  void didUpdateWidget(VamosCalendarDayTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enableSelectionAnimation) {
      _selectController.value = widget.isSelected ? 1 : 0;
      return;
    }
    if (!oldWidget.isSelected && widget.isSelected) {
      _selectController.forward(from: 0);
    } else if (oldWidget.isSelected && !widget.isSelected) {
      _selectController.reverse(from: 1);
    }
  }

  @override
  void dispose() {
    _selectController.dispose();
    super.dispose();
  }

  bool get _hasVisibleEvent =>
      widget.showEventIcons &&
      widget.dayInfo?.hasNearbyEvent == true &&
      !widget.isOutside;

  bool get _hasVisibleSuggestion =>
      widget.showSuggestionIcons &&
      widget.dayInfo?.hasSuggestion == true &&
      !widget.isOutside;

  bool get _hasDots =>
      widget.showTaskIndicators && (widget.dayInfo?.hasTaskDots ?? false);

  bool get _showWeekendFill =>
      widget.showWeekendHighlight && widget.isWeekend && !widget.isOutside;

  bool get _isTodayOutline =>
      widget.isToday &&
      !widget.isSelected &&
      !widget.isOutside &&
      !_showWeekendFill;

  double get _selectionBlend => _selectController.value;

  double get _iconOpacity =>
      VamosCalendarTheme.inactiveIconOpacity +
      (1 - VamosCalendarTheme.inactiveIconOpacity) * _selectionBlend;

  Color _iconColor(Color baseColor) {
    return Color.lerp(baseColor, Colors.white, _selectionBlend) ?? baseColor;
  }

  Color get _tileBackground {
    if (widget.isSelected) {
      return VamosCalendarTheme.selectedColor;
    }
    if (_showWeekendFill) {
      return VamosCalendarTheme.weekendBackground;
    }
    return VamosCalendarTheme.tileBackground;
  }

  double get _selectScaleValue {
    if (!widget.enableSelectionAnimation || !widget.isSelected) {
      return 1.0;
    }
    return _selectScale.value;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(VamosCalendarTheme.tilePadding),
        child: AnimatedBuilder(
          animation: _selectController,
          builder: (context, child) {
            return Transform.scale(
              scale: _selectScaleValue,
              child: Container(
                decoration: BoxDecoration(
                  color: _tileBackground,
                  borderRadius:
                      BorderRadius.circular(VamosCalendarTheme.tileRadius),
                  border: _buildBorder(),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned.fill(
                      child: Center(
                        child: Text(
                          '${widget.day.day}',
                          style: VamosCalendarTheme.dayNumberStyle.copyWith(
                            color: widget.isSelected
                                ? Colors.white
                                : widget.isOutside
                                    ? AppColors.subtitle
                                        .withValues(alpha: 0.45)
                                    : AppColors.text,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: VamosCalendarTheme.cornerIconInset,
                      right: VamosCalendarTheme.cornerIconInset,
                      child: _buildCornerIcons(),
                    ),
                    if (_hasDots)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: VamosCalendarTheme.taskDotsBottom,
                        child: Transform.translate(
                          offset: const Offset(0, -1),
                          child: Center(
                            child: _buildTaskDots(widget.dayInfo!),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Border? _buildBorder() {
    if (widget.isSelected) {
      return Border.all(color: VamosCalendarTheme.selectedColor);
    }
    if (_showWeekendFill) {
      return null;
    }
    return Border.all(
      color: _isTodayOutline
          ? VamosCalendarTheme.selectedColor
          : VamosCalendarTheme.tileBorder,
      width: _isTodayOutline
          ? 1.5
          : VamosCalendarTheme.tileBorderWidth,
    );
  }

  Widget _buildCornerIcons() {
    if (!_hasVisibleEvent && !_hasVisibleSuggestion) {
      return const SizedBox.shrink();
    }

    if (_hasVisibleEvent && _hasVisibleSuggestion) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _eventIcon(),
          const SizedBox(width: VamosCalendarTheme.dualIconGap),
          _suggestionIcon(),
        ],
      );
    }

    if (_hasVisibleEvent) {
      return _eventIcon();
    }

    return _suggestionIcon();
  }

  Widget _eventIcon() {
    return CalendarFilterIconReveal(
      visible: true,
      playReveal: widget.animateEventReveal,
      icon: Icons.celebration_outlined,
      color: _iconColor(CalendarIndicatorColors.eventBlue),
      opacity: _iconOpacity,
      iconSize: VamosCalendarTheme.cornerIconSize,
      delayMs: filterRevealDelayForDay(widget.day),
    );
  }

  Widget _suggestionIcon() {
    return CalendarFilterIconReveal(
      visible: true,
      playReveal: widget.animateSuggestionReveal,
      icon: Icons.lightbulb_outline,
      color: _iconColor(CalendarIndicatorColors.suggestionMagenta),
      opacity: _iconOpacity,
      iconSize: VamosCalendarTheme.cornerIconSize,
      delayMs: filterRevealDelayForDay(widget.day) + 6,
    );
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
    final double dotStep = VamosCalendarTheme.taskDotSize *
        (1 - VamosCalendarTheme.dotOverlap);
    final double width = visible.isEmpty
        ? 0
        : hasOverflow
            ? visible.length * dotStep +
                VamosCalendarTheme.plusIndicatorWidth
            : (visible.length - 1) * dotStep +
                VamosCalendarTheme.taskDotSize;

    return SizedBox(
      width: width,
      height: VamosCalendarTheme.taskDotSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerLeft,
        children: [
          for (int i = 0; i < visible.length; i++)
            Positioned(
              left: i * dotStep,
              top: 0,
              child: _taskDot(visible[i]),
            ),
          if (hasOverflow)
            Positioned(
              left: visible.length * dotStep,
              top: 0,
              bottom: 0,
              width: VamosCalendarTheme.plusIndicatorWidth,
              child: _plusIndicator(),
            ),
        ],
      ),
    );
  }

  Widget _plusIndicator() {
    return Center(
      child: Text(
        '+',
        style: TextStyle(
          fontSize: VamosCalendarTheme.plusFontSize,
          fontWeight: FontWeight.w700,
          height: 1,
          color: widget.isSelected
              ? Colors.white.withValues(alpha: 0.9)
              : AppColors.subtitle,
        ),
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: false,
          applyHeightToLastDescent: false,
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
        return _dot(VamosCalendarTheme.upcomingDotColor);
    }
  }

  Widget _dot(Color color) {
    return Container(
      width: VamosCalendarTheme.taskDotSize,
      height: VamosCalendarTheme.taskDotSize,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
