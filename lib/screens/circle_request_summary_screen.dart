import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vamos_app/data/help_request_store.dart';
import 'package:vamos_app/models/circle_help_draft.dart';
import 'package:vamos_app/screens/circle_assign_person_screen.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';
import 'package:vamos_app/utils/task_due_date_label.dart';
import 'package:vamos_app/widgets/circle/circle_person_avatar.dart';

/// Final review before sending a Circle support request.
class CircleRequestSummaryScreen extends StatefulWidget {
  final CircleHelpDraft draft;

  const CircleRequestSummaryScreen({
    super.key,
    required this.draft,
  });

  @override
  State<CircleRequestSummaryScreen> createState() =>
      _CircleRequestSummaryScreenState();
}

class _CircleRequestSummaryScreenState
    extends State<CircleRequestSummaryScreen> {
  static const double _backButtonSize = 46;

  CircleHelpDraft get draft => widget.draft;

  String _formatTime(TimeOfDay time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String? _whenLabel() {
    if (!draft.hasWhen) {
      return null;
    }
    final List<String> parts = <String>[];
    if (draft.date != null) {
      parts.add(
        TaskDueDateLabel.forDate(draft.date)?.text ??
            DateFormat('dd.MM.yyyy').format(draft.date!),
      );
    }
    if (draft.time != null) {
      parts.add(_formatTime(draft.time!));
    }
    if (parts.isEmpty) {
      return null;
    }
    return parts.join(' • ');
  }

  Future<void> _changePerson() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CircleAssignPersonScreen(
          draft: draft,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _send() {
    final String personName = draft.personName ?? '';
    final CircleAnimalKind animal =
        draft.personAnimal ?? CircleAnimalKind.rabbit;
    HelpRequestStore.shared.addPending(
      HelpRequest(
        id: 'pending_${DateTime.now().microsecondsSinceEpoch}',
        title: draft.displayTitle,
        personId: draft.personId ?? 'person_${personName.toLowerCase()}',
        forPerson: personName,
        displayName: draft.personDisplayName ?? personName,
        animal: animal.name,
        groupLabel: draft.destinationLabel ?? 'Rodzina',
        dueDate: draft.combinedDueDate,
        circlePresetKind: draft.kind.name,
        subtasks: List<String>.from(draft.subtasks),
        status: HelpRequestStatus.pending,
      ),
    );
    int pops = 0;
    Navigator.of(context).popUntil((Route<dynamic> route) => pops++ >= 2);
  }

  @override
  Widget build(BuildContext context) {
    final CircleTaskFields fields = draft.fields;
    final String? when = _whenLabel();
    final List<String> details = <String>[];
    if (fields.fromPlace && draft.fromPlace.trim().isNotEmpty) {
      details.add('Skąd: ${draft.fromPlace.trim()}');
    }
    if (fields.toPlace && draft.toPlace.trim().isNotEmpty) {
      details.add('Dokąd: ${draft.toPlace.trim()}');
    }
    if (fields.place && draft.place.trim().isNotEmpty) {
      details.add(draft.place.trim());
    }
    if (fields.duration && (draft.durationLabel ?? '').isNotEmpty) {
      details.add(draft.durationLabel!);
    }
    if (fields.extraInfo && draft.extraInfo.trim().isNotEmpty) {
      details.add(draft.extraInfo.trim());
    }
    if (fields.note && draft.note.trim().isNotEmpty) {
      details.add(draft.note.trim());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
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
                    Text('Podsumowanie', style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Sprawdź prośbę przed wysłaniem.',
                      style: AppTextStyles.subtitle,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppShadows.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pomoc dla',
                            style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              if (draft.personAnimal != null &&
                                  draft.personName != null)
                                CirclePersonAvatar(
                                  personName: draft.personName!,
                                  animal: draft.personAnimal!,
                                  size: 40,
                                  enableHero: false,
                                ),
                              if (draft.personAnimal != null)
                                const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  draft.personName ?? '',
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: _changePerson,
                                child: Text(
                                  'Zmień',
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            draft.displayTitle,
                            style: AppTextStyles.heading.copyWith(fontSize: 20),
                          ),
                          if ((draft.destinationLabel ?? '').isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Krąg',
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              draft.destinationLabel!,
                              style: AppTextStyles.subtitle,
                            ),
                          ],
                          if (when != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Termin',
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              when,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                          if (details.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.md),
                            for (final String line in details)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.xs,
                                ),
                                child: Text(line, style: AppTextStyles.body),
                              ),
                          ],
                        ],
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
                  onPressed: _send,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.card,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                    textStyle: AppTextStyles.button.copyWith(fontSize: 16),
                  ),
                  child: const Text('Wyślij prośbę'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
