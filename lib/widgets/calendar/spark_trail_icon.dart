import 'package:flutter/material.dart';

import 'package:vamos_app/widgets/calendar/vamos_calendar_theme.dart';

/// Elegant filter reveal: fade + scale + slight upward motion.
class CalendarFilterIconReveal extends StatefulWidget {
  final bool visible;
  final bool playReveal;
  final IconData icon;
  final Color color;
  final double opacity;
  final double iconSize;
  final int delayMs;

  const CalendarFilterIconReveal({
    super.key,
    required this.visible,
    required this.playReveal,
    required this.icon,
    required this.color,
    required this.opacity,
    this.iconSize = 12,
    this.delayMs = 0,
  });

  @override
  State<CalendarFilterIconReveal> createState() =>
      _CalendarFilterIconRevealState();
}

class _CalendarFilterIconRevealState extends State<CalendarFilterIconReveal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: VamosCalendarTheme.filterRevealDuration,
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: VamosCalendarTheme.selectCurve,
    );
    if (widget.visible && widget.playReveal) {
      _scheduleReveal();
    } else if (widget.visible) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(CalendarFilterIconReveal oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.visible && widget.visible && widget.playReveal) {
      _scheduleReveal();
    } else if (oldWidget.visible && !widget.visible) {
      _controller.stop();
      _controller.value = 0;
    } else if (widget.visible && !widget.playReveal) {
      _controller.value = 1;
    }
  }

  void _scheduleReveal() {
    _controller.value = 0;
    Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted && widget.visible && widget.playReveal) {
        _controller.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) {
      return SizedBox(width: widget.iconSize, height: widget.iconSize);
    }

    if (!widget.playReveal) {
      return _buildIcon(progress: 1);
    }

    return AnimatedBuilder(
      animation: _progress,
      builder: (context, child) => _buildIcon(progress: _progress.value),
    );
  }

  Widget _buildIcon({required double progress}) {
    return Opacity(
      opacity: progress * widget.opacity,
      child: Transform.translate(
        offset: Offset(0, (1 - progress) * VamosCalendarTheme.filterRevealOffsetY),
        child: Transform.scale(
          scale: VamosCalendarTheme.filterScaleBegin +
              progress * (VamosCalendarTheme.filterScaleEnd -
                  VamosCalendarTheme.filterScaleBegin),
          child: Icon(
            widget.icon,
            size: widget.iconSize,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

/// Stable per-day delay in the 20–50 ms range.
int filterRevealDelayForDay(DateTime day) {
  final int seed = day.year * 10000 + day.month * 100 + day.day;
  return VamosCalendarTheme.filterDelayMinMs +
      (seed % VamosCalendarTheme.filterDelayRangeMs);
}
