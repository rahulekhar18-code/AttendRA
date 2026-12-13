import 'package:attendra/app/app.dart';
import 'package:attendra/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('onboarding -> calendar -> calculator -> details navigation flow',
      (tester) async {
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

    await tester.pumpWidget(
      const ProviderScope(
        child: AttendRaApp(),
      ),
    );

    // Wait for async SQLite initialization without hanging on CircularProgressIndicator
    for (int i = 0; i < 20; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      if (find.text('Setup AttendRA').evaluate().isNotEmpty) break;
    }

    expect(find.text('Setup AttendRA'), findsOneWidget);

    // Step 0 -> Step 1
    await tester.tap(find.text('Next').first);
    await tester.pumpAndSettle();

    // Step 1 -> Step 2
    await tester.tap(find.text('Next').at(1));
    await tester.pumpAndSettle();

    // Step 2 -> Step 3
    await tester.tap(find.text('Next').at(2));
    await tester.pumpAndSettle();

    // Complete onboarding
    await tester.tap(find.text('Complete & Open Calendar').last);
    for (int i = 0; i < 30; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      if (find.text('AttendRA').evaluate().isNotEmpty) break;
    }

    // Page 1 Calendar is visible with 4 bottom tabs
    expect(find.text('AttendRA'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Calculator'), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Timetable'), findsOneWidget);

    // Switch to Page 2 Calculator
    await tester.tap(find.text('Calculator'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('What-If Simulator'), findsOneWidget);

    // Switch to Page 3 Details
    await tester.tap(find.text('Details'));
    await tester.pump();
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(find.text('Lecture Journal & Proof'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
