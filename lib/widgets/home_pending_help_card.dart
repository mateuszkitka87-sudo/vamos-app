import 'package:flutter/material.dart';
import 'package:vamos_app/data/help_request_store.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// Pending support request card for Home — accepts with status + fade-out.
class HomePendingHelpCard extends StatefulWidget {
  final HelpRequest request;
  final VoidCallback onAccepted;

  const HomePendingHelpCard({
    super.key,
    required this.request,
    required this.onAccepted,
  });

  @override
  State<HomePendingHelpCard> createState() => _HomePendingHelpCardState();
}

class _HomePendingHelpCardState extends State<HomePendingHelpCard>
    with TickerProviderStateMixin {
  late final AnimationController _statusController;
  late final AnimationController _exitController;
  late final Animation<double> _statusScale;
  late final Animation<double> _exitOpacity;
  late final Animation<double> _exitSize;

  bool _accepting = false;

  @override
  void initState() {
    super.initState();
    _statusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _statusScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.7, end: 1.15)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 60,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.15, end: 1)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
    ]).animate(_statusController);
    _exitOpacity = CurvedAnimation(
      parent: _exitController,
      curve: Curves.easeOut,
    );
    _exitSize = CurvedAnimation(
      parent: _exitController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _statusController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  Future<void> _accept() async {
    if (_accepting) {
      return;
    }
    setState(() => _accepting = true);
    await _statusController.forward();
    await Future<void>.delayed(const Duration(milliseconds: 180));
    await _exitController.forward();
    if (!mounted) {
      return;
    }
    widget.onAccepted();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: Tween<double>(begin: 1, end: 0).animate(_exitSize),
      axisAlignment: -1,
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(_exitOpacity),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _statusController,
                builder: (context, child) {
                  if (_accepting) {
                    return Transform.scale(
                      scale: _statusScale.value,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppColors.card,
                          size: 24,
                        ),
                      ),
                    );
                  }
                  return child!;
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.request.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _accepting
                          ? 'Przyjęto • ${widget.request.forPerson}'
                          : 'Oczekuje • ${widget.request.forPerson}',
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (!_accepting)
                TextButton(
                  onPressed: _accept,
                  child: Text(
                    'Przyjmij',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
