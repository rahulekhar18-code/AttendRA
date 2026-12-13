import 'package:uuid/uuid.dart';

import '../../data/models/academic_event.dart';
import '../../data/models/holiday.dart';
import '../../data/models/subject.dart';
import '../../data/models/timetable_slot.dart';

class PresetTimetableSlotDef {
  final String subjectShortName;
  final int weekday; // 1=Mon .. 5=Fri
  final String startTime;
  final String endTime;
  final String room;
  final String slotType;
  final String? batchGroup;
  final bool isExcluded;

  const PresetTimetableSlotDef({
    required this.subjectShortName,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.room = '',
    this.slotType = 'REGULAR',
    this.batchGroup,
    this.isExcluded = false,
  });
}

class PresetSubjectDef {
  final String code;
  final String name;
  final String shortName;
  final String facultyName;
  final int colorValue;
  final bool isLab;
  final bool isExcluded;

  const PresetSubjectDef({
    required this.code,
    required this.name,
    required this.shortName,
    this.facultyName = '',
    required this.colorValue,
    this.isLab = false,
    this.isExcluded = false,
  });
}

class YcceTimetablePreset {
  final String id;
  final String label;
  final String branch; // IT or CSD
  final String department;
  final String semester;
  final String section;
  final List<PresetSubjectDef> subjects;
  final List<PresetTimetableSlotDef> slots;
  final Map<int, String> recessStartByWeekday;

  const YcceTimetablePreset({
    required this.id,
    required this.label,
    required this.branch,
    required this.department,
    required this.semester,
    required this.section,
    required this.subjects,
    required this.slots,
    required this.recessStartByWeekday,
  });
}

class YccePresets {
  static const _uuid = Uuid();

  static const String defaultCollege =
      'Yeshwantrao Chavan College of Engineering, Nagpur (YCCE)';
  static const String defaultDepartment = 'Information Technology';
  static const String defaultSessionName = '2026-2027';
  static const String defaultStartDate = '2026-12-14';
  static const String defaultEndDate = '2027-04-06';

  /// Infers Batch (B1-B4) from a numeric roll number using YCCE section ranges.
  static String? inferBatchFromRoll(String rollRaw, {String section = 'B'}) {
    final digits = RegExp(r'\d+').firstMatch(rollRaw.trim())?.group(0);
    if (digits == null) return null;
    final num = int.tryParse(digits);
    if (num == null) return null;
    final local = num % 100;
    if (local >= 1 && local <= 19) return 'B1';
    if (local >= 20 && local <= 39) return 'B2';
    if (local >= 40 && local <= 59) return 'B3';
    if (local >= 60 && local <= 99) return 'B4';
    return null;
  }

