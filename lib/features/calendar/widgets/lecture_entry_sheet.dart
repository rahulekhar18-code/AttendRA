import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../data/models/attendance_audit_log.dart';
import '../../../data/models/lecture_instance.dart';
import '../../../data/models/subject.dart';
import '../../../shared/providers/app_providers.dart';

class LectureEntrySheet extends ConsumerStatefulWidget {
  final LectureInstance lecture;
  final Subject subject;

  const LectureEntrySheet({
    super.key,
    required this.lecture,
    required this.subject,
  });

  @override
  ConsumerState<LectureEntrySheet> createState() => _LectureEntrySheetState();
}

class _LectureEntrySheetState extends ConsumerState<LectureEntrySheet> {
  late bool _conducted;
  late AttendanceStatus _status;
  List<AttendanceAuditLog> _auditLogs = const [];
  bool _loadingLogs = true;

  @override
  void initState() {
    super.initState();
    _conducted = widget.lecture.conducted && !widget.lecture.isCancelled;
    _status = widget.lecture.attendanceStatus;
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final logs =
        await ref.read(repositoryProvider).getAuditLogs(widget.lecture.id);
    if (mounted) {
      setState(() {
        _auditLogs = logs;
        _loadingLogs = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lec = widget.lecture;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(widget.subject.colorValue),
                  child: Text(
                    widget.subject.shortName.substring(
                        0, widget.subject.shortName.length.clamp(0, 2)),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.subject.shortName} — ${widget.subject.name}',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${lec.date}  •  ${AppDateUtils.formatTimeRange12h(lec.startTime, lec.endTime)}  •  ${lec.lectureType.value}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Class conducted?',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('YES (Conducted)')),
                    selected: _conducted,
                    onSelected: (_) {
                      setState(() {
                        _conducted = true;
                        if (_status == AttendanceStatus.notApplicable) {
                          _status = AttendanceStatus.pending;
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('NO (Cancelled)')),
                    selected: !_conducted,
                    onSelected: (_) {
                      setState(() {
                        _conducted = false;
                        _status = AttendanceStatus.notApplicable;
                      });
                    },
                  ),
                ),
              ],
            ),
            if (_conducted) ...[
              const SizedBox(height: 16),
              Text('Your Attendance',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('PRESENT')),
                      selected: _status == AttendanceStatus.present,
                      selectedColor: AppColors.present.withValues(alpha: 0.2),
                      onSelected: (_) =>
                          setState(() => _status = AttendanceStatus.present),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('ABSENT')),
                      selected: _status == AttendanceStatus.absent,
                      selectedColor: AppColors.absent.withValues(alpha: 0.2),
                      onSelected: (_) =>
                          setState(() => _status = AttendanceStatus.absent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('PENDING')),
                      selected: _status == AttendanceStatus.pending,
                      selectedColor: AppColors.pending.withValues(alpha: 0.2),
                      onSelected: (_) =>
                          setState(() => _status = AttendanceStatus.pending),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.cancelled.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Cancelled lectures are marked NOT_APPLICABLE and excluded from the attendance denominator.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                if (lec.lectureType == LectureType.regular && !lec.isRescheduled)
                  OutlinedButton.icon(
                    onPressed: () => _pickRescheduleDate(context),
                    icon: const Icon(Icons.event_repeat, size: 18),
                    label: const Text('Reschedule'),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(appDataProvider.notifier)
                        .updateLectureAttendance(
                          lecture: lec,
                          conducted: _conducted,
                          status: _status,
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
            if (!_loadingLogs && _auditLogs.isNotEmpty) ...[
              const Divider(height: 24),
              Text('Audit History',
                  style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              ..._auditLogs.take(3).map((log) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${log.updatedAt.substring(0, 16).replaceFirst('T', ' ')}: ${log.newValue}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickRescheduleDate(BuildContext context) async {
    final initial = AppDateUtils.fromIsoDate(widget.lecture.date);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.add(const Duration(days: 1)),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked == null || !context.mounted) return;
    await ref.read(appDataProvider.notifier).rescheduleLecture(
          original: widget.lecture,
          newDate: AppDateUtils.toIsoDate(picked),
          newStartTime: widget.lecture.startTime,
          newEndTime: widget.lecture.endTime,
        );
    if (context.mounted) Navigator.pop(context);
  }
}
