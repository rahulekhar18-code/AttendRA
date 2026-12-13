class CollegeProfile {
  final String id;
  final String collegeName;
  final String department;
  final String createdAt;
  final String updatedAt;

  const CollegeProfile({
    required this.id,
    required this.collegeName,
    required this.department,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'college_name': collegeName,
        'department': department,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory CollegeProfile.fromMap(Map<String, dynamic> map) {
    return CollegeProfile(
      id: map['id'] as String,
      collegeName: map['college_name'] as String,
      department: map['department'] as String,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  CollegeProfile copyWith({
    String? collegeName,
    String? department,
    String? updatedAt,
  }) {
    return CollegeProfile(
      id: id,
      collegeName: collegeName ?? this.collegeName,
      department: department ?? this.department,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
