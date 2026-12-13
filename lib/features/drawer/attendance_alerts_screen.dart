import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../../services/attendance_engine.dart';
import '../../services/prediction_engine.dart';
import '../../shared/providers/app_providers.dart';

class AttendanceAlertsScreen extends ConsumerWidget {
  const AttendanceAlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    if (data == null || data.activeSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Attendance Alerts')),
        body: const Center(child: Text('No active session.')),
      );
    }

    final minTarget = data.activeSession!.minAttendancePercent;
    final todayIso = AppDateUtils.toIsoDate(DateTime.now());
    final alerts = <Widget>[];

    for (final subj in data.activeSubjects) {
      final subjLecs =
          data.lectures.where((l) => l.subjectId == subj.id).toList();
      final summary = AttendanceEngine.calculateSummary(
        subjLecs,
        thresholds: data.settings.markThresholds,
        upToDateIso: todayIso,
      );
      final remaining = subjLecs
          .where((l) =>
              l.date.compareTo(todayIso) > 0 &&
              !l.isCancelled &&
              !l.isRescheduled &&
              l.conducted &&
              l.attendanceStatus == AttendanceStatus.pending)
          .length;

      final pred = PredictionEngine.predictForTarget(
        present: summary.presentCount,
        absent: summary.absentCount,
        remainingEligible: remaining,
        targetPercent: minTarget,
      );

      final pct = summary.attendancePercentage;
      if (pct != null && pct < minTarget) {
        alerts.add(Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              pred.isAchievable ? Icons.warning_amber : Icons.error_outline,
              color: AppColors.absent,
            ),
            title: Text('${subj.shortName}: ${pct.toStringAsFixed(2)}% (Below ${minTarget.toInt()}%)'),
            subtitle: Text(pred.explanation),
          ),
        ));
      } else if (pct != null && pct < minTarget + 5) {
        alerts.add(Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.pending),
            title: Text('${subj.shortName}: ${pct.toStringAsFixed(2)}% (Approaching limit)'),
            subtitle: Text(pred.explanation),
          ),
        ));
      }

      if (summary.pendingCount > 0) {
        alerts.add(Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading:
                const Icon(Icons.pending_actions, color: AppColors.pending),
            title: Text('${subj.shortName}: ${summary.pendingCount} pending record(s)'),
            subtitle: const Text('Mark attendance on the Calendar tab.'),
          ),
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Alerts')),
      body: alerts.isEmpty
          ? const Center(
              child: Text('All subjects are healthy with no pending records!'),
            )
          : ListView(padding: const EdgeInsets.all(12), children: alerts),
    );
  }
}
