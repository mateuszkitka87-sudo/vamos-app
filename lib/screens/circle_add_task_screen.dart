import 'package:flutter/material.dart';
import 'package:vamos_app/models/circle_help_draft.dart';
import 'package:vamos_app/screens/circle_task_configure_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/circle/circle_person_avatar.dart';

/// UI-only help-template picker for a Circle support request.
///
/// No saving, no backend, no task-model changes.
class CircleAddTaskScreen extends StatelessWidget {
  final String personName;
  final CircleAnimalKind animal;

  const CircleAddTaskScreen({
    super.key,
    required this.personName,
    required this.animal,
  });

  static const double _backButtonSize = 46;

  static const List<_PresetTask> _presets = <_PresetTask>[
    _PresetTask(
      kind: CircleTaskKind.groceries,
      icon: Icons.shopping_cart_outlined,
      title: 'Zakupy spożywcze',
    ),
    _PresetTask(
      kind: CircleTaskKind.pickupMeds,
      icon: Icons.medication_outlined,
      title: 'Odbierz leki',
    ),
    _PresetTask(
      kind: CircleTaskKind.transport,
      icon: Icons.directions_car_outlined,
      title: 'Transport',
    ),
    _PresetTask(
      kind: CircleTaskKind.doctorVisit,
      icon: Icons.local_hospital_outlined,
      title: 'Wizyta lekarska',
    ),
    _PresetTask(
      kind: CircleTaskKind.meal,
      icon: Icons.restaurant_outlined,
      title: 'Przygotuj posiłek',
    ),
    _PresetTask(
      kind: CircleTaskKind.walk,
      icon: Icons.directions_walk_outlined,
      title: 'Spacer',
    ),
    _PresetTask(
      kind: CircleTaskKind.cleaning,
      icon: Icons.cleaning_services_outlined,
      title: 'Posprzątaj mieszkanie',
    ),
    _PresetTask(
      kind: CircleTaskKind.walkDog,
      icon: Icons.pets_outlined,
      title: 'Wyprowadź psa',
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CirclePersonAvatar(
                          personName: personName,
                          animal: animal,
                          size: 56,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Jakiej pomocy potrzebuje $personName?',
                                style: AppTextStyles.title.copyWith(
                                  fontSize: 26,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Wybierz jedną z gotowych form pomocy\nlub utwórz własne zadanie.',
                                style: AppTextStyles.subtitle,
                              ),
                            ],
                          ),
                        ),
                      ],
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
                          kind: task.kind,
                          icon: task.icon,
                          title: task.title,
                          personName: personName,
                          animal: animal,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _CustomTaskCard(
                      personName: personName,
                      animal: animal,
                    ),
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
  final CircleTaskKind kind;
  final IconData icon;
  final String title;

  const _PresetTask({
    required this.kind,
    required this.icon,
    required this.title,
  });
}

class _PresetTaskCard extends StatefulWidget {
  final CircleTaskKind kind;
  final IconData icon;
  final String title;
  final String personName;
  final CircleAnimalKind animal;

  const _PresetTaskCard({
    required this.kind,
    required this.icon,
    required this.title,
    required this.personName,
    required this.animal,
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
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CircleTaskConfigureScreen(
              draft: CircleHelpDraft.fromPreset(
                kind: widget.kind,
                title: widget.title,
                icon: widget.icon,
                suggestedPersonName: widget.personName,
                suggestedAnimal: widget.animal,
              ),
            ),
          ),
        );
      },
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
  final String personName;
  final CircleAnimalKind animal;

  const _CustomTaskCard({
    required this.personName,
    required this.animal,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CircleTaskConfigureScreen(
                draft: CircleHelpDraft.fromPreset(
                  kind: CircleTaskKind.custom,
                  title: 'Własne zadanie',
                  icon: Icons.add_circle_outline,
                  suggestedPersonName: personName,
                  suggestedAnimal: animal,
                ),
              ),
            ),
          );
        },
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
                      'Inna forma pomocy',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Utwórz własne zadanie,\njeśli nie pasuje żadna z gotowych propozycji.',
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
