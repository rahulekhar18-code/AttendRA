import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const String dbName = 'attendra.db';
  static const int dbVersion = 2;

  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  /// Allows injecting an in-memory or custom database for unit/integration tests.
  void setTestDatabase(Database db) {
    _database = db;
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);
    return openDatabase(
      path,
      version: dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createTables,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
              'ALTER TABLE timetable_slots ADD COLUMN batch_group TEXT');
        }
      },
    );
  }

  static Future<void> createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE student_profiles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        roll_number TEXT NOT NULL DEFAULT '',
        batch TEXT NOT NULL DEFAULT 'B1',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE college_profiles (
        id TEXT PRIMARY KEY,
        college_name TEXT NOT NULL,
        department TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE academic_sessions (
        id TEXT PRIMARY KEY,
        student_profile_id TEXT NOT NULL,
        college_profile_id TEXT NOT NULL,
        session_name TEXT NOT NULL,
        semester TEXT NOT NULL,
        section TEXT NOT NULL,
        teaching_start_date TEXT NOT NULL,
        teaching_end_date TEXT NOT NULL,
        min_attendance_percent REAL NOT NULL DEFAULT 75.0,
        regular_working_days TEXT NOT NULL DEFAULT '[1,2,3,4,5]',
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (student_profile_id) REFERENCES student_profiles(id) ON DELETE CASCADE,
        FOREIGN KEY (college_profile_id) REFERENCES college_profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE subjects (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        code TEXT NOT NULL,
        name TEXT NOT NULL,
        short_name TEXT NOT NULL,
        faculty_name TEXT NOT NULL DEFAULT '',
        color_value INTEGER NOT NULL DEFAULT 4280191205,
        is_lab INTEGER NOT NULL DEFAULT 0,
        is_excluded INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES academic_sessions(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_subjects_session ON subjects(session_id)');

    await db.execute('''
      CREATE TABLE timetable_slots (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        subject_id TEXT NOT NULL,
        weekday INTEGER NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        room TEXT NOT NULL DEFAULT '',
        slot_type TEXT NOT NULL DEFAULT 'REGULAR',
        batch_group TEXT,
        is_excluded INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES academic_sessions(id) ON DELETE CASCADE,
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_timetable_session_day ON timetable_slots(session_id, weekday)');

    await db.execute('''
      CREATE TABLE academic_events (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        title TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'OTHER',
        description TEXT NOT NULL DEFAULT '',
        blocks_teaching INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES academic_sessions(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_events_session_dates ON academic_events(session_id, start_date, end_date)');

    await db.execute('''
      CREATE TABLE holidays (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        date TEXT NOT NULL,
        name TEXT NOT NULL,
        is_rest_day_override INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES academic_sessions(id) ON DELETE CASCADE,
        UNIQUE(session_id, date)
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_holidays_session_date ON holidays(session_id, date)');

    await db.execute('''
      CREATE TABLE lecture_instances (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        subject_id TEXT NOT NULL,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        lecture_type TEXT NOT NULL DEFAULT 'REGULAR',
        source_timetable_slot_id TEXT,
        rescheduled_from_id TEXT,
        conducted INTEGER NOT NULL DEFAULT 1,
        attendance_status TEXT NOT NULL DEFAULT 'PENDING',
        is_cancelled INTEGER NOT NULL DEFAULT 0,
        is_rescheduled INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES academic_sessions(id) ON DELETE CASCADE,
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_lectures_session_date ON lecture_instances(session_id, date)');
    await db.execute(
        'CREATE INDEX idx_lectures_subject ON lecture_instances(subject_id, date)');

    await db.execute('''
      CREATE TABLE lecture_details (
        id TEXT PRIMARY KEY,
        lecture_instance_id TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL DEFAULT '',
        topic TEXT NOT NULL DEFAULT '',
        personal_note TEXT NOT NULL DEFAULT '',
        reason_category TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (lecture_instance_id) REFERENCES lecture_instances(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE attachments (
        id TEXT PRIMARY KEY,
        lecture_instance_id TEXT NOT NULL,
        file_name TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_type TEXT NOT NULL DEFAULT 'other',
        file_size_bytes INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (lecture_instance_id) REFERENCES lecture_instances(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_attachments_lecture ON attachments(lecture_instance_id)');

    await db.execute('''
      CREATE TABLE attendance_audit_logs (
        id TEXT PRIMARY KEY,
        lecture_instance_id TEXT NOT NULL,
        subject_id TEXT NOT NULL,
        lecture_date TEXT NOT NULL,
        previous_value TEXT NOT NULL,
        new_value TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (lecture_instance_id) REFERENCES lecture_instances(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_audit_lecture ON attendance_audit_logs(lecture_instance_id)');

    await db.execute('''
      CREATE TABLE app_settings (
        id TEXT PRIMARY KEY,
        theme_mode TEXT NOT NULL DEFAULT 'system',
        daily_reminder_enabled INTEGER NOT NULL DEFAULT 1,
        daily_reminder_hour INTEGER NOT NULL DEFAULT 22,
        daily_reminder_minute INTEGER NOT NULL DEFAULT 0,
        low_attendance_alert_enabled INTEGER NOT NULL DEFAULT 1,
        event_reminder_enabled INTEGER NOT NULL DEFAULT 1,
        onboarding_completed INTEGER NOT NULL DEFAULT 0,
        active_session_id TEXT,
        mark_thresholds_json TEXT NOT NULL
      )
    ''');
  }
}
