import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';
import '../models/academic_event.dart';
import '../models/academic_session.dart';
import '../models/app_settings.dart';
import '../models/attachment.dart';
import '../models/attendance_audit_log.dart';
import '../models/college_profile.dart';
import '../models/holiday.dart';
import '../models/lecture_detail.dart';
import '../models/lecture_instance.dart';
import '../models/lecture_with_details.dart';
import '../models/student_profile.dart';
import '../models/subject.dart';
import '../models/timetable_slot.dart';

class AttendanceRepository {
  final AppDatabase _appDatabase;
  final Uuid _uuid = const Uuid();

  AttendanceRepository({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  Future<Database> get _db => _appDatabase.database;

  // --- Settings ---
  Future<AppSettings> getSettings() async {
    final db = await _db;
    final rows = await db.query('app_settings', where: 'id = ?', whereArgs: ['default']);
    if (rows.isEmpty) {
      const defaults = AppSettings();
      await db.insert('app_settings', defaults.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
      return defaults;
    }
    return AppSettings.fromMap(rows.first);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await _db;
    await db.insert('app_settings', settings.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- Student & College Profiles ---
  Future<StudentProfile?> getStudentProfile() async {
    final db = await _db;
    final rows = await db.query('student_profiles', limit: 1);
    return rows.isEmpty ? null : StudentProfile.fromMap(rows.first);
  }

  Future<void> saveStudentProfile(StudentProfile profile) async {
    final db = await _db;
    await db.insert('student_profiles', profile.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<CollegeProfile?> getCollegeProfile() async {
    final db = await _db;
    final rows = await db.query('college_profiles', limit: 1);
    return rows.isEmpty ? null : CollegeProfile.fromMap(rows.first);
  }

  Future<void> saveCollegeProfile(CollegeProfile profile) async {
    final db = await _db;
    await db.insert('college_profiles', profile.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- Academic Sessions ---
  Future<List<AcademicSession>> getSessions() async {
    final db = await _db;
    final rows =
        await db.query('academic_sessions', orderBy: 'created_at DESC');
    return rows.map(AcademicSession.fromMap).toList();
  }

  Future<AcademicSession?> getActiveSession() async {
    final db = await _db;
    final settings = await getSettings();
    if (settings.activeSessionId != null) {
      final rows = await db.query('academic_sessions',
          where: 'id = ?', whereArgs: [settings.activeSessionId]);
      if (rows.isNotEmpty) return AcademicSession.fromMap(rows.first);
    }
    final rows = await db.query('academic_sessions',
        where: 'is_active = 1', limit: 1);
    if (rows.isNotEmpty) return AcademicSession.fromMap(rows.first);
    final all = await db.query('academic_sessions', limit: 1);
    return all.isEmpty ? null : AcademicSession.fromMap(all.first);
  }

  Future<void> saveSession(AcademicSession session) async {
    final db = await _db;
    await db.insert('academic_sessions', session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> setActiveSession(String sessionId) async {
    final db = await _db;
    final settings = await getSettings();
    await db.transaction((txn) async {
      await txn.update('academic_sessions', {'is_active': 0});
      await txn.update('academic_sessions', {'is_active': 1},
          where: 'id = ?', whereArgs: [sessionId]);
      await txn.insert(
        'app_settings',
        settings.copyWith(activeSessionId: sessionId).toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  // --- Subjects ---
  Future<List<Subject>> getSubjects(String sessionId,
      {bool includeExcluded = true}) async {
    final db = await _db;
    final rows = await db.query(
      'subjects',
      where: includeExcluded
          ? 'session_id = ?'
          : 'session_id = ? AND is_excluded = 0',
      whereArgs: [sessionId],
      orderBy: 'short_name ASC',
    );
    return rows.map(Subject.fromMap).toList();
  }

  Future<void> saveSubject(Subject subject) async {
    final db = await _db;
    await db.insert('subjects', subject.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveSubjectsBatch(List<Subject> subjects) async {
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final s in subjects) {
        batch.insert('subjects', s.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> deleteSubject(String subjectId) async {
    final db = await _db;
    await db.delete('subjects', where: 'id = ?', whereArgs: [subjectId]);
  }

  // --- Timetable Slots ---
  Future<List<TimetableSlot>> getTimetableSlots(String sessionId) async {
    final db = await _db;
    final rows = await db.query(
      'timetable_slots',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'weekday ASC, start_time ASC',
    );
    return rows.map(TimetableSlot.fromMap).toList();
  }

  Future<void> saveTimetableSlot(TimetableSlot slot) async {
    final db = await _db;
    await db.insert('timetable_slots', slot.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveTimetableSlotsBatch(List<TimetableSlot> slots) async {
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final slot in slots) {
        batch.insert('timetable_slots', slot.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> deleteTimetableSlot(String slotId) async {
    final db = await _db;
    await db.delete('timetable_slots', where: 'id = ?', whereArgs: [slotId]);
  }

  // --- Academic Events ---
  Future<List<AcademicEvent>> getAcademicEvents(String sessionId) async {
    final db = await _db;
    final rows = await db.query(
      'academic_events',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'start_date ASC',
    );
    return rows.map(AcademicEvent.fromMap).toList();
  }

  Future<void> saveAcademicEvent(AcademicEvent event) async {
    final db = await _db;
    await db.insert('academic_events', event.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveAcademicEventsBatch(List<AcademicEvent> events) async {
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final e in events) {
        batch.insert('academic_events', e.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> deleteAcademicEvent(String eventId) async {
    final db = await _db;
    await db.delete('academic_events', where: 'id = ?', whereArgs: [eventId]);
  }

  // --- Holidays ---
  Future<List<Holiday>> getHolidays(String sessionId) async {
    final db = await _db;
    final rows = await db.query(
      'holidays',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'date ASC',
    );
    return rows.map(Holiday.fromMap).toList();
  }

  Future<void> saveHoliday(Holiday holiday) async {
    final db = await _db;
    await db.insert('holidays', holiday.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveHolidaysBatch(List<Holiday> holidays) async {
    if (holidays.isEmpty) return;
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final h in holidays) {
        batch.insert('holidays', h.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> deleteHoliday(String holidayId) async {
    final db = await _db;
    await db.delete('holidays', where: 'id = ?', whereArgs: [holidayId]);
  }

  // --- Lecture Instances ---
  Future<List<LectureInstance>> getLecturesForSession(String sessionId,
      {String? subjectId, String? startDate, String? endDate}) async {
    final db = await _db;
    final whereParts = <String>['session_id = ?'];
    final args = <Object?>[sessionId];
    if (subjectId != null) {
      whereParts.add('subject_id = ?');
      args.add(subjectId);
    }
    if (startDate != null) {
      whereParts.add('date >= ?');
      args.add(startDate);
    }
    if (endDate != null) {
      whereParts.add('date <= ?');
      args.add(endDate);
    }
    final rows = await db.query(
      'lecture_instances',
      where: whereParts.join(' AND '),
      whereArgs: args,
      orderBy: 'date ASC, start_time ASC',
    );
    return rows.map(LectureInstance.fromMap).toList();
  }

  Future<List<LectureInstance>> getLecturesForDate(
      String sessionId, String isoDate) async {
    final db = await _db;
    final rows = await db.query(
      'lecture_instances',
      where: 'session_id = ? AND date = ?',
      whereArgs: [sessionId, isoDate],
      orderBy: 'start_time ASC',
    );
    return rows.map(LectureInstance.fromMap).toList();
  }

  Future<void> saveLectureInstance(LectureInstance lecture) async {
    final db = await _db;
    await db.insert('lecture_instances', lecture.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveLectureInstancesBatch(List<LectureInstance> lectures) async {
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final l in lectures) {
        batch.insert('lecture_instances', l.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  /// Replaces future unmarked regular lectures when timetable/holidays change,
  /// preserving all already-marked, cancelled, rescheduled, or extra lectures.
  Future<void> syncGeneratedLectures({
    required String sessionId,
    required List<LectureInstance> generated,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      final existingRows = await txn.query(
        'lecture_instances',
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
      final existing = existingRows.map(LectureInstance.fromMap).toList();

      // Keep track of slots already present by (date + sourceTimetableSlotId)
      final existingByKey = <String, LectureInstance>{};
      for (final lec in existing) {
        if (lec.sourceTimetableSlotId != null) {
          existingByKey['${lec.date}|${lec.sourceTimetableSlotId}'] = lec;
        }
      }

      final generatedKeys = <String>{};
      final batch = txn.batch();

      for (final g in generated) {
        final key = '${g.date}|${g.sourceTimetableSlotId}';
        generatedKeys.add(key);
        if (!existingByKey.containsKey(key)) {
          batch.insert('lecture_instances', g.toMap(),
              conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // Remove unedited PENDING regular lectures that are no longer generated
      // (for example, if a holiday was added on that date).
      for (final old in existing) {
        if (old.lectureType == LectureType.regular &&
            old.sourceTimetableSlotId != null &&
            old.attendanceStatus == AttendanceStatus.pending &&
            !old.isCancelled &&
            !old.isRescheduled) {
          final key = '${old.date}|${old.sourceTimetableSlotId}';
          if (!generatedKeys.contains(key)) {
            batch.delete('lecture_instances',
                where: 'id = ?', whereArgs: [old.id]);
          }
        }
      }

      await batch.commit(noResult: true);
    });
  }

  /// Updates attendance status and records an audit log entry.
  Future<void> updateLectureAttendance({
    required LectureInstance lecture,
    required bool conducted,
    required AttendanceStatus status,
  }) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    final prevDesc =
        'conducted=${lecture.conducted}, status=${lecture.attendanceStatus.value}, cancelled=${lecture.isCancelled}';
    final effectiveStatus =
        conducted ? status : AttendanceStatus.notApplicable;
    final newDesc =
        'conducted=$conducted, status=${effectiveStatus.value}, cancelled=${!conducted}';

    final updated = lecture.copyWith(
      conducted: conducted,
      attendanceStatus: effectiveStatus,
      isCancelled: !conducted,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.update(
        'lecture_instances',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [lecture.id],
      );
      final log = AttendanceAuditLog(
        id: _uuid.v4(),
        lectureInstanceId: lecture.id,
        subjectId: lecture.subjectId,
        lectureDate: lecture.date,
        previousValue: prevDesc,
        newValue: newDesc,
        updatedAt: now,
      );
      await txn.insert('attendance_audit_logs', log.toMap());
    });
  }

  Future<void> deleteLectureInstance(String lectureId) async {
    final db = await _db;
    await db
        .delete('lecture_instances', where: 'id = ?', whereArgs: [lectureId]);
  }

  // --- Lecture Details & Attachments ---
  Future<LectureDetail?> getLectureDetail(String lectureInstanceId) async {
    final db = await _db;
    final rows = await db.query(
      'lecture_details',
      where: 'lecture_instance_id = ?',
      whereArgs: [lectureInstanceId],
      limit: 1,
    );
    return rows.isEmpty ? null : LectureDetail.fromMap(rows.first);
  }

  Future<void> saveLectureDetail(LectureDetail detail) async {
    final db = await _db;
    await db.insert('lecture_details', detail.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Attachment>> getAttachments(String lectureInstanceId) async {
    final db = await _db;
    final rows = await db.query(
      'attachments',
      where: 'lecture_instance_id = ?',
      whereArgs: [lectureInstanceId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Attachment.fromMap).toList();
  }

  Future<void> saveAttachment(Attachment attachment) async {
    final db = await _db;
    await db.insert('attachments', attachment.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteAttachment(String attachmentId) async {
    final db = await _db;
    await db.delete('attachments', where: 'id = ?', whereArgs: [attachmentId]);
  }

  Future<List<AttendanceAuditLog>> getAuditLogs(String lectureInstanceId) async {
    final db = await _db;
    final rows = await db.query(
      'attendance_audit_logs',
      where: 'lecture_instance_id = ?',
      whereArgs: [lectureInstanceId],
      orderBy: 'updated_at DESC',
    );
    return rows.map(AttendanceAuditLog.fromMap).toList();
  }

  /// Real SQLite query for Page 3 Details / History / Export.
  Future<List<LectureWithDetails>> queryLecturesWithDetails({
    required String sessionId,
    String? searchQuery,
    String? subjectId,
    AttendanceStatus? statusFilter,
    String? startDate,
    String? endDate,
  }) async {
    final db = await _db;
    final subjects = await getSubjects(sessionId);
    final subjectMap = {for (final s in subjects) s.id: s};

    final lectures = await getLecturesForSession(
      sessionId,
      subjectId: subjectId,
      startDate: startDate,
      endDate: endDate,
    );

    final detailsRows = await db.rawQuery('''
      SELECT d.* FROM lecture_details d
      INNER JOIN lecture_instances l ON l.id = d.lecture_instance_id
      WHERE l.session_id = ?
    ''', [sessionId]);
    final detailMap = <String, LectureDetail>{};
    for (final row in detailsRows) {
      final d = LectureDetail.fromMap(row);
      detailMap[d.lectureInstanceId] = d;
    }

    final attachRows = await db.rawQuery('''
      SELECT a.* FROM attachments a
      INNER JOIN lecture_instances l ON l.id = a.lecture_instance_id
      WHERE l.session_id = ?
      ORDER BY a.created_at DESC
    ''', [sessionId]);
    final attachMap = <String, List<Attachment>>{};
    for (final row in attachRows) {
      final a = Attachment.fromMap(row);
      attachMap.putIfAbsent(a.lectureInstanceId, () => []).add(a);
    }

    final q = searchQuery?.trim().toLowerCase() ?? '';
    final results = <LectureWithDetails>[];

    for (final lec in lectures) {
      if (statusFilter != null && lec.attendanceStatus != statusFilter) {
        continue;
      }
      final subj = subjectMap[lec.subjectId];
      if (subj == null) continue;
      final detail = detailMap[lec.id];
      final atts = attachMap[lec.id] ?? const <Attachment>[];

      if (q.isNotEmpty) {
        final haystack = [
          lec.date,
          lec.attendanceStatus.value,
          subj.name,
          subj.shortName,
          subj.code,
          detail?.description ?? '',
          detail?.topic ?? '',
          detail?.personalNote ?? '',
          detail?.reasonCategory ?? '',
          ...atts.map((a) => a.fileName),
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) continue;
      }

      results.add(LectureWithDetails(
        lecture: lec,
        subject: subj,
        detail: detail,
        attachments: atts,
      ));
    }

    // Most recent first for Page 3 history feed
    results.sort((a, b) {
      final cmp = b.lecture.date.compareTo(a.lecture.date);
      if (cmp != 0) return cmp;
      return b.lecture.startTime.compareTo(a.lecture.startTime);
    });
    return results;
  }
}
