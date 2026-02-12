import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';

class CalendarSelector extends StatefulWidget {
  final ValueChanged<DateTime>? onDateChanged;

  const CalendarSelector({super.key, this.onDateChanged});

  @override
  State<CalendarSelector> createState() => _CalendarSelectorState();
}

class _CalendarSelectorState extends State<CalendarSelector> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.card,
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final today = DateTime.now();
                    setState(() {
                      _focusedDay =
                          DateTime(today.year, today.month, today.day);
                      _selectedDay = _focusedDay;
                    });
                    widget.onDateChanged?.call(_selectedDay!);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryMedium,
                  ),
                  child: Text(
                    "Aujourd'hui",
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.primaryMedium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          TableCalendar(
            focusedDay: _focusedDay,
            firstDay: DateTime.utc(2010, 1, 1),
            lastDay: DateTime.utc(2035, 12, 31),

            selectedDayPredicate: (day) =>
                isSameDay(_selectedDay, day),

            calendarFormat: CalendarFormat.week,
            availableCalendarFormats: const {
              CalendarFormat.week: "Semaine",
            },

            startingDayOfWeek: StartingDayOfWeek.monday,

            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
              widget.onDateChanged?.call(selected);
            },

            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },

            calendarStyle: CalendarStyle(
              todayDecoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppColors.primaryMedium,
                shape: BoxShape.circle,
              ),
              todayTextStyle: const TextStyle(
                color: AppColors.primaryMedium,
                fontWeight: FontWeight.w600,
              ),
              selectedTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              defaultTextStyle: const TextStyle(
                color: AppColors.textPrimary,
              ),
              weekendTextStyle: const TextStyle(
                color: AppColors.textTertiary,
              ),
              outsideDaysVisible: false,
            ),

            headerStyle: HeaderStyle(
              titleCentered: true,
              formatButtonVisible: false,
              titleTextStyle: AppTextStyles.cardTitle,
              leftChevronIcon: Icon(
                Icons.chevron_left_rounded,
                color: AppColors.primaryMedium,
              ),
              rightChevronIcon: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
