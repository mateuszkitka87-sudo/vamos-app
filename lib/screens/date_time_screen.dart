import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/utils/task_option_pickers.dart';
import 'package:vamos_app/widgets/calendar/calendar_view_drag_handle.dart';
import 'package:vamos_app/widgets/calendar/vamos_calendar.dart';

class DateTimeScreen extends StatefulWidget {
  final DateTime? initialDay;
  final TimeOfDay? initialTime;
  final int? initialReminderValue;
  final String? initialReminderUnit;
  final String? initialRepeatType;
  final int? initialRepeatCount;

  const DateTimeScreen({
    super.key,
    this.initialDay,
    this.initialTime,
    this.initialReminderValue,
    this.initialReminderUnit,
    this.initialRepeatType,
    this.initialRepeatCount,
  });

  @override
  State<DateTimeScreen> createState() => _DateTimeScreenState();
}

class _DateTimeScreenState extends State<DateTimeScreen> {
  TimeOfDay? selectedTime;
  late DateTime selectedDay;
  late DateTime focusedDay;
  CalendarFormat calendarFormat = CalendarFormat.month;
  late int reminderValue;
  late String reminderUnit;
  late String repeatType;
  late int repeatCount;

  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _border = Color(0xFFD7C8FF);
  static const Color _dark = Color(0xFF1F1F1F);
  static const Color _gray = Color(0xFF9A9A9A);

  bool get _isWeekMode => calendarFormat == CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    selectedDay = widget.initialDay ?? DateTime.now();
    focusedDay = widget.initialDay ?? DateTime.now();
    selectedTime = widget.initialTime;
    reminderValue = widget.initialReminderValue ?? 15;
    reminderUnit = widget.initialReminderUnit ?? 'Min';
    repeatType = widget.initialRepeatType ?? 'Brak';
    repeatCount = widget.initialRepeatCount ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      VamosCalendar.picker(
                        calendarFormat: calendarFormat,
                        selectedDate: selectedDay,
                        focusedDay: focusedDay,
                        onDaySelected: (selected, focused) {
                          setState(() {
                            selectedDay = selected;
                            focusedDay = focused;
                          });
                        },
                        onPageChanged: (focused) {
                          setState(() {
                            focusedDay = focused;
                          });
                        },
                      ),
                      CalendarViewDragHandle(
                        isWeekMode: _isWeekMode,
                        onFormatChanged: (format) {
                          setState(() {
                            calendarFormat = format;
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _buildTimeRow(),
                      const SizedBox(height: AppSpacing.md),
                      _buildReminderRow(),
                      const SizedBox(height: AppSpacing.md),
                      _buildRepeatRow(),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildBottomActions(),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeRow() {
    return GestureDetector(
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: selectedTime ?? TimeOfDay.now(),
        );
        if (picked != null) {
          setState(() {
            selectedTime = picked;
          });
        }
      },
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border, width: 1.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: _purple),
                  const SizedBox(width: 12),
                  Text(
                    selectedTime == null
                        ? 'Ustaw godzinę'
                        : selectedTime!.format(context),
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.chevron_right, color: _purple),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderRow() {
    return GestureDetector(
      onTap: _showReminderDialog,
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border, width: 1.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  const Icon(Icons.notifications_none, color: _purple),
                  const SizedBox(width: 12),
                  Text(
                    'Przypomnienie',
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$reminderValue $reminderUnit',
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right, color: _purple),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepeatRow() {
    return GestureDetector(
      onTap: _showRepeatDialog,
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border, width: 1.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  const Icon(Icons.repeat, color: _purple),
                  const SizedBox(width: 12),
                  Text(
                    'Powtarzanie',
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    repeatType,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: repeatType == 'Brak' ? _gray : Colors.black,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right, color: _purple),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Row(
      children: <Widget>[
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 58,
              decoration: BoxDecoration(
                color: _dark,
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
                DateTimeSelection(
                  selectedDay: selectedDay,
                  selectedTime: selectedTime,
                  reminderValue: reminderValue,
                  reminderUnit: reminderUnit,
                  repeatType: repeatType,
                  repeatCount: repeatCount,
                ),
              );
            },
            child: Container(
              height: 58,
              decoration: BoxDecoration(
                color: _purple,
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
    );
  }

  Future<void> _showReminderDialog() async {
    final ReminderSelection? result = await showReminderDialog(
      context: context,
      reminderValue: reminderValue,
      reminderUnit: reminderUnit,
    );

    if (result != null) {
      setState(() {
        reminderValue = result.value;
        reminderUnit = result.unit;
      });
    }
  }

  Future<void> _showRepeatDialog() async {
    final RepeatSelection? result = await showRepeatDialog(
      context: context,
      selectedDay: selectedDay,
      selectedTime: selectedTime,
      repeatType: repeatType,
      repeatCount: repeatCount,
    );

    if (result != null) {
      setState(() {
        repeatType = result.type;
        repeatCount = result.count;
      });
    }
  }
}
