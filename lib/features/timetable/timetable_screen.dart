import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/app_theme.dart';
import '../../core/constants/ycce_presets.dart';
import '../../core/utilities/date_utils.dart';
import '../../data/models/subject.dart';
import '../../data/models/timetable_slot.dart';
import '../../shared/providers/app_providers.dart';

class _PeriodColumn {
  final int startHour;
  final int endHour;
  final String startHhMm;
  final String endHhMm;

  const _PeriodColumn({
    required this.startHour,
    required this.endHour,
    required this.startHhMm,
    required this.endHhMm,
  });

  String get shortLabel => '${_fmtHour(startHour)}–${_fmtHour(endHour)}';

  String get amPmTag =>
      endHour < 12 ? 'AM' : (startHour >= 12 ? 'PM' : 'AM–PM');

  static String _fmtHour(int h) {
    final h12 = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$h12';
  }
}

const List<_PeriodColumn> _periods = [
  _PeriodColumn(startHour: 9, endHour: 10, startHhMm: '09:00', endHhMm: '10:00'),
  _PeriodColumn(startHour: 10, endHour: 11, startHhMm: '10:00', endHhMm: '11:00'),
  _PeriodColumn(startHour: 11, endHour: 12, startHhMm: '11:00', endHhMm: '12:00'),
  _PeriodColumn(startHour: 12, endHour: 13, startHhMm: '12:00', endHhMm: '13:00'),
  _PeriodColumn(startHour: 13, endHour: 14, startHhMm: '13:00', endHhMm: '14:00'),
  _PeriodColumn(startHour: 14, endHour: 15, startHhMm: '14:00', endHhMm: '15:00'),
  _PeriodColumn(startHour: 15, endHour: 16, startHhMm: '15:00', endHhMm: '16:00'),
  _PeriodColumn(startHour: 16, endHour: 17, startHhMm: '16:00', endHhMm: '17:00'),
];

class _DisplaySlot {
  final TimetableSlot? userSlot;
  final int weekday;
  final String startTime;
  final String endTime;
  final String subjectName;
  final String subjectShort;
  final String subjectCode;
  final Color color;
  final bool isLab;
  final String room;
  final String? batchGroup;
  final bool isExcluded;

  const _DisplaySlot({
    this.userSlot,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    required this.subjectName,
    required this.subjectShort,
    required this.subjectCode,
    required this.color,
    required this.isLab,
    required this.room,
    this.batchGroup,
    required this.isExcluded,
  });

  int get startHour => _parseHour(startTime);
  int get endHour {
    final h = _parseHour(endTime);
    final m = _parseMinute(endTime);
    return m > 0 ? h + 1 : h;
  }

  int get spanColumns {
    final diff = endHour - startHour;
    return diff >= 2 ? 2 : 1;
  }

  static int _parseHour(String hhMm) {
    final parts = hhMm.split(':');
    return int.tryParse(parts.first) ?? 9;
  }

  static int _parseMinute(String hhMm) {
    final parts = hhMm.split(':');
    return parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
  }
}

class TimetableScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenDrawer;

  const TimetableScreen({super.key, required this.onOpenDrawer});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  String? _branch;
  String? _semester;
  String? _section;
  String? _batchFilter; // 'ALL', 'B1', 'B2', 'B3', 'B4'

  final ScrollController _headerHScroll = ScrollController();
  final ScrollController _bodyHScroll = ScrollController();
  bool _syncingScroll = false;

  @override
  void initState() {
    super.initState();
    _headerHScroll.addListener(() {
      if (_syncingScroll || !_bodyHScroll.hasClients) return;
      _syncingScroll = true;
      _bodyHScroll.jumpTo(_headerHScroll.offset);
      _syncingScroll = false;
    });
    _bodyHScroll.addListener(() {
      if (_syncingScroll || !_headerHScroll.hasClients) return;
      _syncingScroll = true;
      _headerHScroll.jumpTo(_bodyHScroll.offset);
      _syncingScroll = false;
    });
  }

  @override
  void dispose() {
    _headerHScroll.dispose();
    _bodyHScroll.dispose();
    super.dispose();
  }

  String _detectUserBranch(AppDataState data) {
    final dept = (data.collegeProfile?.department ?? '').toUpperCase();
    return (dept.contains('CSD') || dept.contains('DESIGN')) ? 'CSD' : 'IT';
  }

  void _initDefaultsIfNeeded(AppDataState data) {
    final session = data.activeSession;
    _branch ??= _detectUserBranch(data);
    _semester ??= session?.semester ?? 'VI';
    _section ??= session?.section ?? 'B';
    _batchFilter ??= data.studentProfile?.batch ?? 'B1';
  }

  void _resetToMyClass(AppDataState data) {
    final session = data.activeSession;
    setState(() {
      _branch = _detectUserBranch(data);
      _semester = session?.semester ?? 'VI';
      _section = session?.section ?? 'B';
      _batchFilter = data.studentProfile?.batch ?? 'B1';
    });
  }

  bool _matchesBatch(String? slotBatchGroup, String? filterBatch) {
    if (filterBatch == null || filterBatch == 'ALL') return true;
    if (slotBatchGroup == null || slotBatchGroup.trim().isEmpty) return true;
    final tokens = slotBatchGroup
        .split(',')
        .map((e) => e.trim().toUpperCase())
        .where((e) => e.isNotEmpty);
    return tokens.contains(filterBatch.trim().toUpperCase());
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(appDataProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text(
          'Timetable',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          dataAsync.maybeWhen(
            data: (data) {
              _initDefaultsIfNeeded(data);
              final session = data.activeSession;
              final myBranch = _detectUserBranch(data);
              final myBatch = data.studentProfile?.batch ?? 'B1';
              final isDefault = session != null &&
                  _branch == myBranch &&
                  _semester == session.semester &&
                  _section == session.section &&
                  _batchFilter == myBatch;
              if (isDefault) return const SizedBox.shrink();
              return TextButton.icon(
                onPressed: () => _resetToMyClass(data),
                icon: const Icon(Icons.my_location_rounded, size: 16),
                label: const Text('My Class'),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (data) {
          _initDefaultsIfNeeded(data);
          final session = data.activeSession;
          final myBranch = _detectUserBranch(data);

          final isViewingMyClass = session != null &&
              _branch == myBranch &&
              _semester == session.semester &&
              _section == session.section;

          final matchingPresets = YccePresets.presets
              .where((p) => p.branch == _branch && p.semester == _semester)
              .toList();
          final availableSections = matchingPresets.isEmpty
              ? const ['A']
              : matchingPresets.map((p) => p.section).toList();
          if (!availableSections.contains(_section)) {
            _section = availableSections.first;
          }

          final selectedPreset = YccePresets.presets.firstWhere(
            (p) =>
                p.branch == _branch &&
                p.semester == _semester &&
                p.section == _section,
            orElse: () => YccePresets.presets.first,
          );

          final List<_DisplaySlot> allSlots;
          if (isViewingMyClass) {
            allSlots = data.timetableSlots
                .where((s) => _matchesBatch(s.batchGroup, _batchFilter))
                .map((s) {
              final subj = data.subjectMap[s.subjectId];
              return _DisplaySlot(
                userSlot: s,
                weekday: s.weekday,
                startTime: s.startTime,
                endTime: s.endTime,
                subjectName: subj?.name ?? 'Unknown',
                subjectShort: subj?.shortName ?? 'SUBJ',
                subjectCode: subj?.code ?? '',
                color: Color(subj?.colorValue ?? 0xFF4338CA),
                isLab: subj?.isLab ?? false,
                room: s.room,
                batchGroup: s.batchGroup,
                isExcluded: s.isExcluded || (subj?.isExcluded ?? false),
              );
            }).toList();
          } else {
            final presetSubjMap = {
              for (final s in selectedPreset.subjects) s.shortName: s,
            };
            allSlots = selectedPreset.slots
                .where((s) => _matchesBatch(s.batchGroup, _batchFilter))
                .map((s) {
              final subj = presetSubjMap[s.subjectShortName];
              return _DisplaySlot(
                weekday: s.weekday,
                startTime: s.startTime,
                endTime: s.endTime,
                subjectName: subj?.name ?? s.subjectShortName,
                subjectShort: s.subjectShortName,
                subjectCode: subj?.code ?? '',
                color: Color(subj?.colorValue ?? 0xFF4338CA),
                isLab: subj?.isLab ?? false,
                room: s.room,
                batchGroup: s.batchGroup,
                isExcluded: s.isExcluded || (subj?.isExcluded ?? false),
              );
            }).toList();
          }

          return Column(
            children: [
              _FilterControlHeader(
                branch: _branch!,
                semester: _semester!,
                section: _section!,
                batchFilter: _batchFilter!,
                availableSections: availableSections,
                isViewingMyClass: isViewingMyClass,
                userBatch: data.studentProfile?.batch ?? 'B1',
                onBranchChanged: (val) => setState(() => _branch = val),
                onSemesterChanged: (val) => setState(() => _semester = val),
                onSectionChanged: (val) => setState(() => _section = val),
                onBatchChanged: (val) => setState(() => _batchFilter = val),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.025),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: _TimetableGridTable(
                    key: ValueKey(
                      '${_branch}_${_semester}_${_section}_${_batchFilter}_${allSlots.length}',
                    ),
                    slots: allSlots,
                    recessStartByWeekday: selectedPreset.recessStartByWeekday,
                    isViewingMyClass: isViewingMyClass,
                    headerHScroll: _headerHScroll,
                    bodyHScroll: _bodyHScroll,
                    onSlotTap: (slot) => _showSlotDetailsSheet(
                      context,
                      slot: slot,
                      isViewingMyClass: isViewingMyClass,
                    ),
                    onEmptyCellTap: isViewingMyClass
                        ? (weekday, period) => _showAddSlotDialog(
                              context,
                              data,
                              weekday: weekday,
                              startTime: period.startHhMm,
                              endTime: period.endHhMm,
                            )
                        : null,
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: dataAsync.maybeWhen(
        data: (data) {
          _initDefaultsIfNeeded(data);
          final session = data.activeSession;
          final myBranch = _detectUserBranch(data);
          final isViewingMyClass = session != null &&
              _branch == myBranch &&
              _semester == session.semester &&
              _section == session.section;
          if (!isViewingMyClass || data.subjects.isEmpty) {
            return null;
          }
          return FloatingActionButton.extended(
            onPressed: () => _showAddSlotDialog(context, data),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Slot'),
          );
        },
        orElse: () => null,
      ),
    );
  }

  void _showSlotDetailsSheet(
    BuildContext context, {
    required _DisplaySlot slot,
    required bool isViewingMyClass,
  }) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 44,
                      decoration: BoxDecoration(
                        color: slot.color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                slot.subjectShort,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (slot.isLab) ...[
                                const SizedBox(width: 8),
                                _PillBadge(
                                  text: 'LAB',
                                  color: AppColors.secondary,
                                ),
                              ],
                              if (slot.batchGroup != null &&
                                  slot.batchGroup!.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                _PillBadge(
                                  text: slot.batchGroup!,
                                  color: AppColors.primary,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            slot.subjectName,
                            style: TextStyle(
                              fontSize: 13,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _InfoChip(
                      icon: Icons.calendar_today_rounded,
                      label: AppDateUtils.weekdayFull(slot.weekday),
                    ),
                    _InfoChip(
                      icon: Icons.schedule_rounded,
                      label: AppDateUtils.formatTimeRange12h(
                        slot.startTime,
                        slot.endTime,
                      ),
                    ),
                    if (slot.subjectCode.isNotEmpty)
                      _InfoChip(
                        icon: Icons.tag_rounded,
                        label: slot.subjectCode,
                      ),
                    if (slot.room.isNotEmpty)
                      _InfoChip(
                        icon: Icons.meeting_room_outlined,
                        label: slot.room,
                      ),
                  ],
                ),
                if (isViewingMyClass && slot.userSlot != null) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await ref
                                .read(appDataProvider.notifier)
                                .deleteTimetableSlot(slot.userSlot!.id);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.absent,
                            side: BorderSide(
                              color: AppColors.absent.withValues(alpha: 0.4),
                            ),
                          ),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Remove from My Timetable'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddSlotDialog(
    BuildContext context,
    AppDataState data, {
    int? weekday,
    String? startTime,
    String? endTime,
  }) async {
    final session = data.activeSession;
    if (session == null || data.subjects.isEmpty) return;

    Subject selectedSubject = data.subjects.first;
    int selectedDay = weekday ?? 1;
    TimeOfDay start = _parseTod(startTime ?? '09:00');
    TimeOfDay end = _parseTod(endTime ?? '10:00');
    String selectedBatch = 'ALL';
    final roomCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text('Add Timetable Slot'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Subject>(
                    initialValue: selectedSubject,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Subject',
                      border: OutlineInputBorder(),
                    ),
                    items: data.subjects
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(
                              '${s.shortName} - ${s.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setStateDialog(() => selectedSubject = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedDay,
                    decoration: const InputDecoration(
                      labelText: 'Day',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(6, (i) => i + 1)
                        .map(
                          (d) => DropdownMenuItem(
                            value: d,
                            child: Text(AppDateUtils.weekdayFull(d)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setStateDialog(() => selectedDay = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedBatch,
                    decoration: const InputDecoration(
                      labelText: 'Batch Applicability',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ALL',
                        child: Text('All Batches (Lecture / Whole Class)'),
                      ),
                      DropdownMenuItem(value: 'B1', child: Text('Batch B1')),
                      DropdownMenuItem(value: 'B2', child: Text('Batch B2')),
                      DropdownMenuItem(value: 'B3', child: Text('Batch B3')),
                      DropdownMenuItem(value: 'B4', child: Text('Batch B4')),
                      DropdownMenuItem(
                        value: 'B1,B2',
                        child: Text('Batches B1 & B2'),
                      ),
                      DropdownMenuItem(
                        value: 'B3,B4',
                        child: Text('Batches B3 & B4'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setStateDialog(() => selectedBatch = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: start,
                            );
                            if (picked != null) {
                              setStateDialog(() => start = picked);
                            }
                          },
                          child: Text(
                            'Start: ${AppDateUtils.formatHourMinute12h(start.hour, start.minute)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: end,
                            );
                            if (picked != null) {
                              setStateDialog(() => end = picked);
                            }
                          },
                          child: Text(
                            'End: ${AppDateUtils.formatHourMinute12h(end.hour, end.minute)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: roomCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Room / Lab (Optional)',
                      border: OutlineInputBorder(),
                    ),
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
                  final slot = TimetableSlot(
                    id: const Uuid().v4(),
                    sessionId: session.id,
                    subjectId: selectedSubject.id,
                    weekday: selectedDay,
                    startTime: _fmt24(start),
                    endTime: _fmt24(end),
                    room: roomCtrl.text.trim(),
                    batchGroup: selectedBatch == 'ALL' ? null : selectedBatch,
                    isExcluded: selectedSubject.isExcluded,
                    createdAt: now,
                    updatedAt: now,
                  );
                  await ref
                      .read(appDataProvider.notifier)
                      .saveTimetableSlot(slot);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Slot'),
              ),
            ],
          );
        },
      ),
    );
  }

  static TimeOfDay _parseTod(String hhMm) {
    final parts = hhMm.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
  }

  static String _fmt24(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class _FilterControlHeader extends StatelessWidget {
  final String branch;
  final String semester;
  final String section;
  final String batchFilter;
  final List<String> availableSections;
  final bool isViewingMyClass;
  final String userBatch;
  final ValueChanged<String> onBranchChanged;
  final ValueChanged<String> onSemesterChanged;
  final ValueChanged<String> onSectionChanged;
  final ValueChanged<String> onBatchChanged;

  const _FilterControlHeader({
    required this.branch,
    required this.semester,
    required this.section,
    required this.batchFilter,
    required this.availableSections,
    required this.isViewingMyClass,
    required this.userBatch,
    required this.onBranchChanged,
    required this.onSemesterChanged,
    required this.onSectionChanged,
    required this.onBatchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _CompactDropdown<String>(
                  label: 'Branch',
                  value: branch,
                  items: const ['IT', 'CSD'],
                  onChanged: onBranchChanged,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _CompactDropdown<String>(
                  label: 'Sem',
                  value: semester,
                  items: const ['IV', 'VI'],
                  onChanged: onSemesterChanged,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _CompactDropdown<String>(
                  label: 'Sec',
                  value: section,
                  items: availableSections,
                  onChanged: onSectionChanged,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _CompactDropdown<String>(
                  label: 'Batch',
                  value: batchFilter,
                  items: const ['ALL', 'B1', 'B2', 'B3', 'B4'],
                  onChanged: onBatchChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isViewingMyClass
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : cs.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  isViewingMyClass
                      ? Icons.verified_rounded
                      : Icons.visibility_outlined,
                  size: 15,
                  color: isViewingMyClass
                      ? AppColors.primary
                      : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isViewingMyClass
                        ? 'Your Active Class ($branch $semester-$section • My Batch $userBatch) • Tap any cell to edit/add'
                        : 'Previewing $branch Sem $semester Sec $section (${batchFilter == 'ALL' ? 'All Batches' : batchFilter}) • Read Only',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isViewingMyClass
                          ? AppColors.primary
                          : cs.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimetableGridTable extends StatelessWidget {
  final List<_DisplaySlot> slots;
  final Map<int, String> recessStartByWeekday;
  final bool isViewingMyClass;
  final ScrollController headerHScroll;
  final ScrollController bodyHScroll;
  final ValueChanged<_DisplaySlot> onSlotTap;
  final void Function(int weekday, _PeriodColumn period)? onEmptyCellTap;

  const _TimetableGridTable({
    super.key,
    required this.slots,
    required this.recessStartByWeekday,
    required this.isViewingMyClass,
    required this.headerHScroll,
    required this.bodyHScroll,
    required this.onSlotTap,
    this.onEmptyCellTap,
  });

  static const double _dayColWidth = 58;
  static const double _periodWidth = 108;
  static const double _rowHeight = 90;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final todayWeekday = DateTime.now().weekday;

    return Column(
      children: [
        // Sticky Table Header Row
        Container(
          color: cs.surfaceContainerLow,
          child: Row(
            children: [
              Container(
                width: _dayColWidth,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  border: Border(
                    right: BorderSide(color: cs.outlineVariant),
                    bottom: BorderSide(color: cs.outlineVariant),
                  ),
                ),
                child: const Text(
                  'DAY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: headerHScroll,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _periods.map((p) {
                      return Container(
                        width: _periodWidth,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          border: Border(
                            right: BorderSide(
                              color: cs.outlineVariant.withValues(alpha: 0.7),
                            ),
                            bottom: BorderSide(color: cs.outlineVariant),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              p.shortLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              p.amPmTag,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Scrollable Body Rows (Mon..Sat)
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 84),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fixed Left Day Column
                Column(
                  children: List.generate(6, (idx) {
                    final day = idx + 1;
                    final isToday = day == todayWeekday;
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 220 + (idx * 45)),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, child) => Opacity(
                        opacity: t,
                        child: child,
                      ),
                      child: Container(
                        width: _dayColWidth,
                        height: _rowHeight,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isToday
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : cs.surface,
                          border: Border(
                            right: BorderSide(color: cs.outlineVariant),
                            bottom: BorderSide(
                              color: cs.outlineVariant.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppDateUtils.weekdayShort(day).toUpperCase(),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isToday
                                    ? AppColors.primary
                                    : cs.onSurface,
                              ),
                            ),
                            if (isToday) ...[
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'TODAY',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                // Horizontally Scrollable Grid Cells
                Expanded(
                  child: SingleChildScrollView(
                    controller: bodyHScroll,
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(6, (idx) {
                        final day = idx + 1;
                        final isToday = day == todayWeekday;
                        final daySlots = slots
                            .where((s) => s.weekday == day)
                            .toList();

                        return _buildDayRow(
                          context,
                          day: day,
                          isToday: isToday,
                          daySlots: daySlots,
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayRow(
    BuildContext context, {
    required int day,
    required bool isToday,
    required List<_DisplaySlot> daySlots,
  }) {
    final cs = Theme.of(context).colorScheme;
    final List<Widget> cells = [];

    int i = 0;
    while (i < _periods.length) {
      final p = _periods[i];
      final isRecessCell = recessStartByWeekday[day] == p.startHhMm;

      // Find slots starting in this period
      final matching = daySlots
          .where((s) => s.startHour == p.startHour)
          .toList();

      if (matching.isEmpty && isRecessCell) {
        cells.add(
          Container(
            width: _periodWidth,
            height: _rowHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.pending.withValues(alpha: 0.09),
              border: Border(
                right: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.7),
                ),
                bottom: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.7),
                ),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.free_breakfast_rounded,
                  size: 16,
                  color: AppColors.pending.withValues(alpha: 0.85),
                ),
                const SizedBox(height: 3),
                Text(
                  'RECESS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.pending.withValues(alpha: 0.9),
                  ),
                ),
                Text(
                  '${p.shortLabel} ${p.amPmTag}',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.pending.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        );
        i++;
        continue;
      }

      // Check if any slot spans 2 periods (and next period is not recess)
      final hasTwoHourSpan = matching.any((s) => s.spanColumns >= 2) &&
          (i + 1 < _periods.length &&
              recessStartByWeekday[day] != _periods[i + 1].startHhMm);

      final double cellWidth =
          hasTwoHourSpan ? (_periodWidth * 2) : _periodWidth;

      if (matching.isEmpty) {
        cells.add(
          InkWell(
            onTap: onEmptyCellTap == null
                ? null
                : () => onEmptyCellTap!(day, p),
            child: Container(
              width: _periodWidth,
              height: _rowHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday
                    ? AppColors.primary.withValues(alpha: 0.025)
                    : cs.surface.withValues(alpha: 0.6),
                border: Border(
                  right: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.7),
                  ),
                  bottom: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
              child: onEmptyCellTap != null
                  ? Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: cs.outline.withValues(alpha: 0.35),
                    )
                  : Text(
                      '—',
                      style: TextStyle(
                        color: cs.outline.withValues(alpha: 0.4),
                      ),
                    ),
            ),
          ),
        );
        i++;
      } else {
        cells.add(
          Container(
            width: cellWidth,
            height: _rowHeight,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isToday
                  ? AppColors.primary.withValues(alpha: 0.03)
                  : cs.surface,
              border: Border(
                right: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.7),
                ),
                bottom: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.7),
                ),
              ),
            ),
            child: matching.length == 1
                ? _GridSlotTile(
                    slot: matching.first,
                    isWide: hasTwoHourSpan,
                    onTap: () => onSlotTap(matching.first),
                  )
                : Column(
                    children: matching.take(2).map((s) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1.5),
                          child: _GridSlotTile(
                            slot: s,
                            isWide: hasTwoHourSpan,
                            compact: true,
                            onTap: () => onSlotTap(s),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        );
        i += hasTwoHourSpan ? 2 : 1;
      }
    }

    return Row(children: cells);
  }
}

class _GridSlotTile extends StatelessWidget {
  final _DisplaySlot slot;
  final bool isWide;
  final bool compact;
  final VoidCallback onTap;

  const _GridSlotTile({
    required this.slot,
    required this.isWide,
    this.compact = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = slot.color.withValues(alpha: 0.12);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 8,
            vertical: compact ? 3 : 6,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border(
              left: BorderSide(color: slot.color, width: 3.5),
            ),
          ),
          child: compact
              ? Row(
                  children: [
                    Expanded(
                      child: Text(
                        slot.subjectShort,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: slot.color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (slot.batchGroup != null &&
                        slot.batchGroup!.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      _PillBadge(
                        text: slot.batchGroup!,
                        color: slot.color,
                        fontSize: 8.5,
                      ),
                    ],
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            slot.subjectShort,
                            style: TextStyle(
                              fontSize: isWide ? 13 : 12,
                              fontWeight: FontWeight.w800,
                              color: slot.color,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (slot.isLab)
                          _PillBadge(
                            text: 'LAB',
                            color: slot.color,
                            fontSize: 8.5,
                          ),
                      ],
                    ),
                    Text(
                      slot.subjectName,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      maxLines: isWide ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        if (slot.batchGroup != null &&
                            slot.batchGroup!.isNotEmpty)
                          _PillBadge(
                            text: slot.batchGroup!,
                            color: AppColors.primary,
                            fontSize: 8.5,
                          )
                        else if (slot.room.isNotEmpty)
                          Flexible(
                            child: Text(
                              slot.room,
                              style: TextStyle(
                                fontSize: 9.5,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (isWide) ...[
                          const Spacer(),
                          Text(
                            AppDateUtils.formatTimeRange12h(
                              slot.startTime,
                              slot.endTime,
                            ),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: slot.color,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  final String text;
  final Color color;
  final double fontSize;

  const _PillBadge({
    required this.text,
    required this.color,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: cs.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _CompactDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final ValueChanged<T> onChanged;

  const _CompactDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          isExpanded: true,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(item.toString(), overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
