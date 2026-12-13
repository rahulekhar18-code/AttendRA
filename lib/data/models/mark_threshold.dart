class MarkThreshold {
  final double minPercentage;
  final int marks;

  const MarkThreshold({
    required this.minPercentage,
    required this.marks,
  });

  Map<String, dynamic> toMap() => {
        'minPercentage': minPercentage,
        'marks': marks,
      };

  factory MarkThreshold.fromMap(Map<String, dynamic> map) {
    return MarkThreshold(
      minPercentage: (map['minPercentage'] as num).toDouble(),
      marks: map['marks'] as int,
    );
  }

  MarkThreshold copyWith({double? minPercentage, int? marks}) {
    return MarkThreshold(
      minPercentage: minPercentage ?? this.minPercentage,
      marks: marks ?? this.marks,
    );
  }

  static List<MarkThreshold> defaults() => const [
        MarkThreshold(minPercentage: 95, marks: 5),
        MarkThreshold(minPercentage: 90, marks: 4),
        MarkThreshold(minPercentage: 85, marks: 3),
        MarkThreshold(minPercentage: 80, marks: 2),
        MarkThreshold(minPercentage: 75, marks: 1),
      ];
}
