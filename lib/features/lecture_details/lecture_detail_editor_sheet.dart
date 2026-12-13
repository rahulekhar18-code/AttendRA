import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../../data/models/attachment.dart';
import '../../data/models/lecture_with_details.dart';
import '../../services/attachment_service.dart';
import '../../shared/providers/app_providers.dart';

class LectureDetailEditorSheet extends ConsumerStatefulWidget {
  final LectureWithDetails item;

  const LectureDetailEditorSheet({super.key, required this.item});

  @override
  ConsumerState<LectureDetailEditorSheet> createState() =>
      _LectureDetailEditorSheetState();
}

class _LectureDetailEditorSheetState
    extends ConsumerState<LectureDetailEditorSheet> {
  late final TextEditingController _topicCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _noteCtrl;
  String? _reason;
  late List<Attachment> _attachments;
  final AttachmentService _attachmentService = AttachmentService();

  @override
  void initState() {
    super.initState();
    _topicCtrl = TextEditingController(text: widget.item.detail?.topic ?? '');
    _descCtrl =
        TextEditingController(text: widget.item.detail?.description ?? '');
    _noteCtrl =
        TextEditingController(text: widget.item.detail?.personalNote ?? '');
    _reason = widget.item.detail?.reasonCategory;
    _attachments = List.of(widget.item.attachments);
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _descCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lec = widget.item.lecture;
    final subj = widget.item.subject;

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
              '${subj.shortName} • ${lec.date} (${AppDateUtils.formatTimeRange12h(lec.startTime, lec.endTime)})',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Note: Uploaded proof is personal documentation and never automatically changes Absent to Present.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _topicCtrl,
              decoration: const InputDecoration(labelText: 'Lecture Topic'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descCtrl,
              decoration:
                  const InputDecoration(labelText: 'Description / Summary'),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _noteCtrl,
              decoration: const InputDecoration(labelText: 'Personal Note'),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              initialValue: _reason,
              decoration:
                  const InputDecoration(labelText: 'Reason (optional)'),
              items: [
                const DropdownMenuItem<String?>(
                    value: null, child: Text('None')),
                ...AbsenceReason.values.map(
                  (r) => DropdownMenuItem<String?>(
                    value: r.label,
                    child: Text(r.label),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _reason = v),
            ),
            const SizedBox(height: 14),
            Text('Attachments (Images / PDF)',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final att =
                        await _attachmentService.pickDocument(lec.id);
                    if (att != null) {
                      await ref
                          .read(appDataProvider.notifier)
                          .addAttachment(att);
                      setState(() => _attachments.insert(0, att));
                    }
                  },
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: const Text('File / PDF'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final att =
                        await _attachmentService.pickFromGallery(lec.id);
                    if (att != null) {
                      await ref
                          .read(appDataProvider.notifier)
                          .addAttachment(att);
                      setState(() => _attachments.insert(0, att));
                    }
                  },
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Gallery'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final att =
                        await _attachmentService.pickFromCamera(lec.id);
                    if (att != null) {
                      await ref
                          .read(appDataProvider.notifier)
                          .addAttachment(att);
                      setState(() => _attachments.insert(0, att));
                    }
                  },
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Camera'),
                ),
              ],
            ),
            if (_attachments.isNotEmpty) ...[
              const SizedBox(height: 10),
              ..._attachments.map((att) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(att.fileType == 'pdf'
                        ? Icons.picture_as_pdf
                        : Icons.image),
                    title: Text(att.fileName, overflow: TextOverflow.ellipsis),
                    subtitle: Text(att.fileType.toUpperCase()),
                    onTap: () => _previewAttachment(context, att),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () async {
                        await ref
                            .read(appDataProvider.notifier)
                            .removeAttachment(att.id);
                        await _attachmentService.deleteLocalFile(att.filePath);
                        setState(() => _attachments
                            .removeWhere((element) => element.id == att.id));
                      },
                    ),
                  )),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(appDataProvider.notifier)
                        .saveLectureDetailAndReason(
                          lectureInstanceId: lec.id,
                          topic: _topicCtrl.text,
                          description: _descCtrl.text,
                          personalNote: _noteCtrl.text,
                          reasonCategory: _reason,
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Save Journal'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _previewAttachment(BuildContext context, Attachment att) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(att.fileName),
        content: att.fileType == 'image' && File(att.filePath).existsSync()
            ? Image.file(File(att.filePath), fit: BoxFit.contain)
            : Text('Saved locally at:\n${att.filePath}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
