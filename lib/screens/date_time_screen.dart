import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class DateTimeScreen extends StatefulWidget {
  const DateTimeScreen({super.key});

  @override
  State<DateTimeScreen> createState() => _DateTimeScreenState();
}

class _DateTimeScreenState extends State<DateTimeScreen> {
  TimeOfDay? selectedTime;
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();
  CalendarFormat calendarFormat = CalendarFormat.month;
  int reminderValue = 15;
  String reminderUnit = 'Min';
  String repeatType = 'Brak';
  int repeatCount = 1;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,

                        padding: const EdgeInsets.all(16),

                        decoration: BoxDecoration(
                          color: Colors.white,

                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: TableCalendar(
                          locale: 'pl_PL',
                          startingDayOfWeek: StartingDayOfWeek.monday,
                          headerStyle: HeaderStyle(
                            formatButtonVisible: false,

                            titleCentered: false,

                            leftChevronVisible: true,
                            rightChevronVisible: true,

                            titleTextStyle: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),

                          daysOfWeekStyle: DaysOfWeekStyle(
                            weekdayStyle: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),

                            weekendStyle: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8B5CF6),
                            ),
                          ),
                          calendarStyle: CalendarStyle(
                            defaultTextStyle: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),

                            weekendTextStyle: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF8B5CF6),
                            ),

                            selectedDecoration: const BoxDecoration(
                              color: Color(0xFF8B5CF6),
                              shape: BoxShape.circle,
                            ),

                            todayDecoration: const BoxDecoration(
                              color: Color(0x338B5CF6),
                              shape: BoxShape.circle,
                            ),
                          ),
                          calendarFormat: calendarFormat,

                          onFormatChanged: (format) {
                            setState(() {
                              calendarFormat = format;
                            });
                          },

                          availableGestures: AvailableGestures.all,

                          pageAnimationEnabled: true,

                          pageAnimationDuration: const Duration(
                            milliseconds: 250,
                          ),
                          firstDay: DateTime.utc(2020, 1, 1),

                          lastDay: DateTime.utc(2035, 12, 31),

                          focusedDay: focusedDay,

                          selectedDayPredicate: (day) {
                            return isSameDay(selectedDay, day);
                          },

                          onDaySelected: (selected, focused) {
                            setState(() {
                              selectedDay = selected;
                              focusedDay = focused;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 6),

                      GestureDetector(
                        onTap: () {
                          setState(() {
                            calendarFormat =
                                calendarFormat == CalendarFormat.month
                                ? CalendarFormat.week
                                : CalendarFormat.month;
                          });
                        },

                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                calendarFormat == CalendarFormat.month
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,

                                size: 28,
                                color: const Color(0xFF9A9A9A),
                              ),

                              Text(
                                calendarFormat == CalendarFormat.month
                                    ? 'Pokaż tydzień'
                                    : 'Pokaż miesiąc',

                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF9A9A9A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      GestureDetector(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,

                            initialTime: TimeOfDay.now(),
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

                            border: Border.all(color: const Color(0xFFD7C8FF)),

                            borderRadius: BorderRadius.circular(14),
                          ),

                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Row(
                                children: [
                                  const SizedBox(width: 16),

                                  const Icon(
                                    Icons.access_time,
                                    color: Color(0xFF8B5CF6),
                                  ),

                                  const SizedBox(width: 12),

                                  Text(
                                    selectedTime == null
                                        ? 'Ustaw godzinę'
                                        : selectedTime!.format(context),

                                    style: GoogleFonts.poppins(fontSize: 18),
                                  ),
                                ],
                              ),

                              const Padding(
                                padding: EdgeInsets.only(right: 16),

                                child: Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF8B5CF6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      GestureDetector(
                        onTap: () {
                          _showReminderDialog();
                        },

                        child: Container(
                          height: 62,

							decoration: BoxDecoration(
							  color: Colors.white,

							  border: Border.all(
								color: const Color(0xFFD7C8FF),
								width: 1.2,
							  ),

							  borderRadius: BorderRadius.circular(14),
							),

                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 16),

                                child: Row(
                                  children: [
                                    const Icon(
									  Icons.notifications_none,
									  color: Color(0xFF8B5CF6),
									),

                                    const SizedBox(width: 12),

                                    Text(
                                      'Przypomnienie',

                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                      ),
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

                                    const Icon(
                                      Icons.chevron_right,
                                      color: Color(0xFF8B5CF6),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

GestureDetector(
  onTap: () {
    _showRepeatDialog();
  },

  child: Container(
    height: 62,

    decoration: BoxDecoration(
      color: Colors.white,

      border: Border.all(
        color: const Color(0xFFD7C8FF),
        width: 1.2,
      ),

      borderRadius: BorderRadius.circular(14),
    ),

    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,

      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16),

          child: Row(
            children: [
              const Icon(
                Icons.repeat,
                color: Color(0xFF8B5CF6),
              ),

              const SizedBox(width: 12),

              Text(
                'Powtarzanie',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                ),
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
					color: repeatType == 'Brak'
						? const Color(0xFF9A9A9A)
						: Colors.black,
				  ),
				),

              const SizedBox(width: 6),

              const Icon(
                Icons.chevron_right,
                color: Color(0xFF8B5CF6),
              ),
            ],
          ),
        ),
      ],
    ),
  ),
),

              Row(
                children: [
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
                        Navigator.pop(context);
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

              const SizedBox(height: 20),
			],
          ),
        ),
      ),
    ),
  ),
);
  }

  void _showReminderDialog() {
    showDialog(
      context: context,
      builder: (context) {
        int tempValue = reminderValue;
        String tempUnit = reminderUnit;

        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                        value: tempValue,
                        items: [5, 10, 15, 30, 60]
                            .map(
                              (e) => DropdownMenuItem<int>(
                                value: e,
                                child: Text('$e'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            tempValue = value!;
                          });
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: tempUnit,
                        items: ['Min', 'Godz.', 'Dni']
                            .map(
                              (e) => DropdownMenuItem<String>(
                                value: e,
                                child: Text(e),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            tempUnit = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Anuluj'),
                ),

                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      reminderValue = tempValue;
                      reminderUnit = tempUnit;
                    });

                    Navigator.pop(context);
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
void _showRepeatDialog() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.72,

        decoration: const BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.vertical(
            top: Radius.circular(32),
          ),
        ),

        child: const Center(
          child: Text(
            'Repeat',
          ),
        ),
      );
    },
  );
}
}
