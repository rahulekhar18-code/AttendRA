class Holiday {
  final String id;
  final String sessionId;
  final String date; // YYYY-MM-DD
  final String name;
  final bool isRestDayOverride;
  final String createdAt;

  const Holiday({
    required this.id,
    required this.sessionId,
    required this.date,
    required this.name,
    this.isRestDayOverride = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'session_id': sessionId,
        'date': date,
        'name': name,
        'is_rest_day_override': isRestDayOverride ? 1 : 0,
        'created_at': createdAt,
      };

  factory Holiday.fromMap(Map<String, dynamic> map) {
    return Holiday(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      date: map['date'] as String,
      name: map['name'] as String,
      isRestDayOverride: (map['is_rest_day_override'] as int?) == 1,
      createdAt: map['created_at'] as String,
    );
  }
}
