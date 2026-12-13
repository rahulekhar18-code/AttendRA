class LectureDetail {
  final String id;
  final String lectureInstanceId;
  final String description;
  final String topic;
  final String personalNote;
  final String? reasonCategory; // Medical, College Event, Competition, Personal, Other
  final String createdAt;
  final String updatedAt;

  const LectureDetail({
    required this.id,
    required this.lectureInstanceId,
    this.description = '',
    this.topic = '',
    this.personalNote = '',
    this.reasonCategory,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'lecture_instance_id': lectureInstanceId,
        'description': description,
        'topic': topic,
        'personal_note': personalNote,
        'reason_category': reasonCategory,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory LectureDetail.fromMap(Map<String, dynamic> map) {
    return LectureDetail(
      id: map['id'] as String,
      lectureInstanceId: map['lecture_instance_id'] as String,
      description: (map['description'] as String?) ?? '',
      topic: (map['topic'] as String?) ?? '',
      personalNote: (map['personal_note'] as String?) ?? '',
      reasonCategory: map['reason_category'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  LectureDetail copyWith({
    String? description,
    String? topic,
    String? personalNote,
    String? reasonCategory,
    bool clearReason = false,
    String? updatedAt,
  }) {
    return LectureDetail(
      id: id,
      lectureInstanceId: lectureInstanceId,
      description: description ?? this.description,
      topic: topic ?? this.topic,
      personalNote: personalNote ?? this.personalNote,
      reasonCategory:
          clearReason ? null : (reasonCategory ?? this.reasonCategory),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
