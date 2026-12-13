class Subject {
  final String id;
  final String sessionId;
  final String code;
  final String name;
  final String shortName;
  final String facultyName;
  final int colorValue;
  final bool isLab;
  final bool isExcluded;
  final String createdAt;
  final String updatedAt;

  const Subject({
    required this.id,
    required this.sessionId,
    required this.code,
    required this.name,
    required this.shortName,
    this.facultyName = '',
    this.colorValue = 0xFF1E88E5,
    this.isLab = false,
    this.isExcluded = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'session_id': sessionId,
        'code': code,
        'name': name,
        'short_name': shortName,
        'faculty_name': facultyName,
        'color_value': colorValue,
        'is_lab': isLab ? 1 : 0,
        'is_excluded': isExcluded ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      code: map['code'] as String,
      name: map['name'] as String,
      shortName: map['short_name'] as String,
      facultyName: (map['faculty_name'] as String?) ?? '',
      colorValue: (map['color_value'] as int?) ?? 0xFF1E88E5,
      isLab: (map['is_lab'] as int?) == 1,
      isExcluded: (map['is_excluded'] as int?) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Subject copyWith({
    String? code,
    String? name,
    String? shortName,
    String? facultyName,
    int? colorValue,
    bool? isLab,
    bool? isExcluded,
    String? updatedAt,
  }) {
    return Subject(
      id: id,
      sessionId: sessionId,
      code: code ?? this.code,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      facultyName: facultyName ?? this.facultyName,
      colorValue: colorValue ?? this.colorValue,
      isLab: isLab ?? this.isLab,
      isExcluded: isExcluded ?? this.isExcluded,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
