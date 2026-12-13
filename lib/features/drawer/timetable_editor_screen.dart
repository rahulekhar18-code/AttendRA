import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utilities/date_utils.dart';
import '../../data/models/subject.dart';
import '../../data/models/timetable_slot.dart';
import '../../shared/providers/app_providers.dart';

class TimetableEditorScreen extends ConsumerStatefulWidget {
  const TimetableEditorScreen({super.key});

  @override
  ConsumerState<TimetableEditorScreen> createState() =>
      _TimetableEditorScreenState();
}

class _TimetableEditorScreenState extends ConsumerState<TimetableEditorScreen> {
  int _selectedWeekday = 1;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider).value;
    if (data == null || data.activeSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Timetable Editor')),
        body: const Center(child: Text('No active session.')),
      );
    }

    final daySlots = data.timetableSlots
        .where((s) => s.weekday == _selectedWeekday)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Scaffold(
      appBar: AppBar(title: const Text('Timetable Editor')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSlotDialog(
          context,
          data.activeSession!.id,
          data.subjects,
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Slot'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: List.generate(6, (i) {
                final day = i + 1;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(AppDateUtils.weekdayShort(day)),
                    selected: _selectedWeekday == day,
                    onSelected: (_) => setState(() => _selectedWeekday = day),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: daySlots.isEmpty
                ? Center(
                    child: Text(
                        'No timetable slots on ${AppDateUtils.weekdayFull(_selectedWeekday)}.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: daySlots.length,
                    itemBuilder: (context, idx) {
                      final slot = daySlots[idx];
                      final subj = data.subjectMap[slot.subjectId];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            '${subj?.shortName ?? "Unknown"} (${AppDateUtils.formatTimeRange12h(slot.startTime, slot.endTime)})',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${slot.slotType}${slot.room.isNotEmpty ? ' • ${slot.room}' : ''}'
                            '${slot.isExcluded ? ' • Excluded' : ''}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => ref
                                .read(appDataProvider.notifier)
                                .deleteTimetableSlot(slot.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddSlotDialog(
    BuildContext context,
    String sessionId,
    List<Subject> subjects,
  ) async {
    if (subjects.isEmpty) return;
    String subjectId = subjects.first.id;
    final startCtrl = TextEditingController(text: '10:00');
    final endCtrl = TextEditingController(text: '11:00');
    final roomCtrl = TextEditingController();
    String slotType = 'REGULAR';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
              'Add Slot (${AppDateUtils.weekdayFull(_selectedWeekday)})'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: subjectId,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: subjects
                      .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text('${s.shortName} — ${s.name}',
                                overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => subjectId = v);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Start (HH:mm)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: endCtrl,
                        decoration:
                            const InputDecoration(labelText: 'End (HH:mm)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: roomCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Room (optional)'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: slotType,
                  decoration: const InputDecoration(labelText: 'Slot Type'),
                  items: const ['REGULAR', 'RECESS', 'REMEDIAL', 'SPORTS_CLUB']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => slotType = v);
                  },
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
                final now = DateTime.now().toIso8601String();
                await ref.read(appDataProvider.notifier).saveTimetableSlot(
                      TimetableSlot(
                        id: const Uuid().v4(),
                        sessionId: sessionId,
                        subjectId: subjectId,
                        weekday: _selectedWeekday,
                        startTime: startCtrl.text.trim(),
                        endTime: endCtrl.text.trim(),
                        room: roomCtrl.text.trim(),
                        slotType: slotType,
                        isExcluded: slotType != 'REGULAR',
                        createdAt: now,
                        updatedAt: now,
                      ),
                    );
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
