import 'package:flutter/material.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';

class CalendarListDivider extends StatelessWidget {
  const CalendarListDivider({super.key});

  static const double checkboxSize = 20;
  static const double contentInset = checkboxSize + AppSpacing.md;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: contentInset),
      child: Container(
        height: 1,
        color: AppColors.primary.withValues(alpha: 0.09),
      ),
    );
  }
}
