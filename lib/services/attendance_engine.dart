import '../core/constants/app_constants.dart';
import '../data/models/lecture_instance.dart';
import '../data/models/mark_threshold.dart';

class AttendanceSummary {
  final int scheduledByTimetable;
  final int extraCount;
  final int cancelledCount;
  final int conductedCount; // P + A + Pending
  final int markedCount; // D = P + A
  final int presentCount; // P
  final int absentCount; // A
  final int pendingCount;
  final double? attendancePercentage; // null if D == 0
  final int marks;
  final double recordCompleteness; // 0..100

  const AttendanceSummary({
    required this.scheduledByTimetable,
    required this.extraCount,
    required this.cancelledCount,
    required this.conductedCount,
    required this.markedCount,
    required this.presentCount,
    required this.absentCount,
    required this.pendingCount,
    required this.attendancePercentage,
    required this.marks,
    required this.recordCompleteness,
  });

  bool get hasData => markedCount > 0;
}

class AttendanceEngine {
  const AttendanceEngine._();

  static AttendanceSummary calculateSummary(
    List<LectureInstance> lectures, {
    List<MarkThreshold>? thresholds,
    String? upToDateIso,
  }) {
    final activeThresholds = thresholds ?? MarkThreshold.defaults();

    int scheduledByTT = 0;
    int extraCount = 0;
    int cancelledCount = 0;
    int present = 0;
    int absent = 0;
    int pending = 0;

    for (final lec in lectures) {
      final isFuture =
          upToDateIso != null && lec.date.compareTo(upToDateIso) > 0;
      final isUnmarkedFuture = isFuture &&
          !lec.isCancelled &&
          !lec.isRescheduled &&
          lec.conducted &&
          lec.attendanceStatus == AttendanceStatus.pending;

      if (lec.lectureType == LectureType.regular && !lec.isRescheduled) {
        scheduledByTT++;
      } else if (lec.isExtraLike && !isUnmarkedFuture) {
        extraCount++;
      }

      // Skip unmarked future lectures from "conducted till date" & "pending",
      // while ALWAYS counting any lecture the user explicitly marked or cancelled.
      if (isUnmarkedFuture) {
        continue;
      }

      if (lec.isRescheduled) {
        // Original slot was rescheduled; replacement instance carries the actual state.
        continue;
      }

      if (lec.isCancelled ||
          !lec.conducted ||
          lec.attendanceStatus == AttendanceStatus.notApplicable) {
        cancelledCount++;
        continue;
      }

      switch (lec.attendanceStatus) {
        case AttendanceStatus.present:
          present++;
          break;
        case AttendanceStatus.absent:
          absent++;
          break;
        case AttendanceStatus.pending:
          pending++;
          break;
        case AttendanceStatus.notApplicable:
          cancelledCount++;
          break;
      }
    }

    final marked = present + absent; // D
    final conducted = marked + pending; // C
    final double? pct = marked == 0 ? null : (present / marked) * 100.0;
    final int marks = pct == null ? 0 : calculateMarks(pct, activeThresholds);
    final double completeness =
        conducted == 0 ? 100.0 : (marked / conducted) * 100.0;

    return AttendanceSummary(
      scheduledByTimetable: scheduledByTT,
      extraCount: extraCount,
      cancelledCount: cancelledCount,
      conductedCount: conducted,
      markedCount: marked,
      presentCount: present,
      absentCount: absent,
      pendingCount: pending,
      attendancePercentage: pct,
      marks: marks,
      recordCompleteness: completeness,
    );
  }

  static int calculateMarks(
    double percentage,
    List<MarkThreshold> thresholds,
  ) {
    final sorted = [...thresholds]
      ..sort((a, b) => b.minPercentage.compareTo(a.minPercentage));
    for (final t in sorted) {
      if (percentage + 1e-9 >= t.minPercentage) {
        return t.marks;
      }
    }
    return 0;
  }
}
