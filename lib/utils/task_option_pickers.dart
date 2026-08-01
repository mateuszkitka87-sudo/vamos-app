import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

class ReminderSelection {
  final int value;
  final String unit;

  const ReminderSelection({
    required this.value,
    required this.unit,
  });

  String get label => '$value $unit';
}

class RepeatSelection {
  final String type;
  final int count;

  const RepeatSelection({
    required this.type,
    required this.count,
  });
}

class DateTimeSelection {
  final DateTime selectedDay;
  final TimeOfDay? selectedTime;
  final int reminderValue;
  final String reminderUnit;
  final String repeatType;
  final int repeatCount;

  const DateTimeSelection({
    required this.selectedDay,
    required this.selectedTime,
    required this.reminderValue,
    required this.reminderUnit,
    required this.repeatType,
    required this.repeatCount,
  });

  String get dateLabel => DateFormat('dd/MM/yyyy').format(selectedDay);

  String get timeLabel {
    if (selectedTime == null) {
      return '—';
    }
    final hour = selectedTime!.hour.toString().padLeft(2, '0');
    final minute = selectedTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get reminderLabel => '$reminderValue $reminderUnit';
}

Future<DateTime?> showCalendarDatePicker({
  required BuildContext context,
  required DateTime initialDay,
}) {
  DateTime selectedDay = initialDay;
  DateTime focusedDay = initialDay;
  CalendarFormat calendarFormat = CalendarFormat.month;

  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              AppSpacing.md,
              AppSpacing.xxl,
              AppSpacing.xxl,
            ),
            decoration: const BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.bottomSheet),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Wybierz datę',
                      style: AppTextStyles.heading,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TableCalendar(
                    locale: 'pl_PL',
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    headerStyle: HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: false,
                      titleTextStyle: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    daysOfWeekStyle: DaysOfWeekStyle(
                      weekdayStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.subtitle,
                      ),
                      weekendStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    calendarStyle: CalendarStyle(
                      defaultTextStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      weekendTextStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      todayDecoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                    ),
                    calendarFormat: calendarFormat,
                    availableGestures: AvailableGestures.all,
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2035, 12, 31),
                    focusedDay: focusedDay,
                    selectedDayPredicate: (day) => isSameDay(selectedDay, day),
                    onDaySelected: (selected, focused) {
                      setSheetState(() {
                        selectedDay = selected;
                        focusedDay = focused;
                      });
                    },
                    onFormatChanged: (format) {
                      setSheetState(() {
                        calendarFormat = format;
                      });
                    },
                    onPageChanged: (focused) {
                      focusedDay = focused;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  GestureDetector(
                    onTap: () {
                      setSheetState(() {
                        calendarFormat =
                            calendarFormat == CalendarFormat.month
                                ? CalendarFormat.week
                                : CalendarFormat.month;
                      });
                    },
                    child: Text(
                      calendarFormat == CalendarFormat.month
                          ? 'Pokaż tydzień'
                          : 'Pokaż miesiąc',
                      style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: AppSpacing.actionCardHeight,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.text,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.button,
                                ),
                              ),
                            ),
                            child: const Text('Anuluj'),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: SizedBox(
                          height: AppSpacing.actionCardHeight,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(sheetContext, selectedDay);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.card,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.button,
                                ),
                              ),
                            ),
                            child: const Text('Gotowe'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<ReminderSelection?> showReminderDialog({
  required BuildContext context,
  int reminderValue = 15,
  String reminderUnit = 'Min',
}) {
  return showDialog<ReminderSelection>(
    context: context,
    builder: (BuildContext dialogContext) {
      int tempValue = reminderValue;
      String tempUnit = reminderUnit;

      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: Text(
              'Przypomnienie',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SizedBox(
              width: 340,
              height: 120,
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      key: ValueKey<int>(tempValue),
                      initialValue: tempValue,
                      items: <int>[5, 10, 15, 30, 60]
                          .map(
                            (int value) => DropdownMenuItem<int>(
                              value: value,
                              child: Text('$value'),
                            ),
                          )
                          .toList(),
                      onChanged: (int? value) {
                        if (value != null) {
                          setDialogState(() {
                            tempValue = value;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey<String>(tempUnit),
                      initialValue: tempUnit,
                      items: <String>['Min', 'Godz.', 'Dni']
                          .map(
                            (String value) => DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setDialogState(() {
                            tempUnit = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Anuluj'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    ReminderSelection(value: tempValue, unit: tempUnit),
                  );
                },
                child: const Text('Gotowe'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<RepeatSelection?> showRepeatDialog({
  required BuildContext context,
  required DateTime selectedDay,
  TimeOfDay? selectedTime,
  String repeatType = 'Brak',
  int repeatCount = 1,
}) {
  final DateTime repeatDateTime = DateTime(
    selectedDay.year,
    selectedDay.month,
    selectedDay.day,
    selectedTime?.hour ?? 12,
    selectedTime?.minute ?? 0,
  );
  final String formattedDate =
      DateFormat('d MMMM yyyy', 'pl_PL').format(repeatDateTime);
  final String formattedTime = DateFormat('HH:mm').format(repeatDateTime);

  return showModalBottomSheet<RepeatSelection>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      String tempRepeatType =
          repeatType == 'Brak' ? 'Codziennie' : repeatType;
      int tempRepeatCount = repeatCount;
      const List<String> repeatOptions = <String>[
        'Codziennie',
        'Co tydzień',
        'Co miesiąc',
        'Co rok',
      ];

      String repeatUnitFor(String type) {
        switch (type) {
          case 'Codziennie':
            return 'dni';
          case 'Co tydzień':
            return 'tygodnie';
          case 'Co miesiąc':
            return 'miesiące';
          case 'Co rok':
            return 'lata';
          default:
            return 'dni';
        }
      }

      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.72,
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9D9D9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Column(
                    children: <Widget>[
                      Text(
                        formattedDate,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formattedTime,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF8E8E93),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE5E5E5),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: repeatOptions.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 2.1,
                          ),
                          itemBuilder: (BuildContext context, int index) {
                            final String label = repeatOptions[index];
                            final bool isSelected = tempRepeatType == label;

                            return GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  tempRepeatType = label;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF8B5CF6)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF8B5CF6)
                                        : const Color(0xFFD7C8FF),
                                    width: 1.2,
                                  ),
                                  boxShadow: isSelected
                                      ? <BoxShadow>[
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.08,
                                            ),
                                            blurRadius: 16,
                                            offset: const Offset(0, 8),
                                          ),
                                        ]
                                      : const <BoxShadow>[],
                                ),
                                child: Center(
                                  child: Text(
                                    label,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF1F1F1F),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Powtarzaj przez',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1F1F1F),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Container(
                            height: 64,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFE7E7E7),
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    if (tempRepeatCount > 1) {
                                      setModalState(() {
                                        tempRepeatCount -= 1;
                                      });
                                    }
                                  },
                                  child: const SizedBox(
                                    width: 52,
                                    height: double.infinity,
                                    child: Icon(
                                      Icons.remove,
                                      color: Color(0xFF1F1F1F),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      '$tempRepeatCount',
                                      style: GoogleFonts.poppins(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1F1F1F),
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    setModalState(() {
                                      tempRepeatCount += 1;
                                    });
                                  },
                                  child: const SizedBox(
                                    width: 52,
                                    height: double.infinity,
                                    child: Icon(
                                      Icons.add,
                                      color: Color(0xFF1F1F1F),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            },
                            child: Text(
                              repeatUnitFor(tempRepeatType),
                              key: ValueKey<String>(
                                repeatUnitFor(tempRepeatType),
                              ),
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF7A7A7A),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F1F1F),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              'Anuluj',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(
                            context,
                            RepeatSelection(
                              type: tempRepeatType,
                              count: tempRepeatCount,
                            ),
                          );
                        },
                        child: Container(
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B5CF6),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              'Gotowe',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<void> showAttachmentPickerSheet({
  required BuildContext context,
  required void Function(TaskAttachment attachment) onAttachmentSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.md,
          AppSpacing.xxl,
          AppSpacing.xxxl,
        ),
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.bottomSheet),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Dodaj załącznik',
              style: AppTextStyles.heading,
            ),
            const SizedBox(height: AppSpacing.lg),
            _attachmentPickerOption(
              icon: Icons.camera_alt_outlined,
              label: 'Zrób zdjęcie',
              onTap: () async {
                Navigator.pop(sheetContext);
                final XFile? photo = await ImagePicker().pickImage(
                  source: ImageSource.camera,
                );
                if (photo != null) {
                  onAttachmentSelected(
                    TaskAttachment(
                      name: photo.name,
                      path: photo.path,
                      isImage: true,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _attachmentPickerOption(
              icon: Icons.photo_library_outlined,
              label: 'Wybierz z galerii',
              onTap: () async {
                Navigator.pop(sheetContext);
                final XFile? image = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                );
                if (image != null) {
                  onAttachmentSelected(
                    TaskAttachment(
                      name: image.name,
                      path: image.path,
                      isImage: true,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _attachmentPickerOption(
              icon: Icons.description_outlined,
              label: 'Wybierz dokument',
              onTap: () async {
                Navigator.pop(sheetContext);
                final FilePickerResult? result =
                    await FilePicker.platform.pickFiles();
                if (result != null && result.files.isNotEmpty) {
                  final PlatformFile file = result.files.first;
                  if (file.path != null) {
                    onAttachmentSelected(
                      TaskAttachment(
                        name: file.name,
                        path: file.path!,
                        isImage: false,
                      ),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.actionCardHeight,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.text,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  textStyle: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Anuluj'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _attachmentPickerOption({
  required IconData icon,
  required String label,
  required VoidCallback onTap,
}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: AppShadows.sm,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.subtitle,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<String?> showPersonPicker({
  required BuildContext context,
  String? selectedPerson,
}) {
  const List<String> people = <String>[
    'Anna',
    'Piotr',
    'Marta',
    'Tomasz',
  ];

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.md,
          AppSpacing.xxl,
          AppSpacing.xxxl,
        ),
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.bottomSheet),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Dodaj osobę',
              style: AppTextStyles.heading,
            ),
            const SizedBox(height: AppSpacing.lg),
            ...people.map((person) {
              final bool isSelected = selectedPerson == person;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.pop(sheetContext, person),
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryLight
                            : AppColors.card,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        boxShadow: AppShadows.sm,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.lg,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                person,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.actionCardHeight,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(sheetContext),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.text,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  textStyle: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Anuluj'),
              ),
            ),
          ],
        ),
      );
    },
  );
}
