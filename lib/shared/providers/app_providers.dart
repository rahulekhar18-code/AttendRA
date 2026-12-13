import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../../data/models/academic_event.dart';
import '../../data/models/academic_session.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/attachment.dart';
import '../../data/models/college_profile.dart';
import '../../data/models/holiday.dart';
import '../../data/models/lecture_detail.dart';
import '../../data/models/lecture_instance.dart';
import '../../data/models/mark_threshold.dart';
import '../../data/models/student_profile.dart';
import '../../data/models/subject.dart';
import '../../data/models/timetable_slot.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../services/attendance_engine.dart';
import '../../services/calendar_generator.dart';
import '../../services/notification_service.dart';

final repositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository();
});

class AppDataState {
  final AppSettings settings;
  final StudentProfile? studentProfile;
  final CollegeProfile? collegeProfile;
  final AcademicSession? activeSession;
  final List<AcademicSession> sessions;
  final List<Subject> subjects;
  final List<TimetableSlot> timetableSlots;
  final List<AcademicEvent> academicEvents;
  final List<Holiday> holidays;
  final List<LectureInstance> lectures;

  const AppDataState({
    required this.settings,
    this.studentProfile,
    this.collegeProfile,
    this.activeSession,
    this.sessions = const [],
    this.subjects = const [],
    this.timetableSlots = const [],
    this.academicEvents = const [],
    this.holidays = const [],
    this.lectures = const [],
  });

  List<Subject> get activeSubjects =>
      subjects.where((s) => !s.isExcluded).toList();

  Map<String, Subject> get subjectMap => {for (final s in subjects) s.id: s};
}

class AppDataNotifier extends AsyncNotifier<AppDataState> {
  final _uuid = const Uuid();

  AttendanceRepository get _repo => ref.read(repositoryProvider);

  @override
  Future<AppDataState> build() async {
    return _loadAll();
  }

  Future<AppDataState> _loadAll() async {
    final settings = await _repo.getSettings();
    final student = await _repo.getStudentProfile();
    final college = await _repo.getCollegeProfile();
    final sessions = await _repo.getSessions();
    final activeSession = await _repo.getActiveSession();

    if (activeSession == null) {
      return AppDataState(
        settings: settings,
        studentProfile: student,
        collegeProfile: college,
        sessions: sessions,
      );
    }

    final subjects = await _repo.getSubjects(activeSession.id);
    final slots = await _repo.getTimetableSlots(activeSession.id);
    final events = await _repo.getAcademicEvents(activeSession.id);
    final holidays = await _repo.getHolidays(activeSession.id);
    final lectures = await _repo.getLecturesForSession(activeSession.id);

    return AppDataState(
      settings: settings,
      studentProfile: student,
      collegeProfile: college,
      activeSession: activeSession,
      sessions: sessions,
      subjects: subjects,
      timetableSlots: slots,
      academicEvents: events,
      holidays: holidays,
      lectures: lectures,
    );
  }

  Future<void> refresh() async {
    state = AsyncData(await _loadAll());
  }

