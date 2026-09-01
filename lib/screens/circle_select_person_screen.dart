import 'package:flutter/material.dart';
import 'package:vamos_app/screens/circle_add_task_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/circle/circle_person_avatar.dart';

/// UI-only person picker for Circle support requests.
///
/// Hardcoded demo data — no backend, add, edit, or delete.
class CircleSelectPersonScreen extends StatelessWidget {
  const CircleSelectPersonScreen({super.key});

  static const double _backButtonSize = 46;
  static const Duration _heroRouteDuration = Duration(milliseconds: 250);

  static const List<_DemoPerson> _people = <_DemoPerson>[
    _DemoPerson(animal: CircleAnimalKind.rabbit, name: 'Tata'),
    _DemoPerson(animal: CircleAnimalKind.fox, name: 'Babcia Zosia'),
    _DemoPerson(animal: CircleAnimalKind.owl, name: 'Ania'),
    _DemoPerson(animal: CircleAnimalKind.bear, name: 'Jan'),
    _DemoPerson(animal: CircleAnimalKind.cat, name: 'Maria'),
    _DemoPerson(animal: CircleAnimalKind.turtle, name: 'Piotr'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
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
                'Wybierz osobę',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Która osoba potrzebuje wsparcia?',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Expanded(
                child: ListView.separated(
                  itemCount: _people.length,
                  separatorBuilder: (context, index) => const SizedBox(
                    height: AppSpacing.md,
                  ),
                  itemBuilder: (context, index) {
                    return _PersonRow(
                      person: _people[index],
                      index: index,
                      routeDuration: _heroRouteDuration,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoPerson {
  final CircleAnimalKind animal;
  final String name;

  const _DemoPerson({
    required this.animal,
    required this.name,
  });
}

class _PersonRow extends StatefulWidget {
  final _DemoPerson person;
  final int index;
  final Duration routeDuration;

  const _PersonRow({
    required this.person,
    required this.index,
    required this.routeDuration,
  });

  @override
  State<_PersonRow> createState() => _PersonRowState();
}

class _PersonRowState extends State<_PersonRow>
    with SingleTickerProviderStateMixin {
  static const Duration _pressDuration = Duration(milliseconds: 120);
  static const Duration _appearDuration = Duration(milliseconds: 250);
  static const Duration _staggerDelay = Duration(milliseconds: 50);
  static const double _slideOffset = 10;

  late final AnimationController _appearController;
  late final Animation<double> _appearOpacity;
  late final Animation<double> _appearSlide;

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _appearController = AnimationController(
      vsync: this,
      duration: _appearDuration,
    );
    final CurvedAnimation curved = CurvedAnimation(
      parent: _appearController,
      curve: Curves.easeOut,
    );
    _appearOpacity = curved;
    _appearSlide = Tween<double>(begin: _slideOffset, end: 0).animate(curved);

    final Duration delay = _staggerDelay * widget.index;
    Future<void>.delayed(delay, () {
      if (mounted) {
        _appearController.forward();
      }
    });
  }

  @override
  void dispose() {
    _appearController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  void _openHelpTemplates() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: widget.routeDuration,
        reverseTransitionDuration: widget.routeDuration,
        pageBuilder: (context, animation, secondaryAnimation) {
          return CircleAddTaskScreen(
            personName: widget.person.name,
            animal: widget.person.animal,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _DemoPerson person = widget.person;

    return AnimatedBuilder(
      animation: _appearController,
      builder: (context, child) {
        return Opacity(
          opacity: _appearOpacity.value,
          child: Transform.translate(
            offset: Offset(0, _appearSlide.value),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: _openHelpTemplates,
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: _pressDuration,
          curve: Curves.easeOut,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.sm,
            ),
            child: Row(
              children: [
                CirclePersonAvatar(
                  personName: person.name,
                  animal: person.animal,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    person.name,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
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
      ),
    );
  }
}
