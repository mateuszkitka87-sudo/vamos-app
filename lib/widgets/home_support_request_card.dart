import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/support_request_gradients.dart';
import 'package:vamos_app/utils/task_due_date_label.dart';
import 'package:vamos_app/widgets/circle/circle_person_avatar.dart';

/// Single Support Request card for Home Pomoc carousel / expanded list.
class HomeSupportRequestCard extends StatefulWidget {
  final TaskModel task;
  final VoidCallback onOpen;
  final VoidCallback? onAccept;
  final bool compact;

  const HomeSupportRequestCard({
    super.key,
    required this.task,
    required this.onOpen,
    this.onAccept,
    this.compact = false,
  });

  @override
  State<HomeSupportRequestCard> createState() => _HomeSupportRequestCardState();
}

class _HomeSupportRequestCardState extends State<HomeSupportRequestCard>
    with TickerProviderStateMixin {
  bool _accepting = false;
  bool _accepted = false;

  late final AnimationController _pulseController;
  late final AnimationController _glowController;
  late final Animation<double> _pulse;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _pulse = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.05)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.05, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 55,
      ),
    ]).animate(_pulseController);
    _glow = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
    ]).animate(_glowController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _handleAccept() async {
    if (_accepting || _accepted || widget.onAccept == null) {
      return;
    }
    setState(() {
      _accepting = true;
      _accepted = true;
    });
    _pulseController.forward(from: 0);
    _glowController.forward(from: 0);
    await Future<void>.delayed(const Duration(milliseconds: 380));
    if (!mounted) {
      return;
    }
    widget.onAccept!();
  }

  @override
  Widget build(BuildContext context) {
    final TaskModel task = widget.task;
    final String groupLabel =
        task.supportGroupLabel.isEmpty ? 'Rodzina' : task.supportGroupLabel;
    final TaskDueDateLabel? dueLabel = TaskDueDateLabel.forDate(task.dueDate);
    final String dayText = dueLabel?.text ?? 'Dzisiaj';
    final String timeText = _formatTime(task.dueDate);
    final String metaLine = '$groupLabel • $dayText • $timeText';
    final LinearGradient gradient = task.supportGradientIndex >= 0
        ? SupportRequestGradients.forIndex(task.supportGradientIndex)
        : SupportRequestGradients.forId(
            task.supportPersonId ?? task.supportRequestId,
          );

    final double personSize = widget.compact ? 17.0 : 20.0;
    final double titleSize = widget.compact ? 13.0 : 14.0;
    final double avatarSize = widget.compact ? 34.0 : 42.0;
    final EdgeInsets padding = widget.compact
        ? const EdgeInsets.fromLTRB(14, 12, 12, 12)
        : const EdgeInsets.fromLTRB(16, 14, 12, 14);

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_pulse, _glow]),
      builder: (BuildContext context, Widget? _) {
        return Transform.scale(
          scale: 1.0 + (_glow.value * 0.012),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.card),
              onTap: _accepted ? null : widget.onOpen,
              onLongPress: _accepted ? null : widget.onOpen,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: Stack(
                  clipBehavior: Clip.antiAlias,
                  children: [
                  Ink(
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(color: const Color(0xFFE9DFFF)),
                    ),
                    child: Padding(
                      padding: padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Pomoc dla:',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.subtitle,
                                      ),
                                    ),
                                    Text(
                                      task.supportForPerson,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: personSize,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.text,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      task.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: titleSize,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      metaLine,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4A4458),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              CirclePersonAvatar(
                                personName: task.supportForPerson,
                                animal: CirclePersonAvatar.animalFromKey(
                                  task.supportAnimal,
                                ),
                                size: avatarSize,
                                enableHero: false,
                                softPurpleStyle: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ScaleTransition(
                            scale: _pulse,
                            child: _buildAcceptButton(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_glow.value > 0.01)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppRadius.card),
                            gradient: LinearGradient(
                              begin: gradient.begin,
                              end: gradient.end,
                              colors: <Color>[
                                Colors.white.withValues(
                                  alpha: 0.42 * _glow.value,
                                ),
                                ...gradient.colors.map(
                                  (Color color) => Color.lerp(
                                    color,
                                    Colors.white,
                                    0.28 * _glow.value,
                                  )!.withValues(alpha: 0.38 * _glow.value),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }

  Widget _buildAcceptButton() {
    final Color fill =
        _accepted ? AppColors.success : AppColors.magenta;
    final String label = _accepted ? 'Przyjęte' : 'Akceptuj';

    return Material(
      color: Colors.white.withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _accepted ? null : _handleAccept,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: widget.compact ? 36 : 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: fill.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _accepted ? Icons.check_circle_rounded : Icons.check_rounded,
                size: 18,
                color: fill,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fill,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatTime(DateTime? dueDate) {
    if (dueDate == null) {
      return '17:00';
    }
    final String hour = dueDate.hour.toString().padLeft(2, '0');
    final String minute = dueDate.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
