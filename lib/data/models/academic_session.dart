import 'dart:convert';

class AcademicSession {
  final String id;
  final String studentProfileId;
  final String collegeProfileId;
  final String sessionName; // e.g. 2026-2027
  final String semester; // e.g. IV, VI, V
  final String section; // e.g. A, B, C
  final String teachingStartDate; // YYYY-MM-DD
  final String teachingEndDate; // YYYY-MM-DD
  final double minAttendancePercent;
  final List<int> regularWorkingDays; // 1=Mon .. 7=Sun
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const AcademicSession({
    required this.id,
    required this.studentProfileId,
    required this.collegeProfileId,
    required this.sessionName,
    required this.semester,
    required this.section,
    required this.teachingStartDate,
    required this.teachingEndDate,
    this.minAttendancePercent = 75.0,
    this.regularWorkingDays = const [1, 2, 3, 4, 5],
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'student_profile_id': studentProfileId,
        'college_profile_id': collegeProfileId,
        'session_name': sessionName,
        'semester': semester,
        'section': section,
        'teaching_start_date': teachingStartDate,
        'teaching_end_date': teachingEndDate,
        'min_attendance_percent': minAttendancePercent,
        'regular_working_days': jsonEncode(regularWorkingDays),
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory AcademicSession.fromMap(Map<String, dynamic> map) {
    final daysRaw = map['regular_working_days'] as String?;
    List<int> days = const [1, 2, 3, 4, 5];
    if (daysRaw != null && daysRaw.isNotEmpty) {
      days = (jsonDecode(daysRaw) as List).map((e) => e as int).toList();
    }
    return AcademicSession(
      id: map['id'] as String,
      studentProfileId: map['student_profile_id'] as String,
      collegeProfileId: map['college_profile_id'] as String,
      sessionName: map['session_name'] as String,
      semester: map['semester'] as String,
      section: map['section'] as String,
      teachingStartDate: map['teaching_start_date'] as String,
      teachingEndDate: map['teaching_end_date'] as String,
      minAttendancePercent: (map['min_attendance_percent'] as num).toDouble(),
      regularWorkingDays: days,
      isActive: (map['is_active'] as int) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  AcademicSession copyWith({
    String? sessionName,
    String? semester,
    String? section,
    String? teachingStartDate,
    String? teachingEndDate,
    double? minAttendancePercent,
    List<int>? regularWorkingDays,
    bool? isActive,
    String? updatedAt,
  }) {
    return AcademicSession(
      id: id,
      studentProfileId: studentProfileId,
      collegeProfileId: collegeProfileId,
      sessionName: sessionName ?? this.sessionName,
      semester: semester ?? this.semester,
      section: section ?? this.section,
      teachingStartDate: teachingStartDate ?? this.teachingStartDate,
      teachingEndDate: teachingEndDate ?? this.teachingEndDate,
      minAttendancePercent: minAttendancePercent ?? this.minAttendancePercent,
      regularWorkingDays: regularWorkingDays ?? this.regularWorkingDays,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
