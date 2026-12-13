import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:attendra/app/app.dart';
import 'package:attendra/data/database/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> _loadRealFonts() async {
  const base = r'E:\flutter\bin\cache\artifacts\material_fonts';
  Future<ByteData> loadFile(String name) async {
    final bytes = await File('$base\\$name').readAsBytes();
    return ByteData.sublistView(bytes);
  }

  final roboto = FontLoader('Roboto')
    ..addFont(loadFile('roboto-regular.ttf'))
    ..addFont(loadFile('roboto-medium.ttf'))
    ..addFont(loadFile('roboto-bold.ttf'));
  await roboto.load();

  final icons = FontLoader('MaterialIcons')
    ..addFont(loadFile('materialicons-regular.otf'));
  await icons.load();
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const outDir =
      r'C:\Users\kamla\.gemini\antigravity\brain\d7046bce-a033-4706-b6a8-207ef31e97d8\scratch\frames';

  final recordedBoxes = <String, Map<String, double>>{};

  void measureBox(WidgetTester tester, String keyName, Finder finder,
      {double padX = 0.01, double padY = 0.005}) {
    try {
      final elements = finder.evaluate();
      if (elements.isEmpty) return;
      final box = elements.first.renderObject! as RenderBox;
      final topLeft = box.localToGlobal(Offset.zero);
      final size = box.size;
      final nx = ((topLeft.dx / 390.0) - padX).clamp(0.0, 0.98);
      final ny = ((topLeft.dy / 844.0) - padY).clamp(0.0, 0.98);
      final nw = ((size.width / 390.0) + padX * 2).clamp(0.04, 1.0 - nx);
      final nh = ((size.height / 844.0) + padY * 2).clamp(0.03, 1.0 - ny);
      recordedBoxes[keyName] = {'nx': nx, 'ny': ny, 'nw': nw, 'nh': nh};
    } catch (_) {}
  }

  Future<void> capture(
      WidgetTester tester, GlobalKey key, String filename) async {
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();
      final file = File('$outDir\\$filename');
      await file.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
    });
  }

  testWidgets('capture full new-user walkthrough screenshots with real fonts',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.runAsync(() async {
      await _loadRealFonts();
    });

    late Database db;
    await tester.runAsync(() async {
      db = await databaseFactory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
          onCreate: AppDatabase.createTables,
        ),
      );
      AppDatabase.instance.setTestDatabase(db);
    });

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: const ProviderScope(
          child: AttendRaApp(),
        ),
      ),
    );

    for (int i = 0; i < 20; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      if (find.text('Setup AttendRA').evaluate().isNotEmpty) break;
    }

    // 01: Onboarding Step 0
    measureBox(tester, '01_welcome', find.byType(Stepper));
    await capture(tester, boundaryKey, '01_onboarding_welcome.png');

    // Step 0 -> Step 1
    await tester.tap(find.text('Next').first);
    await tester.pumpAndSettle();
    measureBox(
      tester,
      '02_preset',
      find.textContaining('IT - Sem VI'),
      padX: 0.06,
      padY: 0.025,
    );
    await capture(tester, boundaryKey, '02_onboarding_preset.png');

    // Step 1 -> Step 2
    await tester.tap(find.text('Next').at(1));
    await tester.pumpAndSettle();
    measureBox(tester, '03_dates', find.byType(Slider), padY: 0.06);
    await capture(tester, boundaryKey, '03_onboarding_dates.png');

    // Step 2 -> Step 3
    await tester.tap(find.text('Next').at(2));
    await tester.pumpAndSettle();
    measureBox(tester, '04_reminder', find.textContaining('Daily Reminder'));
    await capture(tester, boundaryKey, '04_onboarding_working_days.png');

    // Complete onboarding
    await tester.tap(find.text('Complete & Open Calendar').last);
    for (int i = 0; i < 30; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      if (find.text('AttendRA').evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 250));

    // 05: Calendar Home
    measureBox(tester, '05_summary', find.text('Scheduled').first,
        padX: 0.04, padY: 0.09);
    // Also measure Dec 25 (Christmas Red Box Govt Holiday)
    measureBox(tester, '05_holiday_25', find.text('25').first,
        padX: 0.025, padY: 0.015);
    await capture(tester, boundaryKey, '05_calendar_home.png');

    // 05d: Tap 25 Dec (Christmas Govt Holiday Red Box)
    await tester.tap(find.text('25').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    measureBox(
      tester,
      '05d_holiday_banner',
      find.textContaining('Govt Holiday'),
      padX: 0.02,
      padY: 0.01,
    );
    await capture(tester, boundaryKey, '05d_govt_holiday_red_box.png');

    // 05c: Filter by single subject (DAA)
    measureBox(tester, '05_filter_btn', find.text('All Subjects').first,
        padX: 0.02, padY: 0.01);
    await tester.tap(find.text('All Subjects'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final daaOption = find.text('DAA').last;
    await tester.tap(daaOption);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    measureBox(tester, '05c_daa_summary', find.text('Scheduled').first,
        padX: 0.04, padY: 0.09);
    await capture(tester, boundaryKey, '05c_subject_filtered.png');

    // Switch back to All Subjects
    await tester.tap(find.text('DAA').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('All Subjects').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tap date 14 (Dec 14, 2026 - Even Sem start)
    measureBox(tester, '05a_date14', find.text('14').first,
        padX: 0.025, padY: 0.015);
    await tester.tap(find.text('14').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await capture(tester, boundaryKey, '05a_date14_selected.png');

    // Mark first lecture Present
    final presentBtns = find.text('Present');
    if (presentBtns.evaluate().length > 1) {
      await tester.ensureVisible(presentBtns.at(1));
      await tester.pump();
      await tester.tap(presentBtns.at(1));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
      await capture(tester, boundaryKey, '05b_one_present.png');
    }
    final absentBtns = find.text('Absent');
    if (absentBtns.evaluate().length > 1) {
      await tester.ensureVisible(absentBtns.at(1));
      await tester.pump();
      await tester.tap(absentBtns.at(1));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
    }
    await capture(tester, boundaryKey, '06_calendar_marked.png');
    measureBox(
      tester,
      '06_marked_card',
      find.ancestor(of: find.text('Absent').at(1), matching: find.byType(Card)),
      padX: 0.01,
      padY: 0.005,
    );

    // 06b: Tap a lecture card to open LectureEntrySheet (Conduct YES/NO, Reschedule, Audit Log)
    final mdmCard = find.textContaining('MDM-IV');
    if (mdmCard.evaluate().isNotEmpty) {
      await tester.ensureVisible(mdmCard.first);
      await tester.pump();
      await tester.tap(mdmCard.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      measureBox(tester, '06b_lecture_sheet', find.byType(BottomSheet),
          padX: 0.005, padY: 0.005);
      await capture(tester, boundaryKey, '06b_lecture_entry_sheet.png');
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    // 07: Open Extra Lecture sheet (Add on 14 Dec)
    final addBtn = find.textContaining('Add on');
    if (addBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(addBtn.first);
      await tester.pump();
      await tester.tap(addBtn.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      measureBox(tester, '07_extra_sheet', find.byType(BottomSheet),
          padX: 0.005, padY: 0.005);
      await capture(tester, boundaryKey, '07_extra_lecture_sheet.png');
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    // 08: Switch to Page 2 Calculator
    await tester.tap(find.text('Calculator'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final yesBtns = find.text('YES');
    if (yesBtns.evaluate().isNotEmpty) {
      await tester.tap(yesBtns.first);
      await tester.pump();
    }
    measureBox(tester, '08_calc_summary', find.byType(Card).first,
        padX: 0.01, padY: 0.005);
    measureBox(
      tester,
      '08_calc_sim',
      find.ancestor(of: find.text('YES').first, matching: find.byType(Card)),
      padX: 0.01,
      padY: 0.005,
    );
    await capture(tester, boundaryKey, '08_calculator_simulator.png');

    // 09: Switch to Page 3 Details
    await tester.tap(find.text('Details'));
    for (int i = 0; i < 25; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      if (find.text('Tap to edit / attach').evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 250));
    measureBox(tester, '09_details_search', find.byType(TextField).first);
    measureBox(
      tester,
      '09_details_card',
      find.ancestor(
        of: find.text('Tap to edit / attach'),
        matching: find.byType(Card),
      ),
      padX: 0.01,
      padY: 0.005,
    );
    await capture(tester, boundaryKey, '09_details_journal.png');

    // 09b: Tap a card to open LectureDetailEditorSheet (Topic, Reason, Proof Attachments)
    final tapToEdit = find.text('Tap to edit / attach');
    if (tapToEdit.evaluate().isNotEmpty) {
      await tester.tap(tapToEdit.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      measureBox(tester, '09b_journal_editor', find.byType(BottomSheet),
          padX: 0.005, padY: 0.005);
      await capture(tester, boundaryKey, '09b_lecture_journal_editor.png');
      await tester.tap(find.text('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    // 10: Open Export & Backup screen via Share icon
    await tester.tap(find.byIcon(Icons.ios_share));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    measureBox(tester, '10_export_backup', find.textContaining('Backup All Data'),
        padX: 0.04, padY: 0.04);
    await capture(tester, boundaryKey, '10_export_and_backup.png');

    // Navigate back and open Hamburger Drawer
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.menu).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    measureBox(tester, '11_drawer', find.byType(Drawer), padX: 0.0, padY: 0.0);
    await capture(tester, boundaryKey, '11_drawer_menu.png');

    // 12: Open Attendance Overview from Drawer
    await tester.tap(find.text('Attendance Overview'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    measureBox(tester, '12_overview_card', find.byType(Card).first,
        padX: 0.01, padY: 0.005);
    await capture(tester, boundaryKey, '12_attendance_overview.png');
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 13: Open Academic Calendar from Drawer
    await tester.tap(find.byIcon(Icons.menu).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Academic Calendar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    measureBox(tester, '13_acad_card', find.byType(Card).first,
        padX: 0.01, padY: 0.005);
    await capture(tester, boundaryKey, '13_academic_calendar.png');
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 14: Open Timetable Settings from Drawer
    await tester.tap(find.byIcon(Icons.menu).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Timetable Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    measureBox(tester, '14_tt_card', find.byType(Card).first,
        padX: 0.01, padY: 0.005);
    await capture(tester, boundaryKey, '14_timetable_editor.png');
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 15: Open Notifications from Drawer
    await tester.tap(find.byIcon(Icons.menu).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Notifications'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    measureBox(
      tester,
      '15_notif_reminder',
      find.text('Daily Attendance Reminder'),
      padX: 0.04,
      padY: 0.03,
    );
    await capture(tester, boundaryKey, '15_notifications_settings.png');
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 16: Open Timetable Tab (Complete Table & Row Grid)
    await tester.tap(find.text('Timetable'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    measureBox(tester, '16_tt_filters', find.text('Branch'),
        padX: 0.04, padY: 0.03);
    measureBox(tester, '16_tt_grid', find.text('DAY'),
        padX: 0.04, padY: 0.02);
    await capture(tester, boundaryKey, '16_timetable_table_grid.png');

    // Capture smooth horizontal scrolling frames across 9 AM - 5 PM
    await capture(tester, boundaryKey, '16_tt_scroll_00.png');
    for (int s = 1; s <= 12; s++) {
      await tester.dragFrom(const Offset(260, 400), const Offset(-45, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final idx = s.toString().padLeft(2, '0');
      await capture(tester, boundaryKey, '16_tt_scroll_$idx.png');
    }

    // Save exact measured normalized boxes to boxes.json
    await tester.runAsync(() async {
      final f = File('$outDir\\boxes.json');
      await f.create(recursive: true);
      await f.writeAsString(jsonEncode(recordedBoxes), flush: true);
    });

    await tester.runAsync(() => db.close());
  });
}
