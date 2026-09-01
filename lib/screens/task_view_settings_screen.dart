import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/data/app_settings_store.dart';
import 'package:vamos_app/models/task_view_mode.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_spacing.dart';

/// Choose Home task density: Komfortowy / Kompaktowy.
class TaskViewSettingsScreen extends StatelessWidget {
  const TaskViewSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppSettingsStore store = AppSettingsStore.shared;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Widok zadań',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, _) {
          final TaskViewMode selected = store.taskViewMode;
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Text(
                'Wybierz sposób wyświetlania zadań na ekranie głównym.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.subtitle,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _TaskViewOptionCard(
                title: 'Komfortowy',
                description:
                    'Duże karty, większe odstępy, łatwiejsze klikanie i większa czytelność.',
                selected: selected == TaskViewMode.comfortable,
                onTap: () => store.setTaskViewMode(TaskViewMode.comfortable),
              ),
              const SizedBox(height: AppSpacing.sm),
              _TaskViewOptionCard(
                title: 'Kompaktowy',
                description:
                    'Mniejsze karty, mniejsze odstępy, więcej zadań widocznych jednocześnie.',
                selected: selected == TaskViewMode.compact,
                onTap: () => store.setTaskViewMode(TaskViewMode.compact),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TaskViewOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  const _TaskViewOptionCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor =
        selected ? AppColors.magenta : const Color(0xFFEAEAEA);
    final Color fillColor =
        selected ? AppColors.primaryLight : AppColors.card;

    return Material(
      color: fillColor,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  size: 22,
                  color: selected ? AppColors.magenta : AppColors.subtitle,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.subtitle,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
