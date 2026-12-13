class TimetableSlot {
  final String id;
  final String sessionId;
  final String subjectId;
  final int weekday; // 1=Mon .. 7=Sun
  final String startTime; // HH:mm (24h)
  final String endTime; // HH:mm (24h)
  final String room;
  final String slotType; // REGULAR, RECESS, REMEDIAL, SPORTS_CLUB
  final String? batchGroup; // null/empty = All, or e.g. 'B1,B2', 'B3,B4'
  final bool isExcluded;
  final String createdAt;
  final String updatedAt;

  const TimetableSlot({
    required this.id,
    required this.sessionId,
    required this.subjectId,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.room = '',
    this.slotType = 'REGULAR',
    this.batchGroup,
    this.isExcluded = false,
    required this.createdAt,
    required this.updatedAt,
  });

  bool appliesToBatch(String? studentBatch) {
    if (batchGroup == null || batchGroup!.trim().isEmpty) return true;
    if (studentBatch == null || studentBatch.trim().isEmpty) return true;
    final batches = batchGroup!
        .split(',')
        .map((b) => b.trim().toUpperCase())
        .where((b) => b.isNotEmpty)
        .toSet();
    if (batches.isEmpty) return true;
    return batches.contains(studentBatch.trim().toUpperCase());
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'session_id': sessionId,
        'subject_id': subjectId,
        'weekday': weekday,
        'start_time': startTime,
        'end_time': endTime,
        'room': room,
        'slot_type': slotType,
        'batch_group': batchGroup,
        'is_excluded': isExcluded ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory TimetableSlot.fromMap(Map<String, dynamic> map) {
    return TimetableSlot(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      subjectId: map['subject_id'] as String,
      weekday: map['weekday'] as int,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      room: (map['room'] as String?) ?? '',
      slotType: (map['slot_type'] as String?) ?? 'REGULAR',
      batchGroup: map['batch_group'] as String?,
      isExcluded: (map['is_excluded'] as int?) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  TimetableSlot copyWith({
    String? subjectId,
    int? weekday,
    String? startTime,
    String? endTime,
    String? room,
    String? slotType,
    String? batchGroup,
    bool clearBatchGroup = false,
    bool? isExcluded,
    String? updatedAt,
  }) {
    return TimetableSlot(
      id: id,
      sessionId: sessionId,
      subjectId: subjectId ?? this.subjectId,
      weekday: weekday ?? this.weekday,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      slotType: slotType ?? this.slotType,
      batchGroup: clearBatchGroup ? null : (batchGroup ?? this.batchGroup),
      isExcluded: isExcluded ?? this.isExcluded,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
