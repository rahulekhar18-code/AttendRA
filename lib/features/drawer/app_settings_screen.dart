import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/mark_threshold.dart';
import '../../shared/providers/app_providers.dart';

class AppSettingsScreen extends ConsumerWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('App Settings')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final thresholds = data.settings.markThresholds;

    return Scaffold(
      appBar: AppBar(title: const Text('App Settings')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Text('Attendance Marks Thresholds (out of 5)',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...List.generate(thresholds.length, (i) {
            final t = thresholds[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                title: Text('>= ${t.minPercentage.toStringAsFixed(0)}%'),
                trailing: Text('${t.marks} mark(s)',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                onTap: () => _editThreshold(context, ref, thresholds, i),
              ),
            );
          }),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              ref
                  .read(appDataProvider.notifier)
                  .updateMarkThresholds(MarkThreshold.defaults());
            },
            icon: const Icon(Icons.restore),
            label: const Text('Reset Default Thresholds'),
          ),
          const Divider(height: 28),
          FilledButton.tonalIcon(
            onPressed: () async {
              await ref.read(appDataProvider.notifier).regenerateCalendar();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Semester calendar synchronized.')),
                );
              }
            },
            icon: const Icon(Icons.sync),
            label: const Text('Regenerate Timetable Calendar'),
          ),
        ],
      ),
    );
  }

  Future<void> _editThreshold(
    BuildContext context,
    WidgetRef ref,
    List<MarkThreshold> thresholds,
    int index,
  ) async {
    final current = thresholds[index];
    final pctCtrl =
        TextEditingController(text: current.minPercentage.toStringAsFixed(0));

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Threshold for ${current.marks} Mark(s)'),
        content: TextField(
          controller: pctCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Minimum %'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final val = double.tryParse(pctCtrl.text.trim());
              if (val == null || val < 0 || val > 100) return;
              final updated = [...thresholds];
              updated[index] = current.copyWith(minPercentage: val);
              await ref
                  .read(appDataProvider.notifier)
                  .updateMarkThresholds(updated);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
