import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../../services/attendance_engine.dart';
import '../../shared/providers/app_providers.dart';

class AttendanceOverviewScreen extends ConsumerWidget {
  const AttendanceOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    if (data == null || data.activeSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Attendance Overview')),
        body: const Center(child: Text('No active session.')),
      );
    }

    final todayIso = AppDateUtils.toIsoDate(DateTime.now());
    final minTarget = data.activeSession!.minAttendancePercent;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Overview')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: data.activeSubjects.length,
        itemBuilder: (context, idx) {
          final subj = data.activeSubjects[idx];
          final subjLectures =
              data.lectures.where((l) => l.subjectId == subj.id).toList();
          final summary = AttendanceEngine.calculateSummary(
            subjLectures,
            thresholds: data.settings.markThresholds,
            upToDateIso: todayIso,
          );
          final remaining = subjLectures
              .where((l) =>
                  l.date.compareTo(todayIso) > 0 &&
                  !l.isCancelled &&
                  !l.isRescheduled &&
                  l.conducted &&
                  l.attendanceStatus == AttendanceStatus.pending)
              .length;
          final pct = summary.attendancePercentage;
          final color = pct == null
              ? Colors.grey
              : (pct >= minTarget ? AppColors.present : AppColors.absent);

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${subj.shortName} • ${subj.name}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        pct == null ? 'No data' : '${pct.toStringAsFixed(2)}%',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text('Ratio: ${summary.presentCount}/${summary.markedCount}'),
                      Text('Marks: ${summary.marks}/5'),
                      Text('Pending: ${summary.pendingCount}'),
                      Text('Remaining: $remaining'),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
