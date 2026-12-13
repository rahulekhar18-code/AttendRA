import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/ycce_presets.dart';
import '../../core/utilities/date_utils.dart';
import '../../services/notification_service.dart';
import '../../shared/providers/app_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _saving = false;

  final _nameCtrl = TextEditingController(text: 'Student');
  final _rollCtrl = TextEditingController();
  final _collegeCtrl = TextEditingController(text: YccePresets.defaultCollege);
  final _deptCtrl = TextEditingController(text: YccePresets.defaultDepartment);
  final _sessionCtrl =
      TextEditingController(text: YccePresets.defaultSessionName);

  YcceTimetablePreset _selectedPreset = YccePresets.presets.first;
  String _batch = 'B1';
  String _startDate = YccePresets.defaultStartDate;
  String _endDate = YccePresets.defaultEndDate;
  double _minAttendance = 75.0;
  final Set<int> _workingDays = {1, 2, 3, 4, 5}; // Mon-Fri
  bool _loadDemoAttendance = false;
  bool _enableDailyReminder = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 22, minute: 0);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rollCtrl.dispose();
    _collegeCtrl.dispose();
    _deptCtrl.dispose();
    _sessionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/attendra_icon.png',
                width: 30,
                height: 30,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.school_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Setup AttendRA',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Step ${_step + 1}/4',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.25, end: (_step + 1) / 4),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) => LinearProgressIndicator(
              value: val,
              minHeight: 4,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
        ),
      ),
      body: Stepper(
              currentStep: _step,
              onStepContinue: () {
                if (_step < 3) {
                  setState(() => _step++);
                } else {
                  _finishSetup();
                }
              },
              onStepCancel: () {
                if (_step > 0) setState(() => _step--);
              },
              controlsBuilder: (context, details) {
                return Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _saving ? null : details.onStepContinue,
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                _step == 3
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                        label: Text(
                          _step == 3 ? 'Complete & Open Calendar' : 'Next',
                        ),
                      ),
                      if (_step > 0)
                        TextButton(
                          onPressed: _saving ? null : details.onStepCancel,
                          child: const Text('Back'),
                        ),
                    ],
                  ),
                );
              },
        steps: [
          Step(
            title: const Text('Welcome & College Info'),
            isActive: _step >= 0,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.appTagline,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Your Name'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _rollCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Roll No. (auto-detects Batch, e.g. 161 → B4)',
                  ),
                  onChanged: (val) {
                    final inferred = YccePresets.inferBatchFromRoll(
                      val,
                      section: _selectedPreset.section,
                    );
                    if (inferred != null && inferred != _batch) {
                      setState(() => _batch = inferred);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('Batch: ',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        children: ['B1', 'B2', 'B3', 'B4']
                            .map((b) => ChoiceChip(
                                  label: Text(b),
                                  selected: _batch == b,
                                  onSelected: (_) =>
                                      setState(() => _batch = b),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _collegeCtrl,
                  decoration: const InputDecoration(labelText: 'College'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _deptCtrl,
                  decoration: const InputDecoration(labelText: 'Department'),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Semester & Timetable Preset'),
            isActive: _step >= 1,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _sessionCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Academic Session'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<YcceTimetablePreset>(
                  initialValue: _selectedPreset,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'YCCE Timetable Preset (Even Sem 2026-27)',
                  ),
                  items: YccePresets.presets
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.label),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedPreset = val;
                        _deptCtrl.text = val.department;
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Includes ${_selectedPreset.subjects.length} subjects and ${_selectedPreset.slots.length} weekly slots. All editable later.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Teaching Dates & Criteria'),
            isActive: _step >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Teaching Start Date'),
                  subtitle: Text(_startDate),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: AppDateUtils.fromIsoDate(_startDate),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() => _startDate = AppDateUtils.toIsoDate(picked));
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Last Teaching / Computation Date'),
                  subtitle: Text(_endDate),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: AppDateUtils.fromIsoDate(_endDate),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() => _endDate = AppDateUtils.toIsoDate(picked));
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text('Minimum Attendance: ${_minAttendance.toInt()}%'),
                Slider(
                  value: _minAttendance,
                  min: 50,
                  max: 95,
                  divisions: 9,
                  label: '${_minAttendance.toInt()}%',
                  onChanged: (v) => setState(() => _minAttendance = v),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Working Days & Demo Data'),
            isActive: _step >= 3,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Regular Working Days (Sat/Sun rest by default):'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    return FilterChip(
                      label: Text(AppDateUtils.weekdayShort(day)),
                      selected: _workingDays.contains(day),
                      onSelected: (sel) {
                        setState(() {
                          if (sel) {
                            _workingDays.add(day);
                          } else if (_workingDays.length > 1) {
                            _workingDays.remove(day);
                          }
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _reminderTime,
                          );
                          if (picked != null && mounted) {
                            setState(() => _reminderTime = picked);
                          }
                        },
                        child: Text(
                          _enableDailyReminder
                              ? 'Daily Reminder: ${AppDateUtils.formatHourMinute12h(_reminderTime.hour, _reminderTime.minute)} (tap to change)'
                              : 'Daily Reminder: Off',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    Switch(
                      value: _enableDailyReminder,
                      onChanged: (v) async {
                        if (v) {
                          await NotificationService.instance
                              .requestPermissions();
                        }
                        if (mounted) setState(() => _enableDailyReminder = v);
                      },
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Populate Demo Attendance up to Today'),
                  subtitle: const Text(
                    'Helpful for testing summary, simulator, and reports immediately.',
                  ),
                  value: _loadDemoAttendance,
                  onChanged: (v) => setState(() => _loadDemoAttendance = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finishSetup() async {
    setState(() => _saving = true);
    if (_enableDailyReminder) {
      await NotificationService.instance.requestPermissions();
    }
    const uuid = Uuid();
    final sessionId = uuid.v4();
    final instantiated =
        YccePresets.instantiatePreset(_selectedPreset, sessionId);
    final events = YccePresets.buildDefaultAcademicEvents(sessionId);

    await ref.read(appDataProvider.notifier).completeOnboarding(
          existingSessionId: sessionId,
          studentName: _nameCtrl.text,
          rollNumber: _rollCtrl.text,
          batch: _batch,
          collegeName: _collegeCtrl.text,
          department: _deptCtrl.text,
          sessionName: _sessionCtrl.text,
          semester: _selectedPreset.semester,
          section: _selectedPreset.section,
          teachingStartDate: _startDate,
          teachingEndDate: _endDate,
          minAttendance: _minAttendance,
          workingDays: _workingDays.toList()..sort(),
          subjects: instantiated.subjects,
          slots: instantiated.slots,
          events: events,
          holidays: YccePresets.buildDefaultHolidays(sessionId),
          loadDemoAttendance: _loadDemoAttendance,
        );
    if (mounted &&
        (!_enableDailyReminder ||
            _reminderTime.hour != 22 ||
            _reminderTime.minute != 0)) {
      final currentSettings = ref.read(appDataProvider).value?.settings;
      if (currentSettings != null) {
        await ref.read(appDataProvider.notifier).updateSettings(
              currentSettings.copyWith(
                dailyReminderEnabled: _enableDailyReminder,
                dailyReminderHour: _reminderTime.hour,
                dailyReminderMinute: _reminderTime.minute,
              ),
            );
      }
    }
    if (mounted) setState(() => _saving = false);
  }
}
