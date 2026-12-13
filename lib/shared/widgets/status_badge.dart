import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/lecture_instance.dart';

class StatusBadge extends StatelessWidget {
  final LectureInstance lecture;
  const StatusBadge({super.key, required this.lecture});

  @override
  Widget build(BuildContext context) {
    final (label, color) = _resolve();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  (String, Color) _resolve() {
    if (lecture.isRescheduled) {
      return ('RESCHEDULED', AppColors.cancelled);
    }
    if (lecture.isCancelled ||
        !lecture.conducted ||
        lecture.attendanceStatus == AttendanceStatus.notApplicable) {
      return ('CANCELLED', AppColors.cancelled);
    }
    switch (lecture.attendanceStatus) {
      case AttendanceStatus.present:
        return ('PRESENT', AppColors.present);
      case AttendanceStatus.absent:
        return ('ABSENT', AppColors.absent);
      case AttendanceStatus.pending:
        return ('PENDING', AppColors.pending);
      case AttendanceStatus.notApplicable:
        return ('N/A', AppColors.cancelled);
    }
  }
}
