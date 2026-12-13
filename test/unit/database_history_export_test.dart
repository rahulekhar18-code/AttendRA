import 'package:attendra/core/constants/app_constants.dart';
import 'package:attendra/core/constants/ycce_presets.dart';
import 'package:attendra/data/database/app_database.dart';
import 'package:attendra/data/models/academic_session.dart';
import 'package:attendra/data/models/attachment.dart';
import 'package:attendra/data/models/college_profile.dart';
import 'package:attendra/data/models/lecture_detail.dart';
import 'package:attendra/data/models/student_profile.dart';
import 'package:attendra/data/repositories/attendance_repository.dart';
import 'package:attendra/services/attendance_engine.dart';
import 'package:attendra/services/calendar_generator.dart';
import 'package:attendra/services/export_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('full database persistence, search, and CSV/XLSX/PDF export', () async {
    final db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
        onCreate: AppDatabase.createTables,
      ),
    );
    AppDatabase.instance.setTestDatabase(db);
    final repo = AttendanceRepository();

    const now = '2026-12-12T10:00:00';
    await repo.saveStudentProfile(const StudentProfile(
      id: 'st1',
      name: 'Test Student',
      createdAt: now,
      updatedAt: now,
    ));
    await repo.saveCollegeProfile(const CollegeProfile(
      id: 'c1',
      collegeName: 'YCCE',
      department: 'IT',
      createdAt: now,
      updatedAt: now,
    ));
    const session = AcademicSession(
      id: 's1',
      studentProfileId: 'st1',
      collegeProfileId: 'c1',
      sessionName: '2026-2027',
      semester: 'VI',
      section: 'B',
      teachingStartDate: '2026-12-14',
      teachingEndDate: '2026-12-20',
      createdAt: now,
      updatedAt: now,
    );
    await repo.saveSession(session);
    await repo.setActiveSession(session.id);

    final preset = YccePresets.instantiatePreset(YccePresets.presets.first, 's1');
    await repo.saveSubjectsBatch(preset.subjects);
    await repo.saveTimetableSlotsBatch(preset.slots);

    final lectures = CalendarGenerator.generateLectures(
      session: session,
      subjects: preset.subjects,
      timetableSlots: preset.slots,
      holidays: const [],
      academicEvents: const [],
    );
    expect(lectures.isNotEmpty, true);
    await repo.saveLectureInstancesBatch(lectures);

    // Mark first lecture Absent
    final firstLec = lectures.first;
    await repo.updateLectureAttendance(
      lecture: firstLec,
      conducted: true,
      status: AttendanceStatus.absent,
    );
    final logs = await repo.getAuditLogs(firstLec.id);
    expect(logs.length, 1);

    // Add detail and attachment on Page 3
    await repo.saveLectureDetail(LectureDetail(
      id: 'det1',
      lectureInstanceId: firstLec.id,
      topic: 'K-Means clustering',
      description: 'Medical leave',
      reasonCategory: 'Medical',
      createdAt: now,
      updatedAt: now,
    ));
    await repo.saveAttachment(Attachment(
      id: 'att1',
      lectureInstanceId: firstLec.id,
      fileName: 'medical_certificate.pdf',
      filePath: '/tmp/medical_certificate.pdf',
      fileType: 'pdf',
      createdAt: now,
    ));

    // Search by attachment name
    final found = await repo.queryLecturesWithDetails(
      sessionId: 's1',
      searchQuery: 'medical_certificate',
    );
    expect(found.length, 1);
    expect(found.first.lecture.attendanceStatus, AttendanceStatus.absent);

    // Export CSV, XLSX, PDF
    final exportService = ExportService();
    final summary = AttendanceEngine.calculateSummary(
        found.map((e) => e.lecture).toList());
    const opts = ExportOptions(
      startDate: '2026-12-14',
      endDate: '2026-12-20',
    );
    final csv = exportService.generateCsvString(found, opts, summary);
    expect(csv.contains('medical_certificate.pdf'), true);
    expect(csv.contains('Medical'), true);

    final xlsx = exportService.generateXlsxBytes(found, opts, summary);
    expect(xlsx.isNotEmpty, true);

    final pdf = await exportService.generatePdfBytes(
      found,
      opts,
      summary,
      sessionTitle: 'Sem VI (B)',
    );
    expect(pdf.isNotEmpty, true);

    await db.close();
  });
}
