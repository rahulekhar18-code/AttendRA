import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilities/date_utils.dart';
import '../../shared/providers/app_providers.dart';

class SessionSettingsScreen extends ConsumerStatefulWidget {
  const SessionSettingsScreen({super.key});

  @override
  ConsumerState<SessionSettingsScreen> createState() =>
      _SessionSettingsScreenState();
}

class _SessionSettingsScreenState extends ConsumerState<SessionSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider).value;
    final session = data?.activeSession;
    if (data == null || session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Session Settings')),
        body: const Center(child: Text('No active session.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Session Settings')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Active Session',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('College: ${data.collegeProfile?.collegeName ?? "YCCE"}'),
                  Text('Department: ${data.collegeProfile?.department ?? "IT"}'),
                  Text(
                      'Session: ${session.sessionName} • Sem ${session.semester} (${session.section})'),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Teaching Start Date'),
                    subtitle: Text(session.teachingStartDate),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            AppDateUtils.fromIsoDate(session.teachingStartDate),
                        firstDate: DateTime(2025),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        await ref.read(appDataProvider.notifier).updateSession(
                              session.copyWith(
                                teachingStartDate:
                                    AppDateUtils.toIsoDate(picked),
                                updatedAt: DateTime.now().toIso8601String(),
                              ),
                            );
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Last Teaching / Computation Date'),
                    subtitle: Text(session.teachingEndDate),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            AppDateUtils.fromIsoDate(session.teachingEndDate),
                        firstDate: DateTime(2025),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        await ref.read(appDataProvider.notifier).updateSession(
                              session.copyWith(
                                teachingEndDate: AppDateUtils.toIsoDate(picked),
                                updatedAt: DateTime.now().toIso8601String(),
                              ),
                            );
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                      'Minimum Attendance: ${session.minAttendancePercent.toInt()}%'),
                  Slider(
                    value: session.minAttendancePercent,
                    min: 50,
                    max: 95,
                    divisions: 9,
                    onChanged: (val) {
                      ref.read(appDataProvider.notifier).updateSession(
                            session.copyWith(
                              minAttendancePercent: val,
                              updatedAt: DateTime.now().toIso8601String(),
                            ),
                          );
                    },
                  ),
                  const SizedBox(height: 6),
                  const Text('Regular Working Days:'),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: List.generate(7, (i) {
                      final day = i + 1;
                      final selected =
                          session.regularWorkingDays.contains(day);
                      return FilterChip(
                        label: Text(AppDateUtils.weekdayShort(day)),
                        selected: selected,
                        onSelected: (sel) {
                          final days = List<int>.from(session.regularWorkingDays);
                          if (sel && !days.contains(day)) {
                            days.add(day);
                          } else if (!sel && days.length > 1) {
                            days.remove(day);
                          }
                          days.sort();
                          ref.read(appDataProvider.notifier).updateSession(
                                session.copyWith(
                                  regularWorkingDays: days,
                                  updatedAt: DateTime.now().toIso8601String(),
                                ),
                              );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          if (data.sessions.length > 1) ...[
            const SizedBox(height: 14),
            Text('Switch Session',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            ...data.sessions.map((s) => ListTile(
                  title: Text('${s.sessionName} • Sem ${s.semester} (${s.section})'),
                  trailing: s.id == session.id
                      ? const Icon(Icons.check_circle)
                      : null,
                  onTap: () =>
                      ref.read(appDataProvider.notifier).switchSession(s.id),
                )),
          ],
        ],
      ),
    );
  }
}
