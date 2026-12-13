enum LectureType {
  regular('REGULAR'),
  extra('EXTRA'),
  rescheduled('RESCHEDULED'),
  special('SPECIAL');

  const LectureType(this.value);
  final String value;

  static LectureType fromValue(String value) {
    return LectureType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => LectureType.regular,
    );
  }
}

enum AttendanceStatus {
  present('PRESENT'),
  absent('ABSENT'),
  pending('PENDING'),
  notApplicable('NOT_APPLICABLE');

  const AttendanceStatus(this.value);
  final String value;

  static AttendanceStatus fromValue(String value) {
    return AttendanceStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AttendanceStatus.pending,
    );
  }
}

enum AbsenceReason {
  medical('Medical'),
  collegeEvent('College Event'),
  competition('Competition'),
  personal('Personal'),
  other('Other');

  const AbsenceReason(this.label);
  final String label;

  static AbsenceReason? fromLabel(String? label) {
    if (label == null || label.isEmpty) return null;
    return AbsenceReason.values.cast<AbsenceReason?>().firstWhere(
          (e) => e?.label.toLowerCase() == label.toLowerCase(),
          orElse: () => AbsenceReason.other,
        );
  }
}

class AppConstants {
  static const String appName = 'AttendRA';
  static const String appTagline = 'Track Every Class. Stay Ahead.';
  static const String appVersion = '1.0.0';

  static const double defaultMinAttendance = 75.0;
  static const int defaultReminderHour = 22; // 10 PM
  static const int defaultReminderMinute = 0;

  static const List<String> excludedSlotKeywords = [
    'RECESS',
    'REMEDIAL',
    'SPORT',
    'SPORTS',
    'CLUB',
    'LIBRARY',
  ];

  static bool isExcludedSlotName(String name) {
    final upper = name.trim().toUpperCase();
    for (final kw in excludedSlotKeywords) {
      if (upper == kw || upper.contains(kw)) {
        return true;
      }
    }
    return false;
  }
}
