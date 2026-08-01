import 'package:flutter/material.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// Single source of truth for Vamos Calendar visual tokens.
abstract final class VamosCalendarTheme {
  // Layout
  static const double tileRadius = 12;
  static const double tileBorderWidth = 1;
  static const double tilePadding = 2;
  static const double cellMargin = 4;
  static const EdgeInsets cellMarginInsets = EdgeInsets.all(cellMargin);
  static const double rowHeight = 58;
  static const double daysOfWeekHeight = 30;

  // Header & grid rhythm (shared by Home and Add Task)
  static const EdgeInsets headerPadding =
      EdgeInsets.fromLTRB(0, 8, 0, 10);
  static const EdgeInsets tablePadding = EdgeInsets.only(top: 6);

  // Icons
  static const double cornerIconSize = 12;
  static const double dualIconGap = 3;
  static const double cornerIconInset = 4;
  static const double inactiveIconOpacity = 0.85;

  // Task dots
  static const double taskDotSize = 5;
  static const double dotOverlap = 0.20;
  static const double taskDotsBottom = 6;
  static const double plusIndicatorWidth = 6;
  static const double plusFontSize = 10;
  static const Color upcomingDotColor = Color(0xFFB0B0B0);

  // Colors
  static final Color tileBorder =
      AppColors.subtitle.withValues(alpha: 0.18);

  static final Color weekendBackground =
      AppColors.primary.withValues(alpha: 0.10);

  static const Color selectedColor = AppColors.primary;
  static const Color tileBackground = Colors.white;

  // Typography
  static TextStyle get dayNumberStyle => AppTextStyles.body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1,
      );

  static TextStyle get headerTitleStyle => AppTextStyles.heading.copyWith(
        fontSize: 18,
        color: AppColors.text,
      );

  static TextStyle get weekdayLabelStyle => AppTextStyles.subtitle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.subtitle,
      );

  static TextStyle get weekendLabelStyle => AppTextStyles.subtitle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      );

  // Animations
  static const Duration selectDuration = Duration(milliseconds: 180);
  static const Duration filterRevealDuration = Duration(milliseconds: 180);
  static const Duration pageAnimationDuration = Duration(milliseconds: 280);
  static const Duration sizeAnimationDuration = Duration(milliseconds: 250);

  static const Curve selectCurve = Curves.easeOutCubic;
  static const Curve pageAnimationCurve = Curves.easeOutCubic;
  static const Curve sizeAnimationCurve = Curves.easeOutCubic;

  static const double selectScaleBegin = 0.94;
  static const double selectScaleEnd = 1.0;
  static const double filterScaleBegin = 0.90;
  static const double filterScaleEnd = 1.0;
  static const double filterRevealOffsetY = 3;

  // Filter reveal timing
  static const int filterDelayMinMs = 20;
  static const int filterDelayRangeMs = 31;
}