  static List<AcademicEvent> buildDefaultAcademicEvents(String sessionId) {
    final now = DateTime.now().toIso8601String();
    return [
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Commencement of Teaching (4th & 6th Sem)',
        startDate: '2026-12-14',
        endDate: '2026-12-14',
        category: 'OTHER',
        description: 'Even Semester 2026-27 classes commence (W.e.f. 14.12.2026)',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Title Finalization Seminar (VI Sem)',
        startDate: '2026-12-30',
        endDate: '2026-12-31',
        category: 'SEMINAR',
        description: 'Project Phase-I title finalization seminar for VI Sem',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Yash Cultural Fest (No Teaching)',
        startDate: '2027-01-20',
        endDate: '2027-01-23',
        category: 'FEST',
        description: 'Teaching suspended during Yash Cultural Fest',
        blocksTeaching: true,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'In-Semester Feedback',
        startDate: '2027-02-01',
        endDate: '2027-02-03',
        category: 'FEEDBACK',
        description: 'Student in-semester feedback collection',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Mid Semester Examination (MSE)-I (4th & 6th Sem)',
        startDate: '2027-02-05',
        endDate: '2027-02-11',
        category: 'EXAM',
        description: 'MSE-I examinations for 4th & 6th Semester',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Low Attendance List Display (<75%)',
        startDate: '2027-02-06',
        endDate: '2027-02-06',
        category: 'DEADLINE',
        description: 'Attendance computed from 14.12.2026 to 03.02.2027',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Parent Teacher Meeting',
        startDate: '2027-02-12',
        endDate: '2027-02-13',
        category: 'OTHER',
        description: 'Parent Teacher Meeting for low attendance / performance',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Progress Seminar-II (VI Sem)',
        startDate: '2027-04-01',
        endDate: '2027-04-02',
        category: 'SEMINAR',
        description: 'Progress Seminar-II of VI Semester',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Potential Detention List Display',
        startDate: '2027-04-02',
        endDate: '2027-04-02',
        category: 'DEADLINE',
        description: 'Attendance computed from 14.12.2026 to 31.03.2027',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'End of Teaching (Attendance Cut-off)',
        startDate: '2027-04-06',
        endDate: '2027-04-06',
        category: 'DEADLINE',
        description:
            'End of teaching for all classes; attendance computed till this date',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Mid Semester Examination (MSE)-II (4th & 6th Sem)',
        startDate: '2027-04-08',
        endDate: '2027-04-16',
        category: 'EXAM',
        description: 'MSE-II examinations for 4th & 6th Semester',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'Submission of Final Detention List',
        startDate: '2027-04-10',
        endDate: '2027-04-10',
        category: 'DEADLINE',
        description: 'Final detention list submission to Dean Academic Matters',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'RE-MSE Examination (4th & 6th Sem)',
        startDate: '2027-04-17',
        endDate: '2027-04-20',
        category: 'EXAM',
        description: 'Re-MSE examination for 4th & 6th Semester',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
      AcademicEvent(
        id: _uuid.v4(),
        sessionId: sessionId,
        title: 'End Semester Examination (ESE) & Practicals',
        startDate: '2027-04-23',
        endDate: '2027-05-15',
        category: 'EXAM',
        description: 'ESE including practicals & VI Sem Project Phase-I viva',
        blocksTeaching: false,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  /// Kalnirnay / Maharashtra Government Public Holidays (Dec 2026 - Dec 2027).
  static List<Holiday> buildDefaultHolidays(String sessionId) {
    final now = DateTime.now().toIso8601String();
    const items = <(String date, String name)>[
      ('2026-12-25', 'Christmas'),
      ('2027-01-26', 'Republic Day'),
      ('2027-02-19', 'Chhatrapati Shivaji Maharaj Jayanti'),
      ('2027-03-06', 'Maha Shivratri'),
      ('2027-03-11', 'Ramzan Eid (Id-ul-Fitr)'),
      ('2027-03-22', 'Holi (Dhulivandan)'),
      ('2027-03-26', 'Good Friday'),
      ('2027-04-07', 'Gudi Padwa'),
      ('2027-04-14', 'Dr. Babasaheb Ambedkar Jayanti'),
      ('2027-04-15', 'Ram Navami'),
      ('2027-04-18', 'Mahavir Jayanti'),
      ('2027-05-01', 'Maharashtra Din'),
      ('2027-05-18', 'Bakri Id (Id-uz-Zuha)'),
      ('2027-05-20', 'Buddha Purnima'),
      ('2027-06-15', 'Muharram'),
      ('2027-08-15', 'Independence Day / Parsi New Year'),
      ('2027-09-04', 'Ganesh Chaturthi'),
      ('2027-10-02', 'Mahatma Gandhi Jayanti'),
      ('2027-10-09', 'Dussehra (Vijaya Dashami)'),
      ('2027-10-29', 'Diwali (Lakshmi Pujan)'),
      ('2027-10-30', 'Diwali (Bali Pratipada)'),
      ('2027-11-14', 'Guru Nanak Jayanti'),
      ('2027-12-25', 'Christmas'),
    ];
    return items
        .map(
          (item) => Holiday(
            id: _uuid.v4(),
            sessionId: sessionId,
            date: item.$1,
            name: item.$2,
            createdAt: now,
          ),
        )
        .toList();
  }

  static final List<YcceTimetablePreset> presets = [
    _itViSecB,
    _itViSecA,
    _itViSecC,
    _itIvSecA,
    _itIvSecB,
    _itIvSecC,
    _csdIvSecA,
    _csdViSecA,
  ];

  static ({List<Subject> subjects, List<TimetableSlot> slots}) instantiatePreset(
    YcceTimetablePreset preset,
    String sessionId,
  ) {
    final now = DateTime.now().toIso8601String();
    final subjects = <Subject>[];
    final subjectByShort = <String, Subject>{};

    for (final s in preset.subjects) {
      final subj = Subject(
        id: _uuid.v4(),
        sessionId: sessionId,
        code: s.code,
        name: s.name,
        shortName: s.shortName,
        facultyName: s.facultyName,
        colorValue: s.colorValue,
        isLab: s.isLab,
        isExcluded: s.isExcluded,
        createdAt: now,
        updatedAt: now,
      );
      subjects.add(subj);
      subjectByShort[s.shortName] = subj;
    }

    final slots = <TimetableSlot>[];
    for (final sl in preset.slots) {
      final subj = subjectByShort[sl.subjectShortName];
      if (subj == null) continue;
      slots.add(
        TimetableSlot(
          id: _uuid.v4(),
          sessionId: sessionId,
          subjectId: subj.id,
          weekday: sl.weekday,
          startTime: sl.startTime,
          endTime: sl.endTime,
          room: sl.room,
          slotType: sl.slotType,
          batchGroup: sl.batchGroup,
          isExcluded: sl.isExcluded || subj.isExcluded,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    return (subjects: subjects, slots: slots);
  }

  // --- IT-VI (SEC-B) ---
  static const _itViSecB = YcceTimetablePreset(
    id: 'it_vi_b',
    label: 'IT - Sem VI (Section B)',
    branch: 'IT',
    department: 'Information Technology',
    semester: 'VI',
    section: 'B',
    recessStartByWeekday: {1: '12:00', 2: '13:00', 3: '13:00', 4: '13:00', 5: '13:00'},
    subjects: [
      PresetSubjectDef(
          code: '23IT1601',
          name: 'Design and Analysis of Algorithm',
          shortName: 'DAA',
          facultyName: 'Dr. B.U. Bawankar',
          colorValue: 0xFF1E88E5),
      PresetSubjectDef(
          code: '23IT1602',
          name: 'Lab: Design and Analysis of Algorithm',
          shortName: 'DAA LAB',
          facultyName: 'BUB / SSC / KGW',
          colorValue: 0xFF00897B,
          isLab: true),
      PresetSubjectDef(
          code: '23IT1603',
          name: 'Artificial Intelligence',
          shortName: 'AI',
          facultyName: 'Dr. K.K. Bhoyar',
          colorValue: 0xFF8E24AA),
      PresetSubjectDef(
          code: '23IT1604',
          name: 'Lab: Artificial Intelligence',
          shortName: 'AI LAB',
          facultyName: 'KKB / SGK',
          colorValue: 0xFFD81B60,
          isLab: true),
      PresetSubjectDef(
          code: '23IT1605',
          name: 'Design Thinking and Research Methodology',
          shortName: 'DTRM',
          facultyName: 'Dr. S.G. Kale',
          colorValue: 0xFFFB8C00),
      PresetSubjectDef(
          code: '23IT1606',
          name: 'Lab: Customer Relationship Management',
          shortName: 'CRM LAB',
          facultyName: 'PGD / PSK / VDA',
          colorValue: 0xFF43A047,
          isLab: true),
      PresetSubjectDef(
          code: '23IT1622',
          name: 'PE-II (DS / NNFL / NLP / BI / QC)',
          shortName: 'PE-II',
          facultyName: 'ADG / KKB / SGK / PGJ / NRW',
          colorValue: 0xFF3949AB),
      PresetSubjectDef(
          code: '23IT1643',
          name: 'PE-III (JFSD / DNFD / G.AI / CC / IOT)',
          shortName: 'PE-III',
          facultyName: 'JRY / KHG / PGJ / RCD / VDA',
          colorValue: 0xFF00ACC1),
      PresetSubjectDef(
          code: '23IT1644',
          name: 'PE-III Lab (JFSD / DNFD / G.AI / CC / IOT)',
          shortName: 'PE-III LAB',
          facultyName: 'JRY / KHG / PGJ / RCD / VDA',
          colorValue: 0xFF00796B,
          isLab: true),
      PresetSubjectDef(
          code: 'MDM4IT104',
          name: 'MDM-IV (ADUS / ITB / JFS)',
          shortName: 'MDM-IV',
          facultyName: 'VDA / KGW / JRY',
          colorValue: 0xFF5E35B1),
    ],
    slots: [
      // Monday
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-401/402/409'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 1, startTime: '10:00', endTime: '11:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 1, startTime: '11:00', endTime: '12:00', room: 'NSC-402/401/409'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-307/308', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-211/306', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 1, startTime: '15:00', endTime: '16:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 1, startTime: '16:00', endTime: '17:00', room: 'NSC-401/402/409'),
      // Tuesday
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-401/402/409'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 2, startTime: '10:00', endTime: '11:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 2, startTime: '11:00', endTime: '12:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 2, startTime: '12:00', endTime: '13:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 2, startTime: '14:00', endTime: '15:00', room: 'NSC-401/402/409'),
      // Wednesday
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 3, startTime: '10:00', endTime: '11:00', room: 'NSC-401/402/409'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 3, startTime: '11:00', endTime: '12:00', room: 'NSC-402/401/409'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 3, startTime: '12:00', endTime: '13:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'AI LAB', weekday: 3, startTime: '15:00', endTime: '17:00', room: 'NSC-209/212', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 3, startTime: '15:00', endTime: '17:00', room: 'NSC-210/211', batchGroup: 'B3,B4'),
      // Thursday
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 4, startTime: '10:00', endTime: '12:00', room: 'NSC-407/408', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'AI LAB', weekday: 4, startTime: '10:00', endTime: '12:00', room: 'NSC-105', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 4, startTime: '12:00', endTime: '13:00', room: 'NSC-401/402/409'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 4, startTime: '14:00', endTime: '15:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 4, startTime: '15:00', endTime: '17:00', room: 'NSC-102/107'),
      // Friday
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-505', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-101/107', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 5, startTime: '12:00', endTime: '13:00', room: 'NSC-402/401/409'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 5, startTime: '15:00', endTime: '17:00', room: 'NSC-102/212'),
    ],
  );

  // --- IT-VI (SEC-A) ---
  static const _itViSecA = YcceTimetablePreset(
    id: 'it_vi_a',
    label: 'IT - Sem VI (Section A)',
    branch: 'IT',
    department: 'Information Technology',
    semester: 'VI',
    section: 'A',
    recessStartByWeekday: {1: '12:00', 2: '12:00', 3: '12:00', 4: '13:00', 5: '13:00'},
    subjects: [
      PresetSubjectDef(code: '23IT1601', name: 'Design and Analysis of Algorithm', shortName: 'DAA', facultyName: 'Ms. P.G. Dhawane', colorValue: 0xFF1E88E5),
      PresetSubjectDef(code: '23IT1602', name: 'Lab: Design and Analysis of Algorithm', shortName: 'DAA LAB', facultyName: 'PGD / JRY / SSC', colorValue: 0xFF00897B, isLab: true),
      PresetSubjectDef(code: '23IT1603', name: 'Artificial Intelligence', shortName: 'AI', facultyName: 'Prof. C.N. Rokde', colorValue: 0xFF8E24AA),
      PresetSubjectDef(code: '23IT1604', name: 'Lab: Artificial Intelligence', shortName: 'AI LAB', facultyName: 'CNR / KRG / KKB', colorValue: 0xFFD81B60, isLab: true),
      PresetSubjectDef(code: '23IT1605', name: 'Design Thinking and Research Methodology', shortName: 'DTRM', facultyName: 'Dr. U.H. Gawande', colorValue: 0xFFFB8C00),
      PresetSubjectDef(code: '23IT1606', name: 'Lab: Customer Relationship Management', shortName: 'CRM LAB', facultyName: 'ADG / MST / RBC', colorValue: 0xFF43A047, isLab: true),
      PresetSubjectDef(code: '23IT1622', name: 'PE-II (DS / NNFL / NLP / BI / QC)', shortName: 'PE-II', facultyName: 'ADG / KKB / SGK / PGJ / NRW', colorValue: 0xFF3949AB),
      PresetSubjectDef(code: '23IT1643', name: 'PE-III (JFSD / DNFD / G.AI / CC / IOT)', shortName: 'PE-III', facultyName: 'JRY / KHG / PGJ / RCD / VDA', colorValue: 0xFF00ACC1),
      PresetSubjectDef(code: '23IT1644', name: 'PE-III Lab (JFSD / DNFD / G.AI / CC / IOT)', shortName: 'PE-III LAB', facultyName: 'JRY / KHG / PGJ / RCD / VDA', colorValue: 0xFF00796B, isLab: true),
      PresetSubjectDef(code: 'MDM4IT104', name: 'MDM-IV (ADUS / ITB / JFS)', shortName: 'MDM-IV', facultyName: 'VDA / KGW / JRY', colorValue: 0xFF5E35B1),
    ],
    slots: [
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 1, startTime: '10:00', endTime: '11:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 1, startTime: '11:00', endTime: '12:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-209', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-201/212', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 1, startTime: '15:00', endTime: '16:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 1, startTime: '16:00', endTime: '17:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 2, startTime: '10:00', endTime: '11:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 2, startTime: '11:00', endTime: '12:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 2, startTime: '13:00', endTime: '14:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 2, startTime: '14:00', endTime: '15:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 2, startTime: '15:00', endTime: '17:00', room: 'NSC-211/306', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 2, startTime: '15:00', endTime: '17:00', room: 'NSC-210/212', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 3, startTime: '10:00', endTime: '11:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 3, startTime: '11:00', endTime: '12:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'AI LAB', weekday: 3, startTime: '13:00', endTime: '15:00', room: 'NSC-209/201', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 3, startTime: '13:00', endTime: '15:00', room: 'NSC-210/212', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 4, startTime: '10:00', endTime: '11:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 4, startTime: '12:00', endTime: '13:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 4, startTime: '14:00', endTime: '15:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 4, startTime: '15:00', endTime: '17:00', room: 'NSC-102/107'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-306/211', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'AI LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-201/212', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 5, startTime: '12:00', endTime: '13:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 5, startTime: '15:00', endTime: '17:00', room: 'NSC-102/212'),
    ],
  );

  // --- IT-VI (SEC-C) ---
  static const _itViSecC = YcceTimetablePreset(
    id: 'it_vi_c',
    label: 'IT - Sem VI (Section C)',
    branch: 'IT',
    department: 'Information Technology',
    semester: 'VI',
    section: 'C',
    recessStartByWeekday: {1: '12:00', 2: '13:00', 3: '12:00', 4: '13:00', 5: '13:00'},
    subjects: [
      PresetSubjectDef(code: '23IT1601', name: 'Design and Analysis of Algorithm', shortName: 'DAA', facultyName: 'Dr. Nisha R. Wankhede', colorValue: 0xFF1E88E5),
      PresetSubjectDef(code: '23IT1602', name: 'Lab: Design and Analysis of Algorithm', shortName: 'DAA LAB', facultyName: 'NRW / JRY / BUB', colorValue: 0xFF00897B, isLab: true),
      PresetSubjectDef(code: '23IT1603', name: 'Artificial Intelligence', shortName: 'AI', facultyName: 'Ms. K.R. Gavhale', colorValue: 0xFF8E24AA),
      PresetSubjectDef(code: '23IT1604', name: 'Lab: Artificial Intelligence', shortName: 'AI LAB', facultyName: 'PGJ / KRG', colorValue: 0xFFD81B60, isLab: true),
      PresetSubjectDef(code: '23IT1605', name: 'Design Thinking and Research Methodology', shortName: 'DTRM', facultyName: 'Dr. U.H. Gawande', colorValue: 0xFFFB8C00),
      PresetSubjectDef(code: '23IT1606', name: 'Lab: Customer Relationship Management', shortName: 'CRM LAB', facultyName: 'KGW / BBM / PSK / PDM', colorValue: 0xFF43A047, isLab: true),
      PresetSubjectDef(code: '23IT1622', name: 'PE-II (DS / NNFL / NLP / BI / QC)', shortName: 'PE-II', facultyName: 'ADG / KKB / SGK / PGJ / NRW', colorValue: 0xFF3949AB),
      PresetSubjectDef(code: '23IT1643', name: 'PE-III (JFSD / DNFD / G.AI / CC / IOT)', shortName: 'PE-III', facultyName: 'JRY / KHG / PGJ / RCD / VDA', colorValue: 0xFF00ACC1),
      PresetSubjectDef(code: '23IT1644', name: 'PE-III Lab (JFSD / DNFD / G.AI / CC / IOT)', shortName: 'PE-III LAB', facultyName: 'JRY / KHG / PGJ / RCD / VDA', colorValue: 0xFF00796B, isLab: true),
      PresetSubjectDef(code: 'MDM4IT104', name: 'MDM-IV (ADUS / ITB / JFS)', shortName: 'MDM-IV', facultyName: 'VDA / KGW / JRY', colorValue: 0xFF5E35B1),
    ],
    slots: [
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 1, startTime: '10:00', endTime: '11:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 1, startTime: '11:00', endTime: '12:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-505', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'AI LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-101/107', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 1, startTime: '15:00', endTime: '16:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 1, startTime: '16:00', endTime: '17:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 2, startTime: '10:00', endTime: '12:00', room: 'NSC-211/212', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 2, startTime: '10:00', endTime: '12:00', room: 'NSC-209/210', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 2, startTime: '12:00', endTime: '13:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 2, startTime: '14:00', endTime: '15:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'AI LAB', weekday: 2, startTime: '15:00', endTime: '17:00', room: 'NSC-102', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 2, startTime: '15:00', endTime: '17:00', room: 'NSC-212/306', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-IV', weekday: 3, startTime: '10:00', endTime: '11:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 3, startTime: '11:00', endTime: '12:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 3, startTime: '13:00', endTime: '15:00', room: 'NSC-102', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CRM LAB', weekday: 3, startTime: '13:00', endTime: '15:00', room: 'NSC-105', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 4, startTime: '10:00', endTime: '11:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 4, startTime: '11:00', endTime: '12:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'PE-II', weekday: 4, startTime: '12:00', endTime: '13:00', room: 'NSC-401'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 4, startTime: '15:00', endTime: '17:00', room: 'NSC-102/107'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 5, startTime: '10:00', endTime: '11:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'AI', weekday: 5, startTime: '11:00', endTime: '12:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 5, startTime: '12:00', endTime: '13:00', room: 'NSC-402'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 5, startTime: '15:00', endTime: '17:00', room: 'NSC-102/212'),
    ],
  );

  // --- IT-IV (SEC-A) ---
  static const _itIvSecA = YcceTimetablePreset(
    id: 'it_iv_a',
    label: 'IT - Sem IV (Section A)',
    branch: 'IT',
    department: 'Information Technology',
    semester: 'IV',
    section: 'A',
    recessStartByWeekday: {1: '13:00', 2: '13:00', 3: '13:00', 4: '13:00', 5: '12:00'},
    subjects: [
      PresetSubjectDef(code: '23IT1401', name: 'Discrete Mathematics and Graph Theory', shortName: 'DMGT', facultyName: 'Ms. P.G. Dhawane', colorValue: 0xFF1E88E5),
      PresetSubjectDef(code: '23IT1402', name: 'Digital Circuits and Microprocessor', shortName: 'DCM', facultyName: 'Mrs. P.V. Matre', colorValue: 0xFF8E24AA),
      PresetSubjectDef(code: '23IT1403', name: 'Lab: Digital Circuits & Microprocessor', shortName: 'DCM LAB', facultyName: 'PVM / BBM / WPS', colorValue: 0xFFD81B60, isLab: true),
      PresetSubjectDef(code: '23IT1404', name: 'Computer Network', shortName: 'CN', facultyName: 'Mr. M.K. Hadap', colorValue: 0xFF00897B),
      PresetSubjectDef(code: '23IT1405', name: 'Lab: Computer Network', shortName: 'CN LAB', facultyName: 'MKH / MKW', colorValue: 0xFF00796B, isLab: true),
      PresetSubjectDef(code: '23IT1406', name: 'Lab: Software Lab-2', shortName: 'S/W LAB', facultyName: 'CNR / BBM / KHG / PSK', colorValue: 0xFF5D4037, isLab: true),
      PresetSubjectDef(code: '23GE1401', name: 'Entrepreneurship Development', shortName: 'ED', facultyName: 'Ms. V.D. Bhandarkar', colorValue: 0xFFFB8C00),
      PresetSubjectDef(code: '23IT1408', name: 'Cyber Laws', shortName: 'CL', facultyName: 'Mrs. W.P. Siraskar', colorValue: 0xFFEC407A),
      PresetSubjectDef(code: 'OE-II', name: 'Open Elective-II', shortName: 'OE-II', facultyName: 'Dr. G.M. Dhote', colorValue: 0xFF3949AB),
      PresetSubjectDef(code: 'MDM2IT', name: 'MDM-II (CS / DWP / CSF)', shortName: 'MDM-II', facultyName: 'MST / SSC / PSK', colorValue: 0xFF5E35B1),
      PresetSubjectDef(code: '23GE1405', name: 'Marathi / Hindi Language', shortName: 'MIL', facultyName: 'HMW / CMB / GSB / MDP', colorValue: 0xFF795548),
      PresetSubjectDef(code: '23IT1407', name: 'Lab: Adv. Python Programming', shortName: 'APP LAB', facultyName: 'BUB / SGK / NRW / PDM', colorValue: 0xFF43A047, isLab: true),
    ],
    slots: [
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 1, startTime: '10:00', endTime: '11:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 1, startTime: '11:00', endTime: '12:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'CL', weekday: 1, startTime: '12:00', endTime: '13:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 1, startTime: '14:00', endTime: '15:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'DCM LAB', weekday: 1, startTime: '15:00', endTime: '17:00', room: 'NSC-209/210', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 1, startTime: '15:00', endTime: '17:00', room: 'NSC-211/212', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 2, startTime: '10:00', endTime: '11:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 2, startTime: '11:00', endTime: '12:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'CL', weekday: 2, startTime: '12:00', endTime: '13:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'S/W LAB', weekday: 2, startTime: '14:00', endTime: '16:00', room: 'NSC-201/209'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 2, startTime: '16:00', endTime: '17:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 3, startTime: '10:00', endTime: '12:00', room: 'NSC-505'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 3, startTime: '12:00', endTime: '13:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 3, startTime: '14:00', endTime: '15:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 4, startTime: '10:00', endTime: '11:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 4, startTime: '11:00', endTime: '12:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 4, startTime: '12:00', endTime: '13:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 4, startTime: '14:00', endTime: '15:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 4, startTime: '15:00', endTime: '16:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-210/209', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DCM LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-209/210', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 5, startTime: '13:00', endTime: '14:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-501'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 5, startTime: '15:00', endTime: '17:00', room: 'NSC-505'),
    ],
  );

  // --- IT-IV (SEC-B) ---
  static const _itIvSecB = YcceTimetablePreset(
    id: 'it_iv_b',
    label: 'IT - Sem IV (Section B)',
    branch: 'IT',
    department: 'Information Technology',
    semester: 'IV',
    section: 'B',
    recessStartByWeekday: {1: '13:00', 2: '13:00', 3: '13:00', 4: '13:00', 5: '12:00'},
    subjects: [
      PresetSubjectDef(code: '23IT1401', name: 'Discrete Mathematics and Graph Theory', shortName: 'DMGT', facultyName: 'Ms. R.B. Chirwatkar', colorValue: 0xFF1E88E5),
      PresetSubjectDef(code: '23IT1402', name: 'Digital Circuits and Microprocessor', shortName: 'DCM', facultyName: 'Mrs. W.P. Siraskar', colorValue: 0xFF8E24AA),
      PresetSubjectDef(code: '23IT1403', name: 'Lab: Digital Circuits & Microprocessor', shortName: 'DCM LAB', facultyName: 'WPS / PVM', colorValue: 0xFFD81B60, isLab: true),
      PresetSubjectDef(code: '23IT1404', name: 'Computer Network', shortName: 'CN', facultyName: 'Dr. A.D. Gaikwad', colorValue: 0xFF00897B),
      PresetSubjectDef(code: '23IT1405', name: 'Lab: Computer Network', shortName: 'CN LAB', facultyName: 'ADG / MKW / KGW', colorValue: 0xFF00796B, isLab: true),
      PresetSubjectDef(code: '23IT1406', name: 'Lab: Software Lab-2', shortName: 'S/W LAB', facultyName: 'KHG / MKW / MST / BBM', colorValue: 0xFF5D4037, isLab: true),
      PresetSubjectDef(code: '23GE1401', name: 'Entrepreneurship Development', shortName: 'ED', facultyName: 'Ms. V.D. Bhandarkar', colorValue: 0xFFFB8C00),
      PresetSubjectDef(code: '23IT1408', name: 'Cyber Laws', shortName: 'CL', facultyName: 'Dr. K.H. Gudadhe', colorValue: 0xFFEC407A),
      PresetSubjectDef(code: 'OE-II', name: 'Open Elective-II', shortName: 'OE-II', facultyName: 'Prof. M.M. Dakhore', colorValue: 0xFF3949AB),
      PresetSubjectDef(code: 'MDM2IT', name: 'MDM-II (CS / DWP / CSF)', shortName: 'MDM-II', facultyName: 'MST / SSC / PSK', colorValue: 0xFF5E35B1),
      PresetSubjectDef(code: '23GE1405', name: 'Marathi / Hindi Language', shortName: 'MIL', facultyName: 'HMW / CMB / GSB / MDP', colorValue: 0xFF795548),
      PresetSubjectDef(code: '23IT1407', name: 'Lab: Adv. Python Programming', shortName: 'APP LAB', facultyName: 'CNR / SSC / MST / KRG', colorValue: 0xFF43A047, isLab: true),
    ],
    slots: [
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'DCM LAB', weekday: 1, startTime: '10:00', endTime: '12:00', room: 'NSC-201/209', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 1, startTime: '10:00', endTime: '12:00', room: 'NSC-211/210', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 1, startTime: '12:00', endTime: '13:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 1, startTime: '14:00', endTime: '15:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 1, startTime: '15:00', endTime: '17:00', room: 'NSC-505'),
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'S/W LAB', weekday: 2, startTime: '10:00', endTime: '12:00', room: 'NSC-505'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 2, startTime: '12:00', endTime: '13:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 2, startTime: '15:00', endTime: '16:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 3, startTime: '10:00', endTime: '11:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 3, startTime: '11:00', endTime: '12:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 3, startTime: '12:00', endTime: '13:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'CL', weekday: 3, startTime: '14:00', endTime: '15:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 3, startTime: '15:00', endTime: '17:00', room: 'NSC-505'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 4, startTime: '10:00', endTime: '11:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 4, startTime: '11:00', endTime: '12:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 4, startTime: '12:00', endTime: '13:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 4, startTime: '14:00', endTime: '15:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 4, startTime: '15:00', endTime: '16:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'CL', weekday: 5, startTime: '10:00', endTime: '11:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 5, startTime: '11:00', endTime: '12:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 5, startTime: '13:00', endTime: '14:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-502'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 5, startTime: '15:00', endTime: '17:00', room: 'NSC-105', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DCM LAB', weekday: 5, startTime: '15:00', endTime: '17:00', room: 'NSC-201/209', batchGroup: 'B3,B4'),
    ],
  );

  // --- IT-IV (SEC-C) ---
  static const _itIvSecC = YcceTimetablePreset(
    id: 'it_iv_c',
    label: 'IT - Sem IV (Section C)',
    branch: 'IT',
    department: 'Information Technology',
    semester: 'IV',
    section: 'C',
    recessStartByWeekday: {1: '13:00', 2: '12:00', 3: '13:00', 4: '13:00', 5: '12:00'},
    subjects: [
      PresetSubjectDef(code: '23IT1401', name: 'Discrete Mathematics and Graph Theory', shortName: 'DMGT', facultyName: 'Ms. Priya D. Motaghare', colorValue: 0xFF1E88E5),
      PresetSubjectDef(code: '23IT1402', name: 'Digital Circuits and Microprocessor', shortName: 'DCM', facultyName: 'Mr. B.B. Mandal', colorValue: 0xFF8E24AA),
      PresetSubjectDef(code: '23IT1403', name: 'Lab: Digital Circuits & Microprocessor', shortName: 'DCM LAB', facultyName: 'PVM / BBM / WPS', colorValue: 0xFFD81B60, isLab: true),
      PresetSubjectDef(code: '23IT1404', name: 'Computer Network', shortName: 'CN', facultyName: 'Mrs. M.K. Wagh', colorValue: 0xFF00897B),
      PresetSubjectDef(code: '23IT1405', name: 'Lab: Computer Network', shortName: 'CN LAB', facultyName: 'RCD / MKW / WPS', colorValue: 0xFF00796B, isLab: true),
      PresetSubjectDef(code: '23IT1406', name: 'Lab: Software Lab-2', shortName: 'S/W LAB', facultyName: 'PSK / RBC / KGW / PDM', colorValue: 0xFF5D4037, isLab: true),
      PresetSubjectDef(code: '23GE1401', name: 'Entrepreneurship Development', shortName: 'ED', facultyName: 'Ms. V.D. Bhandarkar', colorValue: 0xFFFB8C00),
      PresetSubjectDef(code: '23IT1408', name: 'Cyber Laws', shortName: 'CL', facultyName: 'Dr. B.U. Bawankar', colorValue: 0xFFEC407A),
      PresetSubjectDef(code: 'OE-II', name: 'Open Elective-II', shortName: 'OE-II', facultyName: 'Prof. P.V. Lande', colorValue: 0xFF3949AB),
      PresetSubjectDef(code: 'MDM2IT', name: 'MDM-II (CS / DWP / CSF)', shortName: 'MDM-II', facultyName: 'MST / SSC / PSK', colorValue: 0xFF5E35B1),
      PresetSubjectDef(code: '23GE1405', name: 'Marathi / Hindi Language', shortName: 'MIL', facultyName: 'HMW / CMB / GSB / MDP', colorValue: 0xFF795548),
      PresetSubjectDef(code: '23IT1407', name: 'Lab: Adv. Python Programming', shortName: 'APP LAB', facultyName: 'VDA / PDM / RBC / KGW', colorValue: 0xFF43A047, isLab: true),
    ],
    slots: [
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'S/W LAB', weekday: 1, startTime: '10:00', endTime: '12:00', room: 'NSC-212/306'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 1, startTime: '12:00', endTime: '13:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 1, startTime: '14:00', endTime: '15:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'CL', weekday: 2, startTime: '10:00', endTime: '11:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 2, startTime: '11:00', endTime: '12:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 2, startTime: '13:00', endTime: '15:00', room: 'NSC-505'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 2, startTime: '15:00', endTime: '16:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 2, startTime: '16:00', endTime: '17:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'DCM LAB', weekday: 3, startTime: '10:00', endTime: '12:00', room: 'NSC-306/201', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 3, startTime: '10:00', endTime: '12:00', room: 'NSC-211/212', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 3, startTime: '14:00', endTime: '15:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 3, startTime: '15:00', endTime: '16:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'CL', weekday: 3, startTime: '16:00', endTime: '17:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 4, startTime: '10:00', endTime: '12:00', room: 'NSC-209/210', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DCM LAB', weekday: 4, startTime: '10:00', endTime: '12:00', room: 'NSC-201/306', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 4, startTime: '12:00', endTime: '13:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 4, startTime: '14:00', endTime: '15:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 4, startTime: '15:00', endTime: '16:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 4, startTime: '16:00', endTime: '17:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'DMGT', weekday: 5, startTime: '10:00', endTime: '11:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'DCM', weekday: 5, startTime: '11:00', endTime: '12:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 5, startTime: '13:00', endTime: '14:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-506'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 5, startTime: '15:00', endTime: '17:00', room: 'NSC-306/307'),
    ],
  );

  // --- CSD-IV (SEC-A) ---
  static const _csdIvSecA = YcceTimetablePreset(
    id: 'csd_iv_a',
    label: 'CSD - Sem IV (Section A)',
    branch: 'CSD',
    department: 'Computer Science & Design (IT Dept)',
    semester: 'IV',
    section: 'A',
    recessStartByWeekday: {1: '12:00', 2: '12:00', 3: '12:00', 4: '12:00', 5: '12:00'},
    subjects: [
      PresetSubjectDef(code: '23GE1403', name: 'Linear Algebra', shortName: 'LA', facultyName: 'Prof. N.A. Bhosale', colorValue: 0xFF1E88E5),
      PresetSubjectDef(code: '23CSD1401', name: 'Object Oriented Programming', shortName: 'OOPS', facultyName: 'Mrs. A.A. Bodkhe', colorValue: 0xFF8E24AA),
      PresetSubjectDef(code: '23CSD1402', name: 'Lab: Object Oriented Programming', shortName: 'OOPS LAB', facultyName: 'SRG / APB', colorValue: 0xFFD81B60, isLab: true),
      PresetSubjectDef(code: '23CSD1403', name: 'Computer Networks', shortName: 'CN', facultyName: 'Mr. N.P. Sawarkar', colorValue: 0xFF00897B),
      PresetSubjectDef(code: '23CSD1404', name: 'Lab: Computer Networks', shortName: 'CN LAB', facultyName: 'NPS / DDK', colorValue: 0xFF00796B, isLab: true),
      PresetSubjectDef(code: '23CSD1405', name: 'Lab: Software Lab', shortName: 'S/W LAB', facultyName: 'NPS / SRC / DDK / SRG', colorValue: 0xFF5D4037, isLab: true),
      PresetSubjectDef(code: '23CSD1406', name: 'Lab: Adv. Python Programming', shortName: 'APP LAB', facultyName: 'SGR / AAB / PCJ / NPS', colorValue: 0xFF43A047, isLab: true),
      PresetSubjectDef(code: '23GE1401', name: 'Entrepreneurship Development', shortName: 'ED', facultyName: 'Prof. L.P. Bhura', colorValue: 0xFFFB8C00),
      PresetSubjectDef(code: '23CV1411', name: 'Environmental Sustainability, Pollution & Mgmt', shortName: 'ESPM', facultyName: '', colorValue: 0xFF2E7D32),
      PresetSubjectDef(code: 'OE-II', name: 'Open Elective-II', shortName: 'OE-II', facultyName: '', colorValue: 0xFF3949AB),
      PresetSubjectDef(code: '23GE1405', name: 'Marathi / Hindi Language', shortName: 'MIL', facultyName: 'HMW / CMB / GSB / MDP', colorValue: 0xFF795548),
      PresetSubjectDef(code: 'MDM2CSD102', name: 'MDM-II: Motion Graphics', shortName: 'MDM-II', facultyName: 'Mrs. D. Kalsait', colorValue: 0xFF5E35B1),
    ],
    slots: [
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-006'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 1, startTime: '10:00', endTime: '12:00', room: 'NSC-102/105'),
      PresetTimetableSlotDef(subjectShortName: 'LA', weekday: 1, startTime: '13:00', endTime: '14:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'OOPS', weekday: 1, startTime: '14:00', endTime: '15:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'OOPS LAB', weekday: 1, startTime: '15:00', endTime: '17:00', room: 'NSC-102', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 1, startTime: '15:00', endTime: '17:00', room: 'NSC-105', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'OE-II', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-006'),
      PresetTimetableSlotDef(subjectShortName: 'APP LAB', weekday: 2, startTime: '10:00', endTime: '12:00', room: 'NSC-102/105'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 2, startTime: '13:00', endTime: '14:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'ESPM', weekday: 2, startTime: '14:00', endTime: '15:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 2, startTime: '15:00', endTime: '16:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'OOPS', weekday: 3, startTime: '10:00', endTime: '11:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'LA', weekday: 3, startTime: '11:00', endTime: '12:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 3, startTime: '13:00', endTime: '14:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'ESPM', weekday: 3, startTime: '14:00', endTime: '15:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'S/W LAB', weekday: 3, startTime: '15:00', endTime: '17:00', room: 'NSC-102/105'),
      PresetTimetableSlotDef(subjectShortName: 'CN LAB', weekday: 4, startTime: '10:00', endTime: '12:00', room: 'NSC-102', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'OOPS LAB', weekday: 4, startTime: '10:00', endTime: '12:00', room: 'NSC-101/107', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'LA', weekday: 4, startTime: '13:00', endTime: '14:00', room: 'NSC-409'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 4, startTime: '14:00', endTime: '15:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 4, startTime: '15:00', endTime: '16:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'CN', weekday: 4, startTime: '16:00', endTime: '17:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'OOPS', weekday: 5, startTime: '10:00', endTime: '11:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'MIL', weekday: 5, startTime: '13:00', endTime: '14:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-II', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'ED', weekday: 5, startTime: '15:00', endTime: '16:00', room: 'NSC-302'),
      PresetTimetableSlotDef(subjectShortName: 'LA', weekday: 5, startTime: '16:00', endTime: '17:00', room: 'NSC-409'),
    ],
  );

  // --- CSD-VI (SEC-A) ---
  static const _csdViSecA = YcceTimetablePreset(
    id: 'csd_vi_a',
    label: 'CSD - Sem VI (Section A)',
    branch: 'CSD',
    department: 'Computer Science & Design (IT Dept)',
    semester: 'VI',
    section: 'A',
    recessStartByWeekday: {1: '12:00', 2: '13:00', 3: '13:00', 4: '13:00', 5: '13:00'},
    subjects: [
      PresetSubjectDef(code: '23CSD1601', name: 'Database and Information System', shortName: 'DAIS', facultyName: 'Mrs. P.K. Pande', colorValue: 0xFF1E88E5),
      PresetSubjectDef(code: '23CSD1602', name: 'Lab: Database and Information System', shortName: 'DAIS LAB', facultyName: 'PKP / SRC', colorValue: 0xFF00897B, isLab: true),
      PresetSubjectDef(code: '23CSD1603', name: 'Design & Analysis of Algorithm', shortName: 'DAA', facultyName: 'Mr. N.P. Sawarkar', colorValue: 0xFF8E24AA),
      PresetSubjectDef(code: '23CSD1604', name: 'Lab: Design & Analysis of Algorithm', shortName: 'DAA LAB', facultyName: 'NPS / APB', colorValue: 0xFFD81B60, isLab: true),
      PresetSubjectDef(code: '23CSD1605', name: 'Compiler Design', shortName: 'CD', facultyName: 'Mrs. A.A. Bodkhe', colorValue: 0xFF43A047),
      PresetSubjectDef(code: '23CSD1606', name: 'Lab: Compiler Design', shortName: 'CD LAB', facultyName: 'AAB / DPK', colorValue: 0xFF2E7D32, isLab: true),
      PresetSubjectDef(code: '23CSD1607', name: 'Design Thinking and Research Methodology', shortName: 'DTRM', facultyName: 'Mrs. S.R. Chokandre', colorValue: 0xFFFB8C00),
      PresetSubjectDef(code: '23CSD1608', name: 'Lab: Digital Marketing', shortName: 'DM LAB', facultyName: 'PCJ / APB / SRC / SRG', colorValue: 0xFF5D4037, isLab: true),
      PresetSubjectDef(code: '23CSD1627', name: 'PE-III (JFSD / Gen.AI)', shortName: 'PE-III', facultyName: 'SRG / PCJ', colorValue: 0xFF00ACC1),
      PresetSubjectDef(code: '23CSD1628', name: 'PE-III Lab (JFSD / Gen.AI)', shortName: 'PE-III LAB', facultyName: 'SRG / PCJ', colorValue: 0xFF00796B, isLab: true),
      PresetSubjectDef(code: 'MDM4CSD104', name: 'MDM-IV: Human Computer Interaction', shortName: 'MDM-HCI', facultyName: 'Prof. Ankita Bhandarkar', colorValue: 0xFF5E35B1),
    ],
    slots: [
      PresetTimetableSlotDef(subjectShortName: 'MDM-HCI', weekday: 1, startTime: '09:00', endTime: '10:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'CD', weekday: 1, startTime: '10:00', endTime: '11:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 1, startTime: '11:00', endTime: '12:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DAIS LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-102', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 1, startTime: '13:00', endTime: '15:00', room: 'NSC-105', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 1, startTime: '15:00', endTime: '17:00', room: 'NSC-101/107'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-HCI', weekday: 2, startTime: '09:00', endTime: '10:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 2, startTime: '10:00', endTime: '11:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'CD', weekday: 2, startTime: '12:00', endTime: '13:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DAIS', weekday: 2, startTime: '14:00', endTime: '15:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'CD LAB', weekday: 2, startTime: '15:00', endTime: '17:00', room: 'NSC-102', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DM LAB', weekday: 2, startTime: '15:00', endTime: '17:00', room: 'NSC-105', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'MDM-HCI', weekday: 3, startTime: '10:00', endTime: '11:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DM LAB', weekday: 3, startTime: '11:00', endTime: '13:00', room: 'NSC-102/105'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 3, startTime: '14:00', endTime: '15:00', room: 'NSC-405/406'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III LAB', weekday: 3, startTime: '15:00', endTime: '17:00', room: 'NSC-101/107'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 4, startTime: '10:00', endTime: '11:00', room: 'NSC-405/406'),
      PresetTimetableSlotDef(subjectShortName: 'DTRM', weekday: 4, startTime: '11:00', endTime: '12:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DAIS', weekday: 4, startTime: '12:00', endTime: '13:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 4, startTime: '14:00', endTime: '15:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DM LAB', weekday: 4, startTime: '15:00', endTime: '17:00', room: 'NSC-105', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'CD LAB', weekday: 4, startTime: '15:00', endTime: '17:00', room: 'NSC-102', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'DAA LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-105', batchGroup: 'B1,B2'),
      PresetTimetableSlotDef(subjectShortName: 'DAIS LAB', weekday: 5, startTime: '10:00', endTime: '12:00', room: 'NSC-102', batchGroup: 'B3,B4'),
      PresetTimetableSlotDef(subjectShortName: 'PE-III', weekday: 5, startTime: '12:00', endTime: '13:00', room: 'NSC-405/406'),
      PresetTimetableSlotDef(subjectShortName: 'DAIS', weekday: 5, startTime: '14:00', endTime: '15:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'DAA', weekday: 5, startTime: '15:00', endTime: '16:00', room: 'NSC-406'),
      PresetTimetableSlotDef(subjectShortName: 'CD', weekday: 5, startTime: '16:00', endTime: '17:00', room: 'NSC-406'),
    ],
  );
}
