import 'package:attendra/core/constants/app_constants.dart';
import 'package:attendra/core/utilities/date_utils.dart';
import 'package:attendra/data/models/lecture_instance.dart';
import 'package:attendra/services/attendance_engine.dart';
import 'package:flutter_test/flutter_test.dart';

LectureInstance _lec({
  required String id,
  String date = '2026-12-15',
  LectureType type = LectureType.regular,
  bool conducted = true,
  AttendanceStatus status = AttendanceStatus.present,
  bool isCancelled = false,
  bool isRescheduled = false,
}) {
  return LectureInstance(
    id: id,
    sessionId: 's1',
    subjectId: 'sub1',
    date: date,
    startTime: '10:00',
    endTime: '11:00',
    lectureType: type,
    conducted: conducted,
    attendanceStatus: status,
    isCancelled: isCancelled,
    isRescheduled: isRescheduled,
    createdAt: '2026-12-15T10:00:00',
    updatedAt: '2026-12-15T10:00:00',
  );
}

void main() {
  group('AttendanceEngine', () {
    test('26 present out of 30 conducted gives 86.67% and 3 marks', () {
      final lectures = [
        for (int i = 0; i < 26; i++)
          _lec(id: 'p$i', status: AttendanceStatus.present),
        for (int i = 0; i < 4; i++)
          _lec(id: 'a$i', status: AttendanceStatus.absent),
      ];
      final summary = AttendanceEngine.calculateSummary(lectures);
      expect(summary.presentCount, 26);
      expect(summary.absentCount, 4);
      expect(summary.markedCount, 30);
      expect(summary.attendancePercentage, closeTo(86.67, 0.01));
      expect(summary.marks, 3);
    });

    test('zero marked classes returns null percentage and 0 marks', () {
      final summary = AttendanceEngine.calculateSummary([]);
      expect(summary.hasData, false);
      expect(summary.attendancePercentage, isNull);
      expect(summary.marks, 0);
    });

    test('pending and cancelled lectures are excluded from denominator', () {
      final lectures = [
        _lec(id: '1', status: AttendanceStatus.present),
        _lec(id: '2', status: AttendanceStatus.absent),
        _lec(id: '3', status: AttendanceStatus.pending),
        _lec(
          id: '4',
          conducted: false,
          isCancelled: true,
          status: AttendanceStatus.notApplicable,
        ),
      ];
      final summary = AttendanceEngine.calculateSummary(lectures);
      expect(summary.presentCount, 1);
      expect(summary.absentCount, 1);
      expect(summary.pendingCount, 1);
      expect(summary.cancelledCount, 1);
      expect(summary.conductedCount, 3); // 1P + 1A + 1Pending
      expect(summary.markedCount, 2); // 1P + 1A
      expect(summary.attendancePercentage, closeTo(50.0, 0.001));
    });

    test('extra conducted classes and multiple lectures per day count', () {
      final lectures = [
        _lec(id: '1', date: '2026-12-15', status: AttendanceStatus.present),
        _lec(
          id: '2',
          date: '2026-12-15',
          type: LectureType.extra,
          status: AttendanceStatus.present,
        ),
        _lec(
          id: '3',
          date: '2026-12-15',
          type: LectureType.extra,
          status: AttendanceStatus.absent,
        ),
      ];
      final summary = AttendanceEngine.calculateSummary(lectures);
      expect(summary.scheduledByTimetable, 1);
      expect(summary.extraCount, 2);
      expect(summary.presentCount, 2);
      expect(summary.absentCount, 1);
      expect(summary.attendancePercentage, closeTo(66.67, 0.01));
    });

    test('marked future lectures update summary even when upToDateIso is earlier', () {
      final lectures = [
        _lec(id: '1', date: '2026-12-14', status: AttendanceStatus.present),
        _lec(id: '2', date: '2026-12-14', status: AttendanceStatus.absent),
        _lec(id: '3', date: '2026-12-15', status: AttendanceStatus.pending),
      ];
      final summary = AttendanceEngine.calculateSummary(
        lectures,
        upToDateIso: '2026-12-12',
      );
      expect(summary.presentCount, 1);
      expect(summary.absentCount, 1);
      expect(summary.conductedCount, 2);
      expect(summary.pendingCount, 0);
      expect(summary.attendancePercentage, closeTo(50.0, 0.01));
    });

    test('12-hour time formatting works for AM and PM', () {
      expect(AppDateUtils.formatTimeRange12h('09:00', '14:00'),
          '9:00 AM – 2:00 PM');
      expect(AppDateUtils.formatHourMinute12h(22, 0), '10:00 PM');
      expect(AppDateUtils.formatTime12h('12:00'), '12:00 PM');
    });
  });
}
