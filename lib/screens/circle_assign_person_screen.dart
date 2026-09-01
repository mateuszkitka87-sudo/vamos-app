import 'package:flutter/material.dart';
import 'package:vamos_app/models/circle_help_draft.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/circle/circle_person_avatar.dart';

/// Assigns a Circle member as the subject of a configured help request.
class CircleAssignPersonScreen extends StatefulWidget {
  final CircleHelpDraft draft;

  const CircleAssignPersonScreen({
    super.key,
    required this.draft,
  });

  @override
  State<CircleAssignPersonScreen> createState() =>
      _CircleAssignPersonScreenState();
}

class _CircleAssignPersonScreenState extends State<CircleAssignPersonScreen> {
  static const double _backButtonSize = 46;

  static const List<_AssignPerson> _people = <_AssignPerson>[
    _AssignPerson(
      animal: CircleAnimalKind.rabbit,
      name: 'Tata',
      personId: 'person_tata',
      displayName: 'Jan Kowalski',
      hint: 'Pomoc z zakupami',
    ),
    _AssignPerson(
      animal: CircleAnimalKind.fox,
      name: 'Babcia Zosia',
      personId: 'person_babcia',
      displayName: 'Zofia Nowak',
      hint: 'Odbiór leków',
    ),
    _AssignPerson(
      animal: CircleAnimalKind.owl,
      name: 'Ania',
      personId: 'person_ania',
      displayName: 'Anna Wiśniewska',
      hint: 'Transport',
    ),
    _AssignPerson(
      animal: CircleAnimalKind.bear,
      name: 'Jan',
      personId: 'person_jan',
      displayName: 'Jan',
      hint: 'Wsparcie',
    ),
    _AssignPerson(
      animal: CircleAnimalKind.cat,
      name: 'Maria',
      personId: 'person_maria',
      displayName: 'Maria Kowalska',
      hint: 'Wsparcie',
    ),
    _AssignPerson(
      animal: CircleAnimalKind.turtle,
      name: 'Piotr',
      personId: 'person_piotr',
      displayName: 'Piotr Zieliński',
      hint: 'Wsparcie',
    ),
  ];

  String? _selectedName;

  @override
  void initState() {
    super.initState();
    _selectedName = widget.draft.personName;
    if (_selectedName != null &&
        !_people.any((_AssignPerson person) => person.name == _selectedName)) {
      _selectedName = null;
    }
  }

  void _goNext() {
    _AssignPerson? selected;
    for (final _AssignPerson person in _people) {
      if (person.name == _selectedName) {
        selected = person;
        break;
      }
    }
    if (selected == null) {
      return;
    }
    widget.draft
      ..personName = selected.name
      ..personAnimal = selected.animal
      ..personId = selected.personId
      ..personDisplayName = selected.displayName;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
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
                    Text('Wybierz osobę', style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Komu chcesz przypisać tę prośbę?',
                      style: AppTextStyles.subtitle,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _people.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (BuildContext context, int index) {
                          final _AssignPerson person = _people[index];
                          final bool selected = person.name == _selectedName;
                          return _AssignPersonRow(
                            person: person,
                            selected: selected,
                            onTap: () {
                              setState(() => _selectedName = person.name);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.sm,
                AppSpacing.xxl,
                AppSpacing.lg,
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppSpacing.actionCardHeight,
                child: ElevatedButton(
                  onPressed: _selectedName == null ? null : _goNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.card,
                    disabledBackgroundColor:
                        AppColors.primary.withValues(alpha: 0.35),
                    disabledForegroundColor:
                        AppColors.card.withValues(alpha: 0.85),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                    textStyle: AppTextStyles.button.copyWith(fontSize: 16),
                  ),
                  child: const Text('Dalej'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssignPerson {
  final CircleAnimalKind animal;
  final String name;
  final String personId;
  final String displayName;
  final String hint;

  const _AssignPerson({
    required this.animal,
    required this.name,
    required this.personId,
    required this.displayName,
    required this.hint,
  });
}

class _AssignPersonRow extends StatelessWidget {
  final _AssignPerson person;
  final bool selected;
  final VoidCallback onTap;

  const _AssignPersonRow({
    required this.person,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected ? AppShadows.elevated : AppShadows.sm,
        ),
        child: Row(
          children: [
            CirclePersonAvatar(
              personName: person.name,
              animal: person.animal,
              enableHero: false,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    person.hint,
                    style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.chevron_right,
              color: selected ? AppColors.primary : AppColors.subtitle,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
