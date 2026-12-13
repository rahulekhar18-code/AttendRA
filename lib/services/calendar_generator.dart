import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/utilities/date_utils.dart';
import '../data/models/academic_event.dart';
import '../data/models/academic_session.dart';
import '../data/models/holiday.dart';
import '../data/models/lecture_instance.dart';
import '../data/models/subject.dart';
import '../data/models/timetable_slot.dart';

class CalendarGenerator {
  static const _uuid = Uuid();

  const CalendarGenerator._();

  static List<LectureInstance> generateLectures({
    required AcademicSession session,
    required List<Subject> subjects,
    required List<TimetableSlot> timetableSlots,
    required List<Holiday> holidays,
    required List<AcademicEvent> academicEvents,
    String? studentBatch,
  }) {
    final start = AppDateUtils.fromIsoDate(session.teachingStartDate);
    final end = AppDateUtils.fromIsoDate(session.teachingEndDate);
    if (end.isBefore(start)) return const [];

    final subjectMap = {for (final s in subjects) s.id: s};
    final holidayDates = {for (final h in holidays) h.date};
    final blockingEvents =
        academicEvents.where((e) => e.blocksTeaching).toList();

    final slotsByWeekday = <int, List<TimetableSlot>>{};
    for (final slot in timetableSlots) {
      if (slot.isExcluded) continue;
      if (slot.slotType != 'REGULAR') continue;
      if (!slot.appliesToBatch(studentBatch)) continue;
      final subj = subjectMap[slot.subjectId];
      if (subj == null || subj.isExcluded) continue;
      if (AppConstants.isExcludedSlotName(subj.shortName)) continue;
      slotsByWeekday.putIfAbsent(slot.weekday, () => []).add(slot);
    }

    final now = DateTime.now().toIso8601String();
    final results = <LectureInstance>[];

    var current = start;
    while (!current.isAfter(end)) {
      final weekday = current.weekday; // 1=Mon .. 7=Sun
      final iso = AppDateUtils.toIsoDate(current);

      final isWorkingDay = session.regularWorkingDays.contains(weekday);
      final isHoliday = holidayDates.contains(iso);
      final isBlockedByEvent = blockingEvents.any((ev) =>
          iso.compareTo(ev.startDate) >= 0 && iso.compareTo(ev.endDate) <= 0);

      if (isWorkingDay && !isHoliday && !isBlockedByEvent) {
        final daySlots = slotsByWeekday[weekday] ?? const <TimetableSlot>[];
        for (final slot in daySlots) {
          results.add(
            LectureInstance(
              id: _uuid.v4(),
              sessionId: session.id,
              subjectId: slot.subjectId,
              date: iso,
              startTime: slot.startTime,
              endTime: slot.endTime,
              lectureType: LectureType.regular,
              sourceTimetableSlotId: slot.id,
              conducted: true,
              attendanceStatus: AttendanceStatus.pending,
              isCancelled: false,
              isRescheduled: false,
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      }

      current = current.add(const Duration(days: 1));
    }

    return results;
  }
}
