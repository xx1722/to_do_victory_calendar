import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../providers/calendar_provider.dart';
import '../../../providers/goal_provider.dart';
import '../../../models/victory_record.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';

class VictoryCalendarWidget extends StatefulWidget {
  const VictoryCalendarWidget({super.key});

  @override
  State<VictoryCalendarWidget> createState() => _VictoryCalendarWidgetState();
}

class _VictoryCalendarWidgetState extends State<VictoryCalendarWidget> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Consumer2<CalendarProvider, GoalProvider>(
      builder: (context, calendarProvider, goalProvider, child) {
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // 캘린더 헤더
                _buildCalendarHeader(calendarProvider),
                
                const SizedBox(height: 16),
                
                // 캘린더
                TableCalendar<VictoryRecord>(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  eventLoader: (day) {
                    final record = calendarProvider.getRecordForDate(day);
                    return record != null ? [record] : [];
                  },
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  selectedDayPredicate: (day) {
                    return isSameDay(calendarProvider.selectedDate, day);
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                    calendarProvider.selectDate(selectedDay);
                    // 선택한 날짜의 목표를 GoalProvider에 로드
                    goalProvider.loadGoalsForDate(selectedDay);
                  },
                  onFormatChanged: (format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                    calendarProvider.changeMonth(focusedDay);
                  },
                  calendarStyle: _buildCalendarStyle(),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    leftChevronVisible: true,
                    rightChevronVisible: true,
                  ),
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, day, events) {
                      return _buildDayMarker(calendarProvider, day);
                    },
                    todayBuilder: (context, day, focusedDay) {
                      return _buildTodayCell(calendarProvider, day);
                    },
                    selectedBuilder: (context, day, focusedDay) {
                      return _buildSelectedCell(calendarProvider, day);
                    },
                    defaultBuilder: (context, day, focusedDay) {
                      return _buildDefaultCell(calendarProvider, day);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCalendarHeader(CalendarProvider calendarProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppStrings.calendarTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1);
                });
                calendarProvider.changeMonth(_focusedDay);
              },
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              calendarProvider.yearAndMonth,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1);
                });
                calendarProvider.changeMonth(_focusedDay);
              },
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }

  CalendarStyle _buildCalendarStyle() {
    return CalendarStyle(
      outsideDaysVisible: false,
      weekendTextStyle: TextStyle(
        color: AppColors.calendarWeekend,
      ),
      holidayTextStyle: TextStyle(
        color: AppColors.calendarWeekend,
      ),
      defaultTextStyle: const TextStyle(
        color: AppColors.black,
      ),
      selectedTextStyle: const TextStyle(
        color: AppColors.white,
        fontWeight: FontWeight.bold,
      ),
      todayTextStyle: const TextStyle(
        color: AppColors.white,
        fontWeight: FontWeight.bold,
      ),
      markerDecoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      markersMaxCount: 1,
    );
  }

  Widget _buildDayMarker(CalendarProvider calendarProvider, DateTime day) {
    final victoryIcon = calendarProvider.getVictoryIconForDate(day);
    
    if (victoryIcon.isEmpty) return const SizedBox();
    
    return Positioned(
      bottom: 2,
      right: 2,
      child: Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            victoryIcon,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayCell(CalendarProvider calendarProvider, DateTime day) {
    final victoryStatus = calendarProvider.getVictoryStatusForDate(day);
    
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _getStatusColor(victoryStatus),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.calendarToday,
          width: 2,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (victoryStatus != VictoryStatus.none)
              Text(
                calendarProvider.getVictoryIconForDate(day),
                style: const TextStyle(fontSize: 8),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedCell(CalendarProvider calendarProvider, DateTime day) {
    final victoryStatus = calendarProvider.getVictoryStatusForDate(day);
    
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _getStatusColor(victoryStatus),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.calendarSelected,
          width: 2,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (victoryStatus != VictoryStatus.none)
              Text(
                calendarProvider.getVictoryIconForDate(day),
                style: const TextStyle(fontSize: 8),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultCell(CalendarProvider calendarProvider, DateTime day) {
    final victoryStatus = calendarProvider.getVictoryStatusForDate(day);
    
    if (victoryStatus == VictoryStatus.none) {
      return Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: _isWeekend(day) 
              ? AppColors.calendarWeekend 
              : AppColors.black,
          ),
        ),
      );
    }
    
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _getStatusColor(victoryStatus),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              calendarProvider.getVictoryIconForDate(day),
              style: const TextStyle(fontSize: 8),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(VictoryStatus status) {
    switch (status) {
      case VictoryStatus.full:
        return AppColors.victoryGold;
      case VictoryStatus.partial:
        return AppColors.primary;
      case VictoryStatus.none:
        return AppColors.lightGrey;
    }
  }

  bool _isWeekend(DateTime day) {
    return day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
  }
}
