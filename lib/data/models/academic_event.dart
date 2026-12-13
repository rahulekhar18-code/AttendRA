class AcademicEvent {
  final String id;
  final String sessionId;
  final String title;
  final String startDate; // YYYY-MM-DD
  final String endDate; // YYYY-MM-DD
  final String category; // EXAM, FEST, SEMINAR, DEADLINE, FEEDBACK, OTHER
  final String description;
  final bool blocksTeaching;
  final String createdAt;
  final String updatedAt;

  const AcademicEvent({
    required this.id,
    required this.sessionId,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.category = 'OTHER',
    this.description = '',
    this.blocksTeaching = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'session_id': sessionId,
        'title': title,
        'start_date': startDate,
        'end_date': endDate,
        'category': category,
        'description': description,
        'blocks_teaching': blocksTeaching ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory AcademicEvent.fromMap(Map<String, dynamic> map) {
    return AcademicEvent(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      title: map['title'] as String,
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String,
      category: (map['category'] as String?) ?? 'OTHER',
      description: (map['description'] as String?) ?? '',
      blocksTeaching: (map['blocks_teaching'] as int?) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  AcademicEvent copyWith({
    String? title,
    String? startDate,
    String? endDate,
    String? category,
    String? description,
    bool? blocksTeaching,
    String? updatedAt,
  }) {
    return AcademicEvent(
      id: id,
      sessionId: sessionId,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      category: category ?? this.category,
      description: description ?? this.description,
      blocksTeaching: blocksTeaching ?? this.blocksTeaching,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
