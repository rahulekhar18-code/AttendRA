class Attachment {
  final String id;
  final String lectureInstanceId;
  final String fileName;
  final String filePath;
  final String fileType; // image, pdf, other
  final int fileSizeBytes;
  final String createdAt;

  const Attachment({
    required this.id,
    required this.lectureInstanceId,
    required this.fileName,
    required this.filePath,
    this.fileType = 'other',
    this.fileSizeBytes = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'lecture_instance_id': lectureInstanceId,
        'file_name': fileName,
        'file_path': filePath,
        'file_type': fileType,
        'file_size_bytes': fileSizeBytes,
        'created_at': createdAt,
      };

  factory Attachment.fromMap(Map<String, dynamic> map) {
    return Attachment(
      id: map['id'] as String,
      lectureInstanceId: map['lecture_instance_id'] as String,
      fileName: map['file_name'] as String,
      filePath: map['file_path'] as String,
      fileType: (map['file_type'] as String?) ?? 'other',
      fileSizeBytes: (map['file_size_bytes'] as int?) ?? 0,
      createdAt: map['created_at'] as String,
    );
  }
}
