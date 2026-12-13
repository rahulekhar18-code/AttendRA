class AttendanceAuditLog {
  final String id;
  final String lectureInstanceId;
  final String subjectId;
  final String lectureDate;
  final String previousValue;
  final String newValue;
  final String updatedAt;

  const AttendanceAuditLog({
    required this.id,
    required this.lectureInstanceId,
    required this.subjectId,
    required this.lectureDate,
    required this.previousValue,
    required this.newValue,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'lecture_instance_id': lectureInstanceId,
        'subject_id': subjectId,
        'lecture_date': lectureDate,
        'previous_value': previousValue,
        'new_value': newValue,
        'updated_at': updatedAt,
      };

  factory AttendanceAuditLog.fromMap(Map<String, dynamic> map) {
    return AttendanceAuditLog(
      id: map['id'] as String,
      lectureInstanceId: map['lecture_instance_id'] as String,
      subjectId: map['subject_id'] as String,
      lectureDate: map['lecture_date'] as String,
      previousValue: map['previous_value'] as String,
      newValue: map['new_value'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
