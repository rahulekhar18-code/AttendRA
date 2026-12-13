import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/subject.dart';
import '../../shared/providers/app_providers.dart';

class SubjectSettingsScreen extends ConsumerWidget {
  const SubjectSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    if (data == null || data.activeSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Subject Settings')),
        body: const Center(child: Text('No active session.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Subject Settings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            _showSubjectDialog(context, ref, data.activeSession!.id),
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: data.subjects.length,
        itemBuilder: (context, idx) {
          final subj = data.subjects[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(subj.colorValue),
                child: Text(
                  subj.shortName
                      .substring(0, subj.shortName.length.clamp(0, 2)),
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
              title: Text('${subj.shortName} — ${subj.name}'),
              subtitle: Text(
                '${subj.code}${subj.facultyName.isNotEmpty ? ' • ${subj.facultyName}' : ''}'
                '${subj.isExcluded ? ' • Excluded' : ''}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _showSubjectDialog(
                      context,
                      ref,
                      data.activeSession!.id,
                      existing: subj,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref
                        .read(appDataProvider.notifier)
                        .deleteSubject(subj.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showSubjectDialog(
    BuildContext context,
    WidgetRef ref,
    String sessionId, {
    Subject? existing,
  }) async {
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final shortCtrl = TextEditingController(text: existing?.shortName ?? '');
    final facCtrl = TextEditingController(text: existing?.facultyName ?? '');
    bool isLab = existing?.isLab ?? false;
    bool isExcluded = existing?.isExcluded ?? false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Subject' : 'Edit Subject'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: shortCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Short Name (e.g. DAA)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: codeCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Subject Code'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: facCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Faculty (optional)'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Lab / Practical'),
                  value: isLab,
                  onChanged: (v) => setState(() => isLab = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Exclude from Attendance'),
                  value: isExcluded,
                  onChanged: (v) => setState(() => isExcluded = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (shortCtrl.text.trim().isEmpty ||
                    nameCtrl.text.trim().isEmpty) {
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final subj = existing?.copyWith(
                      code: codeCtrl.text.trim(),
                      name: nameCtrl.text.trim(),
                      shortName: shortCtrl.text.trim(),
                      facultyName: facCtrl.text.trim(),
                      isLab: isLab,
                      isExcluded: isExcluded,
                      updatedAt: now,
                    ) ??
                    Subject(
                      id: const Uuid().v4(),
                      sessionId: sessionId,
                      code: codeCtrl.text.trim(),
                      name: nameCtrl.text.trim(),
                      shortName: shortCtrl.text.trim(),
                      facultyName: facCtrl.text.trim(),
                      isLab: isLab,
                      isExcluded: isExcluded,
                      createdAt: now,
                      updatedAt: now,
                    );
                await ref.read(appDataProvider.notifier).saveSubject(subj);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