  Future<void> completeOnboarding({
    required String studentName,
    required String rollNumber,
    required String batch,
    required String collegeName,
    required String department,
    required String sessionName,
    required String semester,
    required String section,
    required String teachingStartDate,
    required String teachingEndDate,
    required double minAttendance,
    required List<int> workingDays,
    required List<Subject> subjects,
    required List<TimetableSlot> slots,
    required List<AcademicEvent> events,
    required List<Holiday> holidays,
    String? existingSessionId,
    bool loadDemoAttendance = false,
  }) async {
    final now = DateTime.now().toIso8601String();
    final student = StudentProfile(
      id: _uuid.v4(),
      name: studentName.trim().isEmpty ? 'Student' : studentName.trim(),
      rollNumber: rollNumber.trim(),
      batch: batch,
      createdAt: now,
      updatedAt: now,
    );
    final college = CollegeProfile(
      id: _uuid.v4(),
      collegeName: collegeName.trim(),
      department: department.trim(),
      createdAt: now,
      updatedAt: now,
    );
    final sessionId = existingSessionId ?? _uuid.v4();
    final session = AcademicSession(
      id: sessionId,
      studentProfileId: student.id,
      collegeProfileId: college.id,
      sessionName: sessionName.trim(),
      semester: semester.trim(),
      section: section.trim(),
      teachingStartDate: teachingStartDate,
      teachingEndDate: teachingEndDate,
      minAttendancePercent: minAttendance,
      regularWorkingDays: workingDays,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    await _repo.saveStudentProfile(student);
    await _repo.saveCollegeProfile(college);
    await _repo.saveSession(session);
    await _repo.saveSubjectsBatch(subjects);
    await _repo.saveTimetableSlotsBatch(slots);
    await _repo.saveAcademicEventsBatch(events);
    await _repo.saveHolidaysBatch(holidays);

    final generated = CalendarGenerator.generateLectures(
      session: session,
      subjects: subjects,
      timetableSlots: slots,
      holidays: holidays,
      academicEvents: events,
      studentBatch: batch,
    );

    if (loadDemoAttendance) {
      final todayIso = AppDateUtils.toIsoDate(DateTime.now());
      final demoLectures = <LectureInstance>[];
      int idx = 0;
      for (final g in generated) {
        if (g.date.compareTo(todayIso) <= 0) {
          final isAbsent = idx % 6 == 4;
          demoLectures.add(g.copyWith(
            conducted: true,
            attendanceStatus:
                isAbsent ? AttendanceStatus.absent : AttendanceStatus.present,
          ));
          idx++;
        } else {
          demoLectures.add(g);
        }
      }
      await _repo.saveLectureInstancesBatch(demoLectures);
    } else {
      await _repo.saveLectureInstancesBatch(generated);
    }

    final settings = await _repo.getSettings();
    await _repo.saveSettings(
      settings.copyWith(
        onboardingCompleted: true,
        activeSessionId: session.id,
      ),
    );
    await _repo.setActiveSession(session.id);
    await NotificationService.instance.scheduleDailyReminder(
      enabled: settings.dailyReminderEnabled,
      hour: settings.dailyReminderHour,
      minute: settings.dailyReminderMinute,
    );

    state = AsyncData(await _loadAll());
  }

  Future<void> regenerateCalendar() async {
    final current = state.value;
    if (current?.activeSession == null) return;
    final session = current!.activeSession!;
    final generated = CalendarGenerator.generateLectures(
      session: session,
      subjects: current.subjects,
      timetableSlots: current.timetableSlots,
      holidays: current.holidays,
      academicEvents: current.academicEvents,
      studentBatch: current.studentProfile?.batch,
    );
    await _repo.syncGeneratedLectures(
      sessionId: session.id,
      generated: generated,
    );
    state = AsyncData(await _loadAll());
  }

  Future<void> updateLectureAttendance({
    required LectureInstance lecture,
    required bool conducted,
    required AttendanceStatus status,
  }) async {
    await _repo.updateLectureAttendance(
      lecture: lecture,
      conducted: conducted,
      status: status,
    );
    final updated = await _loadAll();
    state = AsyncData(updated);

    // Trigger low attendance notification if enabled and subject dropped below target
    if (updated.settings.lowAttendanceAlertEnabled &&
        updated.activeSession != null &&
        conducted &&
        status == AttendanceStatus.absent) {
      final subj = updated.subjectMap[lecture.subjectId];
      if (subj != null) {
        final subjLectures = updated.lectures
            .where((l) => l.subjectId == subj.id)
            .toList();
        final summary = AttendanceEngine.calculateSummary(
          subjLectures,
          thresholds: updated.settings.markThresholds,
        );
        final minTarget = updated.activeSession!.minAttendancePercent;
        if (summary.attendancePercentage != null &&
            summary.attendancePercentage! < minTarget) {
          await NotificationService.instance.showLowAttendanceAlert(
            subjectName: subj.shortName,
            percentage: summary.attendancePercentage!,
            minTarget: minTarget,
          );
        }
      }
    }
  }

  Future<void> addExtraLecture({
    required String subjectId,
    required String date,
    required String startTime,
    required String endTime,
    required bool conducted,
    required AttendanceStatus status,
    String description = '',
    LectureType type = LectureType.extra,
    String? rescheduledFromId,
  }) async {
    final session = state.value?.activeSession;
    if (session == null) return;
    final now = DateTime.now().toIso8601String();
    final lecId = _uuid.v4();
    final effectiveStatus =
        conducted ? status : AttendanceStatus.notApplicable;

    final extra = LectureInstance(
      id: lecId,
      sessionId: session.id,
      subjectId: subjectId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      lectureType: type,
      rescheduledFromId: rescheduledFromId,
      conducted: conducted,
      attendanceStatus: effectiveStatus,
      isCancelled: !conducted,
      isRescheduled: false,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveLectureInstance(extra);

    if (description.trim().isNotEmpty) {
      await _repo.saveLectureDetail(
        LectureDetail(
          id: _uuid.v4(),
          lectureInstanceId: lecId,
          description: description.trim(),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    state = AsyncData(await _loadAll());
  }

  Future<void> rescheduleLecture({
    required LectureInstance original,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  }) async {
    final now = DateTime.now().toIso8601String();
    final markedOriginal = original.copyWith(
      isRescheduled: true,
      conducted: false,
      attendanceStatus: AttendanceStatus.notApplicable,
      updatedAt: now,
    );
    await _repo.saveLectureInstance(markedOriginal);

    await addExtraLecture(
      subjectId: original.subjectId,
      date: newDate,
      startTime: newStartTime,
      endTime: newEndTime,
      conducted: true,
      status: AttendanceStatus.pending,
      type: LectureType.rescheduled,
      rescheduledFromId: original.id,
    );
  }

  Future<void> saveLectureDetailAndReason({
    required String lectureInstanceId,
    required String topic,
    required String description,
    required String personalNote,
    String? reasonCategory,
  }) async {
    final existing = await _repo.getLectureDetail(lectureInstanceId);
    final now = DateTime.now().toIso8601String();
    final detail = LectureDetail(
      id: existing?.id ?? _uuid.v4(),
      lectureInstanceId: lectureInstanceId,
      topic: topic.trim(),
      description: description.trim(),
      personalNote: personalNote.trim(),
      reasonCategory: reasonCategory,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _repo.saveLectureDetail(detail);
    state = AsyncData(await _loadAll());
  }

  Future<void> addAttachment(Attachment attachment) async {
    await _repo.saveAttachment(attachment);
    state = AsyncData(await _loadAll());
  }

  Future<void> removeAttachment(String attachmentId) async {
    await _repo.deleteAttachment(attachmentId);
    state = AsyncData(await _loadAll());
  }

  Future<void> saveSubject(Subject subject) async {
    await _repo.saveSubject(subject);
    await regenerateCalendar();
  }

  Future<void> deleteSubject(String subjectId) async {
    await _repo.deleteSubject(subjectId);
    await regenerateCalendar();
  }

  Future<void> saveTimetableSlot(TimetableSlot slot) async {
    await _repo.saveTimetableSlot(slot);
    await regenerateCalendar();
  }

  Future<void> deleteTimetableSlot(String slotId) async {
    await _repo.deleteTimetableSlot(slotId);
    await regenerateCalendar();
  }

  Future<void> saveAcademicEvent(AcademicEvent event) async {
    await _repo.saveAcademicEvent(event);
    await regenerateCalendar();
  }

  Future<void> deleteAcademicEvent(String eventId) async {
    await _repo.deleteAcademicEvent(eventId);
    await regenerateCalendar();
  }

  Future<void> saveHoliday(Holiday holiday) async {
    await _repo.saveHoliday(holiday);
    await regenerateCalendar();
  }

  Future<void> deleteHoliday(String holidayId) async {
    await _repo.deleteHoliday(holidayId);
    await regenerateCalendar();
  }

  Future<void> updateSession(AcademicSession session) async {
    await _repo.saveSession(session);
    await regenerateCalendar();
  }

  Future<void> updateStudentBatch(String batch) async {
    final current = state.value?.studentProfile;
    if (current == null) return;
    await _repo.saveStudentProfile(
      current.copyWith(
        batch: batch,
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    state = AsyncData(await _loadAll());
    await regenerateCalendar();
  }

  Future<void> switchSession(String sessionId) async {
    await _repo.setActiveSession(sessionId);
    state = AsyncData(await _loadAll());
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    await _repo.saveSettings(newSettings);
    await NotificationService.instance.scheduleDailyReminder(
      enabled: newSettings.dailyReminderEnabled,
      hour: newSettings.dailyReminderHour,
      minute: newSettings.dailyReminderMinute,
    );
    state = AsyncData(await _loadAll());
  }

  Future<void> updateMarkThresholds(List<MarkThreshold> thresholds) async {
    final current = state.value?.settings;
    if (current == null) return;
    await updateSettings(current.copyWith(markThresholds: thresholds));
  }
}

final appDataProvider =
    AsyncNotifierProvider<AppDataNotifier, AppDataState>(AppDataNotifier.new);

// Page 1 UI state
final selectedSubjectFilterProvider =
    NotifierProvider<SelectedSubjectNotifier, String?>(
        SelectedSubjectNotifier.new);

class SelectedSubjectNotifier extends Notifier<String?> {
  @override
  String? build() => null; // null = All Subjects
  void set(String? id) => state = id;
}

final selectedDateProvider =
    NotifierProvider<SelectedDateNotifier, DateTime>(SelectedDateNotifier.new);

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => AppDateUtils.dateOnly(DateTime.now());
  void set(DateTime dt) => state = AppDateUtils.dateOnly(dt);
}

final focusedMonthProvider =
    NotifierProvider<FocusedMonthNotifier, DateTime>(FocusedMonthNotifier.new);

class FocusedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  void set(DateTime dt) => state = DateTime(dt.year, dt.month, 1);
}

// Page 2 Simulator isolated state (never modifies Page 1!)
final simulatorChoicesProvider =
    NotifierProvider<SimulatorChoicesNotifier, Map<String, bool?>>(
        SimulatorChoicesNotifier.new);

class SimulatorChoicesNotifier extends Notifier<Map<String, bool?>> {
  @override
  Map<String, bool?> build() => {};

  void setChoice(String lectureId, bool? attend) {
    final next = Map<String, bool?>.from(state);
    if (attend == null) {
      next.remove(lectureId);
    } else {
      next[lectureId] = attend;
    }
    state = next;
  }

  void setAll(Map<String, bool?> choices) => state = choices;

  void reset() => state = {};
}
