import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/widgets/calendar/calendar_indicator_colors.dart';

class CalendarEventCard extends StatelessWidget {
  final String title;
  final String time;
  final String location;
  final VoidCallback? onMenuTap;

  const CalendarEventCard({
    super.key,
    required this.title,
    required this.time,
    required this.location,
    this.onMenuTap,
  });

  static final Color _background =
      CalendarIndicatorColors.nearbyBlue.withValues(alpha: 0.07);
  static final Color _border =
      CalendarIndicatorColors.nearbyBlue.withValues(alpha: 0.18);
  static final Color _accent =
      CalendarIndicatorColors.nearbyBlue.withValues(alpha: 0.85);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: _border),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: CalendarIndicatorColors.nearbyBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.event_outlined,
              size: 18,
              color: _accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                _metaRow(Icons.access_time, time),
                const SizedBox(height: 2),
                _metaRow(Icons.location_on_outlined, location),
              ],
            ),
          ),
          _CardMenuButton(
            color: _accent,
            onTap: onMenuTap,
          ),
        ],
      ),
    );
  }

  Widget _metaRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 13,
          color: _accent.withValues(alpha: 0.75),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.3,
              color: _accent.withValues(alpha: 0.72),
            ),
          ),
        ),
      ],
    );
  }
}

class _CardMenuButton extends StatelessWidget {
  final Color color;
  final VoidCallback? onTap;

  const _CardMenuButton({
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        splashColor: color.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            Icons.more_horiz,
            size: 20,
            color: color.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}
