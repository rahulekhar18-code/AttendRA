import 'attachment.dart';
import 'lecture_detail.dart';
import 'lecture_instance.dart';
import 'subject.dart';

class LectureWithDetails {
  final LectureInstance lecture;
  final Subject subject;
  final LectureDetail? detail;
  final List<Attachment> attachments;

  const LectureWithDetails({
    required this.lecture,
    required this.subject,
    this.detail,
    this.attachments = const [],
  });
}
