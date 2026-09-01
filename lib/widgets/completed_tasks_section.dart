import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/models/task_view_mode.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/widgets/home_task_card.dart';

/// Collapsible completed-tasks footer for the Home list.
class CompletedTasksSection extends StatefulWidget {
  final List<TaskModel> completedTasks;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;
  final ValueChanged<TaskModel> onOpenTask;
  final ValueChanged<TaskModel>? onRestoreTask;
  final Future<void> Function() onClearRequested;
  final TaskViewMode viewMode;
  final double contentHorizontalInset;

  const CompletedTasksSection({
    super.key,
    required this.completedTasks,
    required this.expanded,
    required this.onExpandedChanged,
    required this.onOpenTask,
    this.onRestoreTask,
    required this.onClearRequested,
    this.viewMode = TaskViewMode.comfortable,
    this.contentHorizontalInset = 24,
  });

  @override
  State<CompletedTasksSection> createState() => _CompletedTasksSectionState();
}

class _CompletedTasksSectionState extends State<CompletedTasksSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _appearController;
  late final Animation<double> _appearOpacity;
  late final Animation<Offset> _appearSlide;

  @override
  void initState() {
    super.initState();
    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _appearOpacity = CurvedAnimation(
      parent: _appearController,
      curve: Curves.easeOutCubic,
    );
    _appearSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _appearController, curve: Curves.easeOutCubic),
    );

    if (widget.completedTasks.isNotEmpty) {
      _appearController.value = 1;
    }
  }

  @override
  void didUpdateWidget(CompletedTasksSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool wasEmpty = oldWidget.completedTasks.isEmpty;
    final bool isEmpty = widget.completedTasks.isEmpty;
    if (wasEmpty && !isEmpty) {
      _appearController.forward(from: 0);
    } else if (!wasEmpty && isEmpty) {
      _appearController.reverse();
    }
  }

  @override
  void dispose() {
    _appearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.completedTasks.isEmpty && _appearController.isDismissed) {
      return const SizedBox.shrink();
    }

    return FadeTransition(
      opacity: _appearOpacity,
      child: SlideTransition(
        position: _appearSlide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.contentHorizontalInset,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () =>
                          widget.onExpandedChanged(!widget.expanded),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            AnimatedRotation(
                              turns: widget.expanded ? 0.25 : 0,
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              child: Icon(
                                Icons.play_arrow_rounded,
                                size: 18,
                                color: AppColors.subtitle.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: AppColors.subtitle.withValues(alpha: 0.9),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.2),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  'Ukończone (${widget.completedTasks.length})',
                                  key: ValueKey<int>(
                                    widget.completedTasks.length,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.subtitle,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onClearRequested(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Wyczyść',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: widget.expanded
                  ? Column(
                      children: [
                        for (final TaskModel task in widget.completedTasks)
                          HomeTaskCard(
                            key: ObjectKey(task.identity),
                            task: task,
                            showAsCompleted: true,
                            viewMode: widget.viewMode,
                            supportContentInset: widget.contentHorizontalInset,
                            onOpen: () => widget.onOpenTask(task),
                            onRestore: widget.onRestoreTask == null
                                ? null
                                : () => widget.onRestoreTask!(task),
                          ),
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEAEAEA)),
          ],
        ),
      ),
    );
  }
}
