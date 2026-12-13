import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../../data/models/lecture_instance.dart';
import '../../services/attendance_engine.dart';
import '../../services/prediction_engine.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/status_badge.dart';
import 'widgets/attendance_summary_card.dart';
import 'widgets/extra_lecture_sheet.dart';
import 'widgets/lecture_entry_sheet.dart';
import 'widgets/monthly_calendar_grid.dart';

class CalendarScreen extends ConsumerWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenDetailsSearch;

  const CalendarScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onOpenDetailsSearch,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(appDataProvider);
    final selectedSubjectId = ref.watch(selectedSubjectFilterProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final focusedMonth = ref.watch(focusedMonthProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: onOpenDrawer,
          tooltip: 'Menu',
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/attendra_icon.png',
                width: 28,
                height: 28,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                AppConstants.appName,
                style: TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          dataAsync.maybeWhen(
            data: (data) => _SubjectFilterDropdown(
              selectedSubjectId: selectedSubjectId,
              data: data,
              onChanged: (id) =>
                  ref.read(selectedSubjectFilterProvider.notifier).set(id),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search lecture journal',
            onPressed: onOpenDetailsSearch,
          ),
        ],
      ),
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (data) {
          final session = data.activeSession;
          if (session == null) {
            return const Center(
              child: Text('No active session. Open drawer to create one.'),
            );
          }

          final filteredLectures = selectedSubjectId == null
              ? data.lectures
              : data.lectures
                  .where((l) => l.subjectId == selectedSubjectId)
                  .toList();

          final todayIso = AppDateUtils.toIsoDate(DateTime.now());
          final summary = AttendanceEngine.calculateSummary(
            filteredLectures,
            thresholds: data.settings.markThresholds,
            upToDateIso: todayIso,
          );

          final remainingEligible = filteredLectures
              .where((l) =>
                  l.date.compareTo(todayIso) > 0 &&
                  !l.isCancelled &&
                  !l.isRescheduled &&
                  l.conducted &&
                  l.attendanceStatus == AttendanceStatus.pending)
              .length;

          final milestone = PredictionEngine.predictNextMarksMilestone(
            present: summary.presentCount,
            absent: summary.absentCount,
            remainingEligible: remainingEligible,
            thresholds: data.settings.markThresholds,
          );

          final lecturesByDate = <String, List<LectureInstance>>{};
          for (final lec in filteredLectures) {
            lecturesByDate.putIfAbsent(lec.date, () => []).add(lec);
          }

          final selectedIso = AppDateUtils.toIsoDate(selectedDate);
          final selectedDayLectures =
              lecturesByDate[selectedIso] ?? const <LectureInstance>[];
          final daySummary = AttendanceEngine.calculateSummary(
            selectedDayLectures,
            thresholds: data.settings.markThresholds,
          );

          final dayEvents = data.academicEvents
              .where((e) =>
                  selectedIso.compareTo(e.startDate) >= 0 &&
                  selectedIso.compareTo(e.endDate) <= 0)
              .toList();
          final dayHolidays =
              data.holidays.where((h) => h.date == selectedIso).toList();

          final scopeLabel = selectedSubjectId == null
              ? 'All Subjects • Sem ${session.semester} (${session.section})'
              : '${data.subjectMap[selectedSubjectId]?.shortName ?? "Subject"} • ${data.subjectMap[selectedSubjectId]?.name ?? ""}';

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: child,
                  ),
                  child: AttendanceSummaryCard(
                    key: ValueKey(selectedSubjectId ?? 'all'),
                    summary: summary,
                    scopeLabel: scopeLabel,
                    minTarget: session.minAttendancePercent,
                  ),
                ),
                // Month selector
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () {
                          ref.read(focusedMonthProvider.notifier).set(
                                DateTime(focusedMonth.year,
                                    focusedMonth.month - 1, 1),
                              );
                        },
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            AppDateUtils.formatMonthYear(focusedMonth),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final now = DateTime.now();
                          ref.read(focusedMonthProvider.notifier).set(now);
                          ref.read(selectedDateProvider.notifier).set(now);
                        },
                        child: const Text('Today'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () {
                          ref.read(focusedMonthProvider.notifier).set(
                                DateTime(focusedMonth.year,
                                    focusedMonth.month + 1, 1),
                              );
                        },
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) {
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.04, 0),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    );
                  },
                  child: MonthlyCalendarGrid(
                    key: ValueKey('${focusedMonth.year}-${focusedMonth.month}'),
                    focusedMonth: focusedMonth,
                    selectedDate: selectedDate,
                    regularWorkingDays: session.regularWorkingDays,
                    lecturesByDate: lecturesByDate,
                    holidayDates: {for (final h in data.holidays) h.date},
                    events: data.academicEvents,
                    onSelectDate: (dt) =>
                        ref.read(selectedDateProvider.notifier).set(dt),
                  ),
                ),
                // Quick insights bar
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            AppDateUtils.formatDayDate(selectedDate),
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Lectures: ${selectedDayLectures.length} | P:${daySummary.presentCount} A:${daySummary.absentCount} Pen:${daySummary.pendingCount}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (dayHolidays.isNotEmpty) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.absent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.absent.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.celebration_rounded,
                                size: 14,
                                color: AppColors.absent,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Govt Holiday: ${dayHolidays.map((h) => h.name).join(', ')}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.absent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      Text(
                        milestone.message,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: milestone.isReachable
                                  ? Theme.of(context).colorScheme.primary
                                  : AppColors.absent,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                // Samsung Calendar-style "+ Add on [Date]" header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Schedule • ${AppDateUtils.formatShortDate(selectedDate)}',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => ExtraLectureSheet(
                              dateIso: selectedIso,
                              subjects: data.activeSubjects,
                            ),
                          );
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(
                            'Add on ${AppDateUtils.formatShortDate(selectedDate)}'),
                      ),
                    ],
                  ),
                ),
                // Holidays / Events on selected date
                for (final h in dayHolidays)
                  Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.beach_access,
                          color: AppColors.academicEvent),
                      title: Text('Holiday: ${h.name}'),
                    ),
                  ),
                for (final ev in dayEvents)
                  Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.event_note,
                          color: AppColors.academicEvent),
                      title: Text(ev.title),
                      subtitle: Text(ev.blocksTeaching
                          ? '${ev.category} • Teaching Suspended'
                          : ev.category),
                    ),
                  ),
                if (selectedDayLectures.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No lectures scheduled on ${AppDateUtils.formatShortDate(selectedDate)}.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ),
                  )
                else
                  ...selectedDayLectures.map((lec) {
                    final subj = data.subjectMap[lec.subjectId];
                    if (subj == null) return const SizedBox.shrink();
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => LectureEntrySheet(
                              lecture: lec,
                              subject: subj,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 5,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Color(subj.colorValue),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${subj.shortName} • ${subj.name}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 14),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (lec.isExtraLike)
                                              Container(
                                                margin: const EdgeInsets.only(
                                                    left: 6),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.extra
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  lec.lectureType.value,
                                                  style: const TextStyle(
                                                      fontSize: 10,
                                                      color: AppColors.extra,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          AppDateUtils.formatTimeRange12h(
                                              lec.startTime, lec.endTime),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(lecture: lec),
                                ],
                              ),
                              if (!lec.isRescheduled) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  alignment: WrapAlignment.end,
                                  children: [
                                    _quickActionChip(
                                      label: 'Present',
                                      icon: Icons.check_circle_outline,
                                      color: AppColors.present,
                                      selected: lec.conducted &&
                                          !lec.isCancelled &&
                                          lec.attendanceStatus ==
                                              AttendanceStatus.present,
                                      onTap: () => ref
                                          .read(appDataProvider.notifier)
                                          .updateLectureAttendance(
                                            lecture: lec,
                                            conducted: true,
                                            status: AttendanceStatus.present,
                                          ),
                                    ),
                                    _quickActionChip(
                                      label: 'Absent',
                                      icon: Icons.cancel_outlined,
                                      color: AppColors.absent,
                                      selected: lec.conducted &&
                                          !lec.isCancelled &&
                                          lec.attendanceStatus ==
                                              AttendanceStatus.absent,
                                      onTap: () => ref
                                          .read(appDataProvider.notifier)
                                          .updateLectureAttendance(
                                            lecture: lec,
                                            conducted: true,
                                            status: AttendanceStatus.absent,
                                          ),
                                    ),
                                    _quickActionChip(
                                      label: 'No Class',
                                      icon: Icons.block,
                                      color: AppColors.cancelled,
                                      selected: lec.isCancelled || !lec.conducted,
                                      onTap: () => ref
                                          .read(appDataProvider.notifier)
                                          .updateLectureAttendance(
                                            lecture: lec,
                                            conducted: false,
                                            status:
                                                AttendanceStatus.notApplicable,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
  Widget _quickActionChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: selected ? Colors.white : color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectFilterDropdown extends StatelessWidget {
  final String? selectedSubjectId;
  final AppDataState data;
  final ValueChanged<String?> onChanged;

  const _SubjectFilterDropdown({
    required this.selectedSubjectId,
    required this.data,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final validId = data.activeSubjects.any((s) => s.id == selectedSubjectId)
        ? selectedSubjectId
        : null;
    return DropdownButtonHideUnderline(
      child: DropdownButton<String?>(
        value: validId,
        isDense: true,
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('All Subjects', style: TextStyle(fontSize: 13)),
          ),
          ...data.activeSubjects.map(
            (s) => DropdownMenuItem<String?>(
              value: s.id,
              child: Text(s.shortName, style: const TextStyle(fontSize: 13)),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
