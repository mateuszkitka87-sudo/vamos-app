import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';

class CalendarTaskRow extends StatefulWidget {
  final TaskModel task;
  final bool isCompleted;
  final String? time;
  final String? category;
  final bool showReminder;
  final ValueChanged<bool> onCompletedChanged;
  final VoidCallback onOpen;

  const CalendarTaskRow({
    super.key,
    required this.task,
    required this.isCompleted,
    this.time,
    this.category,
    this.showReminder = false,
    required this.onCompletedChanged,
    required this.onOpen,
  });

  @override
  State<CalendarTaskRow> createState() => _CalendarTaskRowState();
}

class _CalendarTaskRowState extends State<CalendarTaskRow> {
  bool _checkboxPressed = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onOpen,
        splashColor: AppColors.primary.withValues(alpha: 0.06),
        highlightColor: AppColors.primary.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CalendarTaskCheckbox(
                isChecked: widget.isCompleted,
                isPressed: _checkboxPressed,
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onCompletedChanged(!widget.isCompleted);
                },
                onTapDown: () => setState(() => _checkboxPressed = true),
                onTapUp: () => setState(() => _checkboxPressed = false),
                onTapCancel: () => setState(() => _checkboxPressed = false),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: widget.isCompleted
                            ? AppColors.subtitle.withValues(alpha: 0.72)
                            : AppColors.text,
                        decoration: widget.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor:
                            AppColors.subtitle.withValues(alpha: 0.55),
                      ),
                      child: Text(
                        widget.task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (widget.time != null || widget.category != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _buildMetadata(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetadata() {
    final List<String> parts = <String>[];
    if (widget.time != null) {
      parts.add(widget.time!);
    }
    if (widget.category != null) {
      parts.add(widget.category!);
    }

    return Row(
      children: [
        Flexible(
          child: Text(
            parts.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.3,
              color: AppColors.subtitle.withValues(
                alpha: widget.isCompleted ? 0.6 : 0.95,
              ),
            ),
          ),
        ),
        if (widget.showReminder) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(
            Icons.notifications_none,
            size: 14,
            color: AppColors.primary.withValues(
              alpha: widget.isCompleted ? 0.5 : 0.85,
            ),
          ),
        ],
      ],
    );
  }
}

class _CalendarTaskCheckbox extends StatelessWidget {
  final bool isChecked;
  final bool isPressed;
  final VoidCallback onTap;
  final VoidCallback onTapDown;
  final VoidCallback onTapUp;
  final VoidCallback onTapCancel;

  const _CalendarTaskCheckbox({
    required this.isChecked,
    required this.isPressed,
    required this.onTap,
    required this.onTapDown,
    required this.onTapUp,
    required this.onTapCancel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onTapDown: (_) => onTapDown(),
      onTapUp: (_) => onTapUp(),
      onTapCancel: onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: TweenAnimationBuilder<double>(
        key: ValueKey<bool>(isChecked),
        tween: Tween<double>(begin: 0.90, end: 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: isPressed ? 0.92 : scale,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: isChecked ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColors.primary,
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            opacity: isChecked ? 1 : 0,
            child: const Icon(
              Icons.done_rounded,
              size: 13,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
