import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../data/models/academic_event.dart';
import '../../../data/models/lecture_instance.dart';

class MonthlyCalendarGrid extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final List<int> regularWorkingDays;
  final Map<String, List<LectureInstance>> lecturesByDate;
  final Set<String> holidayDates;
  final List<AcademicEvent> events;
  final ValueChanged<DateTime> onSelectDate;

  const MonthlyCalendarGrid({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.regularWorkingDays,
    required this.lecturesByDate,
    required this.holidayDates,
    required this.events,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1;
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final today = AppDateUtils.dateOnly(DateTime.now());
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                  .asMap()
                  .entries
                  .map((entry) {
                final isWeekend = entry.key >= 5;
                return Expanded(
                  child: Center(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isWeekend
                            ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 2),
          Column(
            children: List.generate(rowCount, (row) {
              return Row(
                children: List.generate(7, (col) {
                  final idx = row * 7 + col;
                  final dayNum = idx - leadingBlanks + 1;
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 54));
                  }
                  final date =
                      DateTime(focusedMonth.year, focusedMonth.month, dayNum);
                  final iso = AppDateUtils.toIsoDate(date);
                  final isSelected = AppDateUtils.isSameDay(date, selectedDate);
                  final isToday = AppDateUtils.isSameDay(date, today);
                  final isRestDay = !regularWorkingDays.contains(date.weekday);
                  final isHoliday = holidayDates.contains(iso);
                  final dayEvents = events
                      .where((e) =>
                          iso.compareTo(e.startDate) >= 0 &&
                          iso.compareTo(e.endDate) <= 0)
                      .toList();
                  final dayLectures =
                      lecturesByDate[iso] ?? const <LectureInstance>[];

                  return Expanded(
                    child: _DayCell(
                      dayNum: dayNum,
                      isSelected: isSelected,
                      isToday: isToday,
                      isRestDay: isRestDay,
                      isHoliday: isHoliday,
                      hasEvent: dayEvents.isNotEmpty,
                      lectures: dayLectures,
                      onTap: () => onSelectDate(date),
                    ),
                  );
                }),
              );
            }),
          ),
          const Divider(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Wrap(
              spacing: 10,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                _LegendDot(color: AppColors.present, label: 'Present'),
                _LegendDot(color: AppColors.absent, label: 'Absent'),
                _LegendDot(color: AppColors.pending, label: 'Pending'),
                _LegendDot(color: AppColors.cancelled, label: 'Cancelled'),
                _LegendDot(color: AppColors.extra, label: 'Extra'),
                _LegendBox(color: AppColors.absent, label: 'Govt Holiday'),
                _LegendDot(color: AppColors.academicEvent, label: 'Event'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final int dayNum;
  final bool isSelected;
  final bool isToday;
  final bool isRestDay;
  final bool isHoliday;
  final bool hasEvent;
  final List<LectureInstance> lectures;
  final VoidCallback onTap;

  const _DayCell({
    required this.dayNum,
    required this.isSelected,
    required this.isToday,
    required this.isRestDay,
    required this.isHoliday,
    required this.hasEvent,
    required this.lectures,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bgColor = isHoliday
        ? AppColors.absent.withValues(alpha: isSelected ? 0.24 : 0.13)
        : isSelected
            ? scheme.primary.withValues(alpha: 0.16)
            : isRestDay
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.42)
                : Colors.transparent;

    final borderColor = isHoliday
        ? AppColors.absent
        : isSelected
            ? scheme.primary
            : isToday
                ? scheme.primary.withValues(alpha: 0.55)
                : Colors.transparent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedScale(
        scale: isSelected ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 54,
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 2.0 : (isHoliday ? 1.4 : 1.0),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (isHoliday ? AppColors.absent : scheme.primary)
                          : isToday
                              ? scheme.primary.withValues(alpha: 0.12)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected || isToday || isHoliday
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : isHoliday
                                ? AppColors.absent
                                : isToday
                                    ? scheme.primary
                                    : isRestDay
                                        ? scheme.onSurfaceVariant
                                        : scheme.onSurface,
                      ),
                    ),
                  ),
                  if (hasEvent) ...[
                    const SizedBox(width: 2),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppColors.academicEvent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
              if (lectures.isNotEmpty)
                Wrap(
                  spacing: 2,
                  runSpacing: 2,
                  alignment: WrapAlignment.center,
                  children: lectures.take(5).map((l) {
                    return Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _dotColor(l),
                        shape: BoxShape.circle,
                      ),
                    );
                  }).toList(),
                )
              else
                const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Color _dotColor(LectureInstance lec) {
    if (lec.isCancelled ||
        !lec.conducted ||
        lec.attendanceStatus == AttendanceStatus.notApplicable) {
      return AppColors.cancelled;
    }
    if (lec.isExtraLike && lec.attendanceStatus == AttendanceStatus.pending) {
      return AppColors.extra;
    }
    switch (lec.attendanceStatus) {
      case AttendanceStatus.present:
        return lec.isExtraLike ? AppColors.extra : AppColors.present;
      case AttendanceStatus.absent:
        return AppColors.absent;
      case AttendanceStatus.pending:
        return AppColors.pending;
      case AttendanceStatus.notApplicable:
        return AppColors.cancelled;
    }
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}

class _LegendBox extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendBox({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: color, width: 1.2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}
