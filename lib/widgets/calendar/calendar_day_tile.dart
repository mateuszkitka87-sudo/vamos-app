import 'package:flutter/material.dart';
import 'package:vamos_app/data/calendar_tile_background_demo.dart';
import 'package:vamos_app/models/calendar_day_info.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/widgets/calendar/calendar_day_tile_background.dart';
import 'package:vamos_app/widgets/calendar/calendar_indicator_colors.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

enum _TaskDotKind { overdue, completed, planned }

enum CalendarDaySelectionStyle { monthGradient, weekLime }

enum _TileAccentBorder { none, event, suggestion, both, selected }

class CalendarDayTile extends StatelessWidget {
  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final CalendarDayInfo? dayInfo;
  final bool showTasks;
  final bool showNearbyEvents;
  final bool showSuggestions;
  final CalendarDaySelectionStyle selectionStyle;
  final VoidCallback? onTap;

  static final Color _tileTint = AppColors.primary.withValues(alpha: 0.04);
  static final Color _outsideTileTint =
      AppColors.primary.withValues(alpha: 0.025);

  static const double _taskDotSize = 8;
  static const double _taskDotGap = 3;
  static const double _accentBorderWidth = 3;
  static const double _tileRadius = 12;

  const CalendarDayTile({
    super.key,
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isOutside,
    this.dayInfo,
    required this.showTasks,
    required this.showNearbyEvents,
    required this.showSuggestions,
    this.selectionStyle = CalendarDaySelectionStyle.monthGradient,
    this.onTap,
  });

  bool get _useWeekLimeSelection =>
      isSelected && selectionStyle == CalendarDaySelectionStyle.weekLime;

  bool get _useMonthGradientSelection =>
      isSelected && selectionStyle == CalendarDaySelectionStyle.monthGradient;

  bool get _hasDemoBackground =>
      CalendarTileBackgroundDemo.isDemoDay(day) && !isOutside;

  bool get _hasVisibleEvent =>
      showNearbyEvents && dayInfo?.hasNearbyEvent == true && !isOutside;

  bool get _hasVisibleSuggestion =>
      showSuggestions && dayInfo?.hasSuggestion == true && !isOutside;

  _TileAccentBorder get _accentBorder {
    if (_useMonthGradientSelection) {
      return _TileAccentBorder.selected;
    }
    if (isSelected) {
      return _TileAccentBorder.none;
    }
    if (_hasVisibleEvent && _hasVisibleSuggestion) {
      return _TileAccentBorder.both;
    }
    if (_hasVisibleEvent) {
      return _TileAccentBorder.event;
    }
    if (_hasVisibleSuggestion) {
      return _TileAccentBorder.suggestion;
    }
    return _TileAccentBorder.none;
  }

  Color _tileBackgroundColor() {
    if (_hasDemoBackground) {
      return Colors.transparent;
    }

    if (_useWeekLimeSelection) {
      return AppColors.lime.withValues(alpha: 0.88);
    }
    if (_useMonthGradientSelection) {
      return AppColors.lime;
    }
    return isOutside ? _outsideTileTint : _tileTint;
  }

