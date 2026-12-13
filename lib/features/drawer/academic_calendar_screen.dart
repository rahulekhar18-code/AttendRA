import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utilities/date_utils.dart';
import '../../data/models/academic_event.dart';
import '../../data/models/holiday.dart';
import '../../shared/providers/app_providers.dart';

class AcademicCalendarScreen extends ConsumerWidget {
  const AcademicCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    if (data == null || data.activeSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Academic Calendar')),
        body: const Center(child: Text('No active session.')),
      );
    }
    final sessionId = data.activeSession!.id;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Academic Calendar'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Events & Exams'),
              Tab(text: 'Holidays'),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (ctx) => FloatingActionButton.extended(
            onPressed: () {
              final tabIdx = DefaultTabController.of(ctx).index;
              if (tabIdx == 0) {
                _showAddEventDialog(context, ref, sessionId);
              } else {
                _showAddHolidayDialog(context, ref, sessionId);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: data.academicEvents.length,
              itemBuilder: (context, idx) {
                final ev = data.academicEvents[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(ev.title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${ev.startDate} to ${ev.endDate} • ${ev.category}'
                      '${ev.blocksTeaching ? ' • Blocks Teaching' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(ev.blocksTeaching
                              ? Icons.block
                              : Icons.event_available),
                          tooltip: 'Toggle blocks teaching',
                          onPressed: () {
                            ref.read(appDataProvider.notifier).saveAcademicEvent(
                                  ev.copyWith(
                                    blocksTeaching: !ev.blocksTeaching,
                                    updatedAt:
                                        DateTime.now().toIso8601String(),
                                  ),
                                );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => ref
                              .read(appDataProvider.notifier)
                              .deleteAcademicEvent(ev.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: data.holidays.length,
              itemBuilder: (context, idx) {
                final h = data.holidays[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(h.name),
                    subtitle: Text(h.date),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(appDataProvider.notifier)
                          .deleteHoliday(h.id),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddEventDialog(
      BuildContext context, WidgetRef ref, String sessionId) async {
    final titleCtrl = TextEditingController();
    String start = AppDateUtils.toIsoDate(DateTime.now());
    String end = start;
    String category = 'OTHER';
    bool blocksTeaching = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Academic Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Event Title'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const ['EXAM', 'FEST', 'SEMINAR', 'DEADLINE', 'OTHER']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => category = v);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Start: $start'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: AppDateUtils.fromIsoDate(start),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (d != null) {
                      setState(() {
                        start = AppDateUtils.toIsoDate(d);
                        if (end.compareTo(start) < 0) end = start;
                      });
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('End: $end'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: AppDateUtils.fromIsoDate(end),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (d != null) {
                      setState(() => end = AppDateUtils.toIsoDate(d));
                    }
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Blocks Teaching (No-Class)?'),
                  value: blocksTeaching,
                  onChanged: (v) => setState(() => blocksTeaching = v),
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
                if (titleCtrl.text.trim().isEmpty) return;
                final now = DateTime.now().toIso8601String();
                await ref.read(appDataProvider.notifier).saveAcademicEvent(
                      AcademicEvent(
                        id: const Uuid().v4(),
                        sessionId: sessionId,
                        title: titleCtrl.text.trim(),
                        startDate: start,
                        endDate: end,
                        category: category,
                        blocksTeaching: blocksTeaching,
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

  Future<void> _showAddHolidayDialog(
      BuildContext context, WidgetRef ref, String sessionId) async {
    final nameCtrl = TextEditingController();
    String date = AppDateUtils.toIsoDate(DateTime.now());

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Holiday'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Holiday Name'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Date: $date'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: AppDateUtils.fromIsoDate(date),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2030),
                  );
                  if (d != null) {
                    setState(() => date = AppDateUtils.toIsoDate(d));
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await ref.read(appDataProvider.notifier).saveHoliday(
                      Holiday(
                        id: const Uuid().v4(),
                        sessionId: sessionId,
                        date: date,
                        name: nameCtrl.text.trim(),
                        createdAt: DateTime.now().toIso8601String(),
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
