class StudentProfile {
  final String id;
  final String name;
  final String rollNumber;
  final String batch;
  final String createdAt;
  final String updatedAt;

  const StudentProfile({
    required this.id,
    required this.name,
    this.rollNumber = '',
    this.batch = 'B1',
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'roll_number': rollNumber,
        'batch': batch,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory StudentProfile.fromMap(Map<String, dynamic> map) {
    return StudentProfile(
      id: map['id'] as String,
      name: map['name'] as String,
      rollNumber: (map['roll_number'] as String?) ?? '',
      batch: (map['batch'] as String?) ?? 'B1',
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  StudentProfile copyWith({
    String? name,
    String? rollNumber,
    String? batch,
    String? updatedAt,
  }) {
    return StudentProfile(
      id: id,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      batch: batch ?? this.batch,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
