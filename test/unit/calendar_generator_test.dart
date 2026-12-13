import 'package:attendra/core/constants/ycce_presets.dart';
import 'package:attendra/data/models/academic_event.dart';
import 'package:attendra/data/models/academic_session.dart';
import 'package:attendra/data/models/holiday.dart';
import 'package:attendra/data/models/subject.dart';
import 'package:attendra/data/models/timetable_slot.dart';
import 'package:attendra/services/calendar_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarGenerator', () {
    const now = '2026-12-12T00:00:00';
    final session = AcademicSession(
      id: 's1',
      studentProfileId: 'st1',
      collegeProfileId: 'c1',
      sessionName: '2026-2027',
      semester: 'VI',
      section: 'B',
      teachingStartDate: '2026-12-14', // Monday
      teachingEndDate: '2026-12-20', // Sunday
      regularWorkingDays: const [1, 2, 3, 4, 5], // Mon-Fri
      createdAt: now,
      updatedAt: now,
    );

    final subjects = [
      Subject(
        id: 'daa',
        sessionId: 's1',
        code: '23IT1601',
        name: 'DAA',
        shortName: 'DAA',
        createdAt: now,
        updatedAt: now,
      ),
      Subject(
        id: 'sport',
        sessionId: 's1',
        code: 'SPORT',
        name: 'Sports',
        shortName: 'SPORT',
        isExcluded: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final slots = [
      TimetableSlot(
        id: 'sl1',
        sessionId: 's1',
        subjectId: 'daa',
        weekday: 1, // Monday
        startTime: '10:00',
        endTime: '11:00',
        createdAt: now,
        updatedAt: now,
      ),
      TimetableSlot(
        id: 'sl2',
        sessionId: 's1',
        subjectId: 'daa',
        weekday: 1, // Monday 2nd lecture
        startTime: '14:00',
        endTime: '15:00',
        createdAt: now,
        updatedAt: now,
      ),
      TimetableSlot(
        id: 'sl_recess',
        sessionId: 's1',
        subjectId: 'daa',
        weekday: 1,
        startTime: '13:00',
        endTime: '14:00',
        slotType: 'RECESS',
        createdAt: now,
        updatedAt: now,
      ),
      TimetableSlot(
        id: 'sl_sat',
        sessionId: 's1',
        subjectId: 'daa',
        weekday: 6, // Saturday (rest day)
        startTime: '10:00',
        endTime: '11:00',
        createdAt: now,
        updatedAt: now,
      ),
      TimetableSlot(
        id: 'sl_sport',
        sessionId: 's1',
        subjectId: 'sport',
        weekday: 2,
        startTime: '15:00',
        endTime: '16:00',
        slotType: 'SPORTS_CLUB',
        createdAt: now,
        updatedAt: now,
      ),
      TimetableSlot(
        id: 'sl_wed',
        sessionId: 's1',
        subjectId: 'daa',
        weekday: 3, // Wednesday
        startTime: '10:00',
        endTime: '11:00',
        createdAt: now,
        updatedAt: now,
      ),
      TimetableSlot(
        id: 'sl_thu',
        sessionId: 's1',
        subjectId: 'daa',
        weekday: 4, // Thursday
        startTime: '10:00',
        endTime: '11:00',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    test('excludes weekends, recess, sports, holidays, and blocking events', () {
      final holidays = [
        Holiday(
          id: 'h1',
          sessionId: 's1',
          date: '2026-12-16', // Wednesday
          name: 'Holiday',
          createdAt: now,
        ),
      ];
      final events = [
        AcademicEvent(
          id: 'e1',
          sessionId: 's1',
          title: 'Fest',
          startDate: '2026-12-17', // Thursday
          endDate: '2026-12-17',
          blocksTeaching: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final generated = CalendarGenerator.generateLectures(
        session: session,
        subjects: subjects,
        timetableSlots: slots,
        holidays: holidays,
        academicEvents: events,
      );

      // Only Monday (2026-12-14) should have 2 DAA lectures.
      // Wed is holiday, Thu is blocking event, Sat is rest day, Recess & Sport excluded.
      expect(generated.length, 2);
      expect(generated.every((l) => l.date == '2026-12-14'), true);
    });

    test('filters lab slots by student batch (Roll 161 -> B4 gets CRM LAB on Monday)', () {
      expect(YccePresets.inferBatchFromRoll('161', section: 'B'), 'B4');
      expect(YccePresets.inferBatchFromRoll('105', section: 'B'), 'B1');

      final preset = YccePresets.instantiatePreset(
        YccePresets.presets.first, // IT-VI Sec B
        's1',
      );
      final mondayOnlySession = session.copyWith(
        teachingStartDate: '2026-12-14',
        teachingEndDate: '2026-12-14',
      );
      final b4Lectures = CalendarGenerator.generateLectures(
        session: mondayOnlySession,
        subjects: preset.subjects,
        timetableSlots: preset.slots,
        holidays: const [],
        academicEvents: const [],
        studentBatch: 'B4',
      );
      final subjMap = {for (final s in preset.subjects) s.id: s.shortName};
      final b4Shorts = b4Lectures.map((l) => subjMap[l.subjectId]).toList();
      expect(b4Shorts.contains('CRM LAB'), true);
      expect(b4Shorts.contains('DAA LAB'), false);

      final b1Lectures = CalendarGenerator.generateLectures(
        session: mondayOnlySession,
        subjects: preset.subjects,
        timetableSlots: preset.slots,
        holidays: const [],
        academicEvents: const [],
        studentBatch: 'B1',
      );
      final b1Shorts = b1Lectures.map((l) => subjMap[l.subjectId]).toList();
      expect(b1Shorts.contains('DAA LAB'), true);
      expect(b1Shorts.contains('CRM LAB'), false);
    });
  });
}
