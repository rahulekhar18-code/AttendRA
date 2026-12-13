import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../../services/attendance_engine.dart';
import '../../services/prediction_engine.dart';
import '../../shared/providers/app_providers.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenDrawer;

  const CalculatorScreen({super.key, required this.onOpenDrawer});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  String? _selectedSubjectId;
  double _targetPercent = 75.0;

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(appDataProvider);
    final simChoices = ref.watch(simulatorChoicesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('What-If Simulator',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: () =>
                ref.read(simulatorChoicesProvider.notifier).reset(),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Reset'),
          ),
        ],
      ),
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (data) {
          final session = data.activeSession;
          if (session == null) {
            return const Center(child: Text('No active session.'));
          }

          final activeSubjects = data.activeSubjects;
          if (_selectedSubjectId != null &&
              !activeSubjects.any((s) => s.id == _selectedSubjectId)) {
            _selectedSubjectId = null;
          }

          final scopedLectures = _selectedSubjectId == null
              ? data.lectures
              : data.lectures
                  .where((l) => l.subjectId == _selectedSubjectId)
                  .toList();

          final todayIso = AppDateUtils.toIsoDate(DateTime.now());
          final currentSummary = AttendanceEngine.calculateSummary(
            scopedLectures,
            thresholds: data.settings.markThresholds,
            upToDateIso: todayIso,
          );

          // Eligible future lectures: date > today (or pending today/future), not cancelled, not rescheduled
          final futureEligible = scopedLectures
              .where((l) =>
                  l.date.compareTo(todayIso) >= 0 &&
                  !l.isCancelled &&
                  !l.isRescheduled &&
                  l.conducted &&
                  l.attendanceStatus == AttendanceStatus.pending)
              .toList()
            ..sort((a, b) {
              final c = a.date.compareTo(b.date);
              return c != 0 ? c : a.startTime.compareTo(b.startTime);
            });

          int simPresent = 0;
          int simAbsent = 0;
          for (final lec in futureEligible) {
            final choice = simChoices[lec.id];
            if (choice == true) simPresent++;
            if (choice == false) simAbsent++;
          }

          final projPresent = currentSummary.presentCount + simPresent;
          final projAbsent = currentSummary.absentCount + simAbsent;
          final projDenom = projPresent + projAbsent;
          final double? projPct =
              projDenom == 0 ? null : (projPresent / projDenom) * 100.0;
          final projMarks = projPct == null
              ? 0
              : AttendanceEngine.calculateMarks(
                  projPct, data.settings.markThresholds);
          final isSafe =
              projPct != null && projPct >= session.minAttendancePercent;

          final prediction = PredictionEngine.predictForTarget(
            present: currentSummary.presentCount,
            absent: currentSummary.absentCount,
            remainingEligible: futureEligible.length,
            targetPercent: _targetPercent,
          );

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // Disclaimer banner
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.extra.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.science_outlined,
                        size: 18, color: AppColors.extra),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Simulation mode: changes here never modify your actual Page 1 attendance.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Subject Selector
              DropdownButtonFormField<String?>(
                initialValue: _selectedSubjectId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Select Subject',
                  prefixIcon: Icon(Icons.book_outlined),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Subjects (Overall)'),
                  ),
                  ...activeSubjects.map(
                    (s) => DropdownMenuItem<String?>(
                      value: s.id,
                      child: Text('${s.shortName} — ${s.name}',
                          overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (val) => setState(() => _selectedSubjectId = val),
              ),
              const SizedBox(height: 10),
              // Live Projected Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _statBox(
                              context,
                              'Current',
                              currentSummary.attendancePercentage == null
                                  ? 'N/A'
                                  : '${currentSummary.attendancePercentage!.toStringAsFixed(2)}%',
                              '${currentSummary.presentCount}/${currentSummary.markedCount} • ${currentSummary.marks}/5 marks',
                              Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statBox(
                              context,
                              'Projected',
                              projPct == null
                                  ? 'N/A'
                                  : '${projPct.toStringAsFixed(2)}%',
                              '$projPresent/$projDenom • $projMarks/5 marks',
                              projPct == null
                                  ? Theme.of(context).colorScheme.onSurface
                                  : (isSafe
                                      ? AppColors.present
                                      : AppColors.absent),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          Text('Sim Present: +$simPresent',
                              style: const TextStyle(
                                  color: AppColors.present,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12)),
                          Text('Sim Absent: +$simAbsent',
                              style: const TextStyle(
                                  color: AppColors.absent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12)),
                          Text(
                              'Min Required: ${session.minAttendancePercent.toStringAsFixed(0)}%',
                              style: const TextStyle(fontSize: 12)),
                          Text(
                            projPct == null
                                ? 'Status: No data'
                                : (isSafe ? 'Status: SAFE' : 'Status: BELOW TARGET'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: projPct == null
                                  ? Colors.grey
                                  : (isSafe
                                      ? AppColors.present
                                      : AppColors.absent),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Target Calculator Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Target Calculator (${_targetPercent.toStringAsFixed(0)}%)',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${futureEligible.length} remaining',
                              style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [75.0, 80.0, 85.0, 90.0, 95.0].map((t) {
                          return ChoiceChip(
                            label: Text('${t.toInt()}%'),
                            selected: (_targetPercent - t).abs() < 0.1,
                            onSelected: (_) =>
                                setState(() => _targetPercent = t),
                          );
                        }).toList(),
                      ),
                      Slider(
                        value: _targetPercent,
                        min: 50,
                        max: 100,
                        divisions: 50,
                        label: '${_targetPercent.toInt()}%',
                        onChanged: (v) => setState(() => _targetPercent = v),
                      ),
                      Text(
                        prediction.explanation,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: prediction.isAchievable
                              ? AppColors.present
                              : AppColors.absent,
                        ),
                      ),
                      if (prediction.maxPossibleAttendance != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Attend-All Max Possible: ${prediction.maxPossibleAttendance!.toStringAsFixed(2)}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Future Eligible Lectures (${futureEligible.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      final allYes = {
                        for (final l in futureEligible) l.id: true
                      };
                      ref
                          .read(simulatorChoicesProvider.notifier)
                          .setAll(allYes);
                    },
                    child: const Text('Attend All'),
                  ),
                ],
              ),
              if (futureEligible.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text('No remaining future eligible lectures.'),
                  ),
                )
              else
                ...futureEligible.map((lec) {
                  final subj = data.subjectMap[lec.subjectId];
                  if (subj == null) return const SizedBox.shrink();
                  final choice = simChoices[lec.id];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${subj.shortName} • ${lec.date}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                ),
                                Text(
                                  AppDateUtils.formatTimeRange12h(
                                      lec.startTime, lec.endTime),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          ToggleButtons(
                            isSelected: [
                              choice == true,
                              choice == false,
                            ],
                            onPressed: (index) {
                              final tapped = index == 0;
                              final nextVal = choice == tapped ? null : tapped;
                              ref
                                  .read(simulatorChoicesProvider.notifier)
                                  .setChoice(lec.id, nextVal);
                            },
                            borderRadius: BorderRadius.circular(8),
                            constraints: const BoxConstraints(
                                minHeight: 32, minWidth: 48),
                            selectedColor: Colors.white,
                            fillColor: choice == true
                                ? AppColors.present
                                : AppColors.absent,
                            children: const [
                              Text('YES', style: TextStyle(fontSize: 11)),
                              Text('NO', style: TextStyle(fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  Widget _statBox(BuildContext context, String label, String value,
      String subtitle, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(subtitle, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
