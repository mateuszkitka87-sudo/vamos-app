import 'package:flutter/material.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// UI-only predefined task picker for the Circle module.
///
/// No saving, no backend, no task-model changes.
class CircleAddTaskScreen extends StatelessWidget {
  const CircleAddTaskScreen({super.key});

  static const double _backButtonSize = 46;

  static const List<_PresetTask> _presets = <_PresetTask>[
    _PresetTask(
      icon: Icons.shopping_cart_outlined,
      title: 'Zakupy spożywcze',
    ),
    _PresetTask(
      icon: Icons.medication_outlined,
      title: 'Odbierz leki',
    ),
    _PresetTask(
      icon: Icons.directions_car_outlined,
      title: 'Transport',
    ),
    _PresetTask(
      icon: Icons.local_hospital_outlined,
      title: 'Wizyta lekarska',
    ),
    _PresetTask(
      icon: Icons.restaurant_outlined,
      title: 'Przygotuj posiłek',
    ),
    _PresetTask(
      icon: Icons.directions_walk_outlined,
      title: 'Spacer',
    ),
    _PresetTask(
      icon: Icons.pets_outlined,
      title: 'Wyprowadź psa',
    ),
    _PresetTask(
      icon: Icons.cleaning_services_outlined,
      title: 'Posprzątaj mieszkanie',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth >= 520 ? 3 : 2;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: _backButtonSize,
                        height: _backButtonSize,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          boxShadow: AppShadows.sm,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      'Dodaj zadanie',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Wybierz gotowe zadanie lub utwórz własne.',
                      style: AppTextStyles.subtitle,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      'Gotowe zadania',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Wybierz jedno z gotowych zadań lub utwórz własne.',
                      style: AppTextStyles.subtitle,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    GridView.builder(
                      itemCount: _presets.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: AppSpacing.md,
                        mainAxisSpacing: AppSpacing.md,
                        mainAxisExtent: 148,
                      ),
                      itemBuilder: (context, index) {
                        final _PresetTask task = _presets[index];
                        return _PresetTaskCard(
                          icon: task.icon,
                          title: task.title,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _CustomTaskCard(),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PresetTask {
  final IconData icon;
  final String title;

  const _PresetTask({
    required this.icon,
    required this.title,
  });
}

class _PresetTaskCard extends StatefulWidget {
  final IconData icon;
  final String title;

  const _PresetTaskCard({
    required this.icon,
    required this.title,
  });

  @override
  State<_PresetTaskCard> createState() => _PresetTaskCardState();
}

class _PresetTaskCardState extends State<_PresetTaskCard> {
  static const Duration _pressDuration = Duration(milliseconds: 120);

  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: () {},
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: _pressDuration,
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: _pressed ? AppColors.primary : AppColors.border,
              width: _pressed ? 1.5 : 1,
            ),
            boxShadow: AppShadows.sm,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  size: 33,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomTaskCard extends StatelessWidget {
  const _CustomTaskCard();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nie ma odpowiedniego zadania?',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Utwórz własne',
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                Icons.chevron_right,
                color: AppColors.subtitle,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
