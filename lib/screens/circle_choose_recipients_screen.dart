import 'package:flutter/material.dart';
import 'package:vamos_app/models/circle_help_draft.dart';
import 'package:vamos_app/screens/circle_request_summary_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// UI-only recipient picker for a Circle support request.
///
/// No sending, notifications, or Circle logic yet.
class CircleChooseRecipientsScreen extends StatelessWidget {
  final CircleHelpDraft? draft;

  const CircleChooseRecipientsScreen({
    super.key,
    this.draft,
  });

  static const double _backButtonSize = 46;

  static const List<_RecipientOption> _options = <_RecipientOption>[
    _RecipientOption(
      icon: Icons.family_restroom_outlined,
      title: 'Rodzina',
      subtitle: 'Wyślij prośbę do wszystkich członków rodziny.',
    ),
    _RecipientOption(
      icon: Icons.groups_outlined,
      title: 'Przyjaciele',
      subtitle: 'Wyślij prośbę do grupy znajomych.',
    ),
    _RecipientOption(
      icon: Icons.person_outline,
      title: 'Wybierz osoby',
      subtitle: 'Sam zdecyduj,\nkto otrzyma tę prośbę.',
    ),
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
                'Do kogo wysłać prośbę?',
                style: AppTextStyles.title.copyWith(fontSize: 26),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Wybierz osoby lub grupę,\nktóra może pomóc.',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Expanded(
                child: ListView.separated(
                  itemCount: _options.length,
                  separatorBuilder: (context, index) => const SizedBox(
                    height: AppSpacing.md,
                  ),
                  itemBuilder: (context, index) {
                    final CircleHelpDraft? activeDraft = draft;
                    return _RecipientOptionCard(
                      option: _options[index],
                      onSelected: activeDraft == null
                          ? null
                          : () {
                              activeDraft.destinationLabel =
                                  _options[index].title;
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => CircleRequestSummaryScreen(
                                    draft: activeDraft,
                                  ),
                                ),
                              );
                            },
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

class _RecipientOption {
  final IconData icon;
  final String title;
  final String subtitle;

  const _RecipientOption({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

class _RecipientOptionCard extends StatefulWidget {
  final _RecipientOption option;
  final VoidCallback? onSelected;

  const _RecipientOptionCard({
    required this.option,
    this.onSelected,
  });

  @override
  State<_RecipientOptionCard> createState() => _RecipientOptionCardState();
}

class _RecipientOptionCardState extends State<_RecipientOptionCard> {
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
    final _RecipientOption option = widget.option;

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onSelected,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: _pressDuration,
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: _pressDuration,
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: _pressed ? AppColors.primary : AppColors.border,
              width: _pressed ? 1.5 : 1,
            ),
            boxShadow: _pressed ? AppShadows.elevated : AppShadows.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Icon(
                  option.icon,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      option.subtitle,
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
