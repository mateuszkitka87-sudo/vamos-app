import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/widgets/home_support_request_card.dart';

/// Top-of-Home Pomoc section: horizontal carousel + expand to vertical list.
class HomeHelpSection extends StatefulWidget {
  final List<TaskModel> requests;
  final ValueChanged<TaskModel> onOpen;
  final ValueChanged<TaskModel> onAccept;
  final double horizontalInset;

  const HomeHelpSection({
    super.key,
    required this.requests,
    required this.onOpen,
    required this.onAccept,
    this.horizontalInset = 24,
  });

  @override
  State<HomeHelpSection> createState() => _HomeHelpSectionState();
}

class _HomeHelpSectionState extends State<HomeHelpSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.requests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.horizontalInset),
          child: Text(
            'Pomoc',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _expanded ? _buildExpandedList() : _buildCarousel(),
        ),
        if (widget.requests.length > 1) ...[
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.horizontalInset),
            child: Align(
              alignment: Alignment.center,
              child: InkWell(
                onTap: () {
                  setState(() {
                    _expanded = !_expanded;
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _expanded ? 'Zwiń' : 'Pokaż wszystkie',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.magenta,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.magenta,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        const Divider(height: 1, thickness: 1, color: Color(0xFFEAEAEA)),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  Widget _buildCarousel() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double viewport = constraints.maxWidth;
        final double cardWidth = (viewport * 0.78).clamp(240.0, 340.0);

        return SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: widget.horizontalInset),
            itemCount: widget.requests.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int index) {
              final TaskModel task = widget.requests[index];
              return SizedBox(
                width: cardWidth,
                child: HomeSupportRequestCard(
                  key: ObjectKey(task.identity),
                  task: task,
                  compact: true,
                  onOpen: () => widget.onOpen(task),
                  onAccept: () => widget.onAccept(task),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildExpandedList() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.horizontalInset),
      child: Column(
        children: [
          for (int i = 0; i < widget.requests.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            HomeSupportRequestCard(
              key: ObjectKey(widget.requests[i].identity),
              task: widget.requests[i],
              onOpen: () => widget.onOpen(widget.requests[i]),
              onAccept: () => widget.onAccept(widget.requests[i]),
            ),
          ],
        ],
      ),
    );
  }
}