  /// Opaque fill matching the current tile look, so stroke colors
  /// never bleed through a translucent background.
  Color _opaqueInnerFill() {
    final Color fill = _tileBackgroundColor();
    if (fill.a >= 1.0) {
      return fill;
    }
    if (fill.a == 0) {
      return Colors.white;
    }
    return Color.alphaBlend(fill, Colors.white);
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(
      padding: const EdgeInsets.fromLTRB(5, 5, 5, 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  '${day.day}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isOutside
                        ? AppColors.subtitle.withValues(alpha: 0.5)
                        : isToday
                            ? AppColors.primary
                            : AppColors.text,
                    shadows: _hasDemoBackground
                        ? <Shadow>[
                            Shadow(
                              color: Colors.white.withValues(alpha: 0.95),
                              blurRadius: 6,
                            ),
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
              if (isToday && !isSelected) ...[
                const SizedBox(width: 2),
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const Spacer(),
          _buildTaskDotsArea(),
        ],
      ),
    );

    final Widget tileBody = _hasDemoBackground
        ? Stack(
            fit: StackFit.expand,
            children: [
              const CalendarDayTileBackground(),
              if (_useMonthGradientSelection)
                Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.lime.withValues(alpha: 0.35),
                  ),
                ),
              if (_useWeekLimeSelection)
                Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.lime.withValues(alpha: 0.55),
                  ),
                ),
              content,
            ],
          )
        : content;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.all(2),
        child: _buildBorderedTile(tileBody),
      ),
    );
  }

  Widget _buildBorderedTile(Widget tileBody) {
    final _TileAccentBorder border = _accentBorder;
    final Color fillColor = _tileBackgroundColor();
    final List<BoxShadow>? shadows = _useMonthGradientSelection
        ? [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
        : _useWeekLimeSelection
            ? null
            : AppShadows.sm;

    if (border == _TileAccentBorder.selected) {
      return Container(
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(_tileRadius),
          border: Border.all(color: AppColors.primary, width: 2),
          boxShadow: shadows,
        ),
        clipBehavior: Clip.antiAlias,
        child: tileBody,
      );
    }

    if (border == _TileAccentBorder.none) {
      return Container(
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(_tileRadius),
          boxShadow: shadows,
        ),
        clipBehavior: Clip.antiAlias,
        child: tileBody,
      );
    }

    final Decoration outerDecoration;
    switch (border) {
      case _TileAccentBorder.event:
        outerDecoration = BoxDecoration(
          color: CalendarIndicatorColors.eventBlue,
          borderRadius: BorderRadius.circular(_tileRadius),
          boxShadow: shadows,
        );
      case _TileAccentBorder.suggestion:
        outerDecoration = BoxDecoration(
          color: CalendarIndicatorColors.suggestionMagenta,
          borderRadius: BorderRadius.circular(_tileRadius),
          boxShadow: shadows,
        );
      case _TileAccentBorder.both:
        outerDecoration = BoxDecoration(
          borderRadius: BorderRadius.circular(_tileRadius),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              CalendarIndicatorColors.eventBlue,
              CalendarIndicatorColors.suggestionMagenta,
            ],
          ),
          boxShadow: shadows,
        );
      case _TileAccentBorder.none:
      case _TileAccentBorder.selected:
        outerDecoration = const BoxDecoration();
    }

    return Container(
      padding: const EdgeInsets.all(_accentBorderWidth),
      decoration: outerDecoration,
      child: Container(
        decoration: BoxDecoration(
          color: _opaqueInnerFill(),
          borderRadius: BorderRadius.circular(
            _tileRadius - _accentBorderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: tileBody,
      ),
    );
  }

  Widget _buildTaskDotsArea() {
    if (!showTasks || dayInfo == null || !dayInfo!.hasTaskDots) {
      return const SizedBox(height: 20);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: _buildTaskDots(dayInfo!),
      ),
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

    final List<_TaskDotKind> visible = kinds.take(4).toList();
    final List<_TaskDotKind> topRow = visible.take(2).toList();
    final List<_TaskDotKind> bottomRow =
        visible.length > 2 ? visible.skip(2).toList() : <_TaskDotKind>[];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dotRow(topRow),
        if (bottomRow.isNotEmpty) ...[
          const SizedBox(height: _taskDotGap),
          _dotRow(bottomRow),
        ],
      ],
    );
  }

  Widget _dotRow(List<_TaskDotKind> kinds) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < kinds.length; i++) ...[
          if (i > 0) const SizedBox(width: _taskDotGap),
          _taskDot(kinds[i]),
        ],
      ],
    );
  }

  Widget _taskDot(_TaskDotKind kind) {
    switch (kind) {
      case _TaskDotKind.overdue:
        return _indicatorDot(AppColors.danger);
      case _TaskDotKind.completed:
        return _indicatorDot(AppColors.success);
      case _TaskDotKind.planned:
        return Container(
          width: _taskDotSize,
          height: _taskDotSize,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.subtitle.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
        );
    }
  }

  Widget _indicatorDot(Color color) {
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
