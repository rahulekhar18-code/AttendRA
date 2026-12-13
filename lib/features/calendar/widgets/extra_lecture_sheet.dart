import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../data/models/subject.dart';
import '../../../shared/providers/app_providers.dart';

class ExtraLectureSheet extends ConsumerStatefulWidget {
  final String dateIso;
  final List<Subject> subjects;

  const ExtraLectureSheet({
    super.key,
    required this.dateIso,
    required this.subjects,
  });

  @override
  ConsumerState<ExtraLectureSheet> createState() => _ExtraLectureSheetState();
}

class _ExtraLectureSheetState extends ConsumerState<ExtraLectureSheet> {
  late String _subjectId;
  TimeOfDay _startTime = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 15, minute: 0);
  final _descCtrl = TextEditingController();
  bool _conducted = true;
  AttendanceStatus _status = AttendanceStatus.present;
  LectureType _type = LectureType.extra;

  @override
  void initState() {
    super.initState();
    _subjectId = widget.subjects.isNotEmpty ? widget.subjects.first.id : '';
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  String _toHhMm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (widget.subjects.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Please add at least one subject first.'),
      );
    }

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
            Text(
              'Add Extra / Special Lecture (${widget.dateIso})',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _subjectId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: widget.subjects
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.shortName} — ${s.name}',
                            overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _subjectId = v);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _startTime,
                      );
                      if (picked != null) setState(() => _startTime = picked);
                    },
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(
                        'Start: ${AppDateUtils.formatHourMinute12h(_startTime.hour, _startTime.minute)}'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _endTime,
                      );
                      if (picked != null) setState(() => _endTime = picked);
                    },
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(
                        'End: ${AppDateUtils.formatHourMinute12h(_endTime.hour, _endTime.minute)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<LectureType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Lecture Type'),
              items: const [
                DropdownMenuItem(
                    value: LectureType.extra, child: Text('EXTRA Lecture')),
                DropdownMenuItem(
                    value: LectureType.special, child: Text('SPECIAL Lecture')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _type = v);
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Class Conducted?'),
              value: _conducted,
              onChanged: (val) => setState(() => _conducted = val),
            ),
            if (_conducted) ...[
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('PRESENT')),
                      selected: _status == AttendanceStatus.present,
                      onSelected: (_) =>
                          setState(() => _status = AttendanceStatus.present),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('ABSENT')),
                      selected: _status == AttendanceStatus.absent,
                      onSelected: (_) =>
                          setState(() => _status = AttendanceStatus.absent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('PENDING')),
                      selected: _status == AttendanceStatus.pending,
                      onSelected: (_) =>
                          setState(() => _status = AttendanceStatus.pending),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Description / Topic (optional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    await ref.read(appDataProvider.notifier).addExtraLecture(
                          subjectId: _subjectId,
                          date: widget.dateIso,
                          startTime: _toHhMm(_startTime),
                          endTime: _toHhMm(_endTime),
                          conducted: _conducted,
                          status: _status,
                          description: _descCtrl.text.trim(),
                          type: _type,
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Add Lecture'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
