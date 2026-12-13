import '../../core/constants/app_constants.dart';

class LectureInstance {
  final String id;
  final String sessionId;
  final String subjectId;
  final String date; // YYYY-MM-DD
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final LectureType lectureType;
  final String? sourceTimetableSlotId;
  final String? rescheduledFromId;
  final bool conducted;
  final AttendanceStatus attendanceStatus;
  final bool isCancelled;
  final bool isRescheduled;
  final String createdAt;
  final String updatedAt;

  const LectureInstance({
    required this.id,
    required this.sessionId,
    required this.subjectId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.lectureType = LectureType.regular,
    this.sourceTimetableSlotId,
    this.rescheduledFromId,
    this.conducted = true,
    this.attendanceStatus = AttendanceStatus.pending,
    this.isCancelled = false,
    this.isRescheduled = false,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get countsInDenominator =>
      !isCancelled &&
      !isRescheduled &&
      conducted &&
      (attendanceStatus == AttendanceStatus.present ||
          attendanceStatus == AttendanceStatus.absent);

  bool get isExtraLike =>
      lectureType == LectureType.extra || lectureType == LectureType.special;

  Map<String, dynamic> toMap() => {
        'id': id,
        'session_id': sessionId,
        'subject_id': subjectId,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'lecture_type': lectureType.value,
        'source_timetable_slot_id': sourceTimetableSlotId,
        'rescheduled_from_id': rescheduledFromId,
        'conducted': conducted ? 1 : 0,
        'attendance_status': attendanceStatus.value,
        'is_cancelled': isCancelled ? 1 : 0,
        'is_rescheduled': isRescheduled ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory LectureInstance.fromMap(Map<String, dynamic> map) {
    return LectureInstance(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      subjectId: map['subject_id'] as String,
      date: map['date'] as String,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      lectureType: LectureType.fromValue(map['lecture_type'] as String),
      sourceTimetableSlotId: map['source_timetable_slot_id'] as String?,
      rescheduledFromId: map['rescheduled_from_id'] as String?,
      conducted: (map['conducted'] as int) == 1,
      attendanceStatus:
          AttendanceStatus.fromValue(map['attendance_status'] as String),
      isCancelled: (map['is_cancelled'] as int) == 1,
      isRescheduled: (map['is_rescheduled'] as int) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  LectureInstance copyWith({
    String? subjectId,
    String? date,
    String? startTime,
    String? endTime,
    LectureType? lectureType,
    String? sourceTimetableSlotId,
    String? rescheduledFromId,
    bool? conducted,
    AttendanceStatus? attendanceStatus,
    bool? isCancelled,
    bool? isRescheduled,
    String? updatedAt,
  }) {
    return LectureInstance(
      id: id,
      sessionId: sessionId,
      subjectId: subjectId ?? this.subjectId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      lectureType: lectureType ?? this.lectureType,
      sourceTimetableSlotId:
          sourceTimetableSlotId ?? this.sourceTimetableSlotId,
      rescheduledFromId: rescheduledFromId ?? this.rescheduledFromId,
      conducted: conducted ?? this.conducted,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      isCancelled: isCancelled ?? this.isCancelled,
      isRescheduled: isRescheduled ?? this.isRescheduled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
