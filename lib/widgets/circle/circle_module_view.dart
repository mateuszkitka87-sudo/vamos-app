import 'package:flutter/material.dart';
import 'package:vamos_app/screens/circle_select_person_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// Circle module UI (Krąg / Dobro) — UI-only foundation.
class CircleModuleView extends StatefulWidget {
  const CircleModuleView({super.key});

  @override
  State<CircleModuleView> createState() => _CircleModuleViewState();
}

class _CircleModuleViewState extends State<CircleModuleView> {
  static const Duration _segmentDuration = Duration(milliseconds: 200);

  /// 0 = Krąg, 1 = Dobro
  int _selectedSegment = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CircleSegmentedControl(
          selectedIndex: _selectedSegment,
          duration: _segmentDuration,
          onChanged: (index) {
            if (index == _selectedSegment) {
              return;
            }
            setState(() => _selectedSegment = index);
          },
        ),
        const SizedBox(height: AppSpacing.xxl),
        Expanded(
          child: AnimatedSwitcher(
            duration: _segmentDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _selectedSegment == 0
                ? const _KragEmptyState(key: ValueKey<String>('krag'))
                : const _DobroEmptyState(key: ValueKey<String>('dobro')),
          ),
        ),
      ],
    );
  }
}

class _CircleSegmentedControl extends StatelessWidget {
  final int selectedIndex;
  final Duration duration;
  final ValueChanged<int> onChanged;

  const _CircleSegmentedControl({
    required this.selectedIndex,
    required this.duration,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double segmentWidth = constraints.maxWidth / 2;

          return Stack(
            children: [
              AnimatedAlign(
                duration: duration,
                curve: Curves.easeInOutCubic,
                alignment: selectedIndex == 0
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Container(
                  width: segmentWidth,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    boxShadow: AppShadows.sm,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _SegmentLabel(
                      label: 'Krąg wsparcia',
                      selected: selectedIndex == 0,
                      onTap: () => onChanged(0),
                    ),
                  ),
                  Expanded(
                    child: _SegmentLabel(
                      label: 'Lokalna społeczność',
                      selected: selectedIndex == 1,
                      onTap: () => onChanged(1),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOutCubic,
            style: AppTextStyles.body.copyWith(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? AppColors.primary : AppColors.subtitle,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KragEmptyState extends StatelessWidget {
  const _KragEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _PeopleHeartIllustration(),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Krąg',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Dodaj osoby, którym chcesz pomagać\ni wspólnie organizuj codzienne zadania.',
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle,
            ),
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.actionCardHeight,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CircleSelectPersonScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1, size: 22),
                label: const Text(
                  'Dodaj osobę, której chcesz pomagać',
                  textAlign: TextAlign.center,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.card,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  textStyle: AppTextStyles.button.copyWith(fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _AskForHelpCard(),
          ],
        ),
      ),
    );
  }
}

class _PeopleHeartIllustration extends StatelessWidget {
  const _PeopleHeartIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
              boxShadow: AppShadows.sm,
            ),
          ),
          const Icon(
            Icons.people_rounded,
            size: 56,
            color: AppColors.primary,
          ),
          Positioned(
            right: 18,
            bottom: 22,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                boxShadow: AppShadows.sm,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                size: 18,
                color: AppColors.magenta,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AskForHelpCard extends StatelessWidget {
  const _AskForHelpCard();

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
                  Icons.volunteer_activism_outlined,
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
                      'Poproś o pomoc dla siebie',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Jeśli potrzebujesz wsparcia,\nmożesz poprosić o nie swój Krąg.',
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

class _DobroEmptyState extends StatelessWidget {
  const _DobroEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
              boxShadow: AppShadows.sm,
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              size: 36,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Dobro',
            textAlign: TextAlign.center,
            style: AppTextStyles.heading,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Już wkrótce znajdziesz tutaj organizacje\ni lokalne inicjatywy, którym możesz pomagać.',
            textAlign: TextAlign.center,
            style: AppTextStyles.subtitle,
          ),
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(
            width: double.infinity,
            height: AppSpacing.actionCardHeight,
            child: ElevatedButton(
              onPressed: null,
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
                textStyle: AppTextStyles.button,
              ),
              child: const Text('Dowiedz się więcej'),
            ),
          ),
        ],
      ),
    );
  }
}
