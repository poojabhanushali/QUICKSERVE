import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:quickserve/app.dart';
import 'package:quickserve/core/database/database_helper.dart';
import 'package:quickserve/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late DatabaseHelper dbHelper;
  late ThemeProvider themeProvider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('quickserve_widget_test_');
    final dbPath = p.join(tempDir.path, 'widget_quickserve.db');
    dbHelper = DatabaseHelper.testable();
    await dbHelper.initWithPath(dbPath);
    themeProvider = ThemeProvider();
    await themeProvider.loadPreferences();
  });

  tearDown(() async {
    await dbHelper.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  /// SQLite I/O is real async work while widget tests run on a fake clock.
  /// Alternate a short real-async window with a pump so database futures can
  /// complete between frames until [finder] matches.
  Future<void> pumpUntil(
    WidgetTester tester,
    Finder finder, {
    int maxRounds = 60,
  }) async {
    for (var i = 0; i < maxRounds; i++) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 80));
    }
    if (finder.evaluate().isEmpty) {
      fail('Timed out waiting for widget matching: $finder');
    }
  }

  Future<void> settleDb(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(412, 915),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      QuickServeApp(
        dbHelper: dbHelper,
        themeProvider: themeProvider,
        splashDelay: Duration.zero,
      ),
    );
    await pumpUntil(tester, find.text('Welcome back'));
  }

  testWidgets('Home renders seeded services and completes booking + cancellation flow', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('QuickServe'), findsWidgets);

    // Open Services tab and select Home Cleaning
    await tester.tap(find.text('Services'));
    await tester.pump();
    await pumpUntil(tester, find.text('7 services available'));
    await tester.tap(find.text('Home Cleaning').first);
    await pumpUntil(tester, find.text('Continue to Booking'));

    // Date selection
    await tester.tap(find.text('Continue to Booking'));
    await pumpUntil(tester, find.text('Today'));
    await tester.tap(find.text('Tomorrow'));
    await settleDb(tester);

    // Time slot selection
    await tester.tap(find.text('Select Time Slot'));
    await pumpUntil(tester, find.text('10:00 AM – 11:00 AM'));
    await tester.tap(find.text('10:00 AM – 11:00 AM'));
    await settleDb(tester);

    // Review & confirm
    await tester.tap(find.text('Review Booking'));
    await pumpUntil(tester, find.text('Confirm Booking'));
    await tester.tap(find.text('Confirm Booking'));
    await pumpUntil(tester, find.text('Booking Confirmed!'));
    final bookingRef =
        tester.widget<Text>(find.textContaining('QS-').first).data!;

    // My Bookings shows the new booking in the Upcoming tab counts
    await tester.tap(find.text('View My Bookings'));
    await pumpUntil(tester, find.text('My Bookings'));
    expect(find.textContaining('Upcoming (4)'), findsOneWidget);

    // Back to Home and open the next upcoming booking from the summary card
    await tester.tap(find.text('Home'));
    await tester.pump();
    await pumpUntil(tester, find.text('Next: Home Cleaning'));
    await tester.tap(find.text('Next: Home Cleaning'));
    await pumpUntil(tester, find.text('Cancel Booking'));
    expect(find.text(bookingRef), findsWidgets);

    // Cancel with confirmation dialog
    await tester.tap(find.text('Cancel Booking'));
    await pumpUntil(tester, find.text('Confirm Cancellation'));
    await tester.tap(find.text('Confirm Cancellation'));
    await pumpUntil(tester, find.text('Cancelled'));
    expect(find.text('Cancel Booking'), findsNothing);
  });

  testWidgets('Services tab search and category filters read from SQLite', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Services'));
    await tester.pump();
    await pumpUntil(tester, find.text('7 services available'));

    await tester.enterText(find.byType(TextField), 'AC Repair');
    await pumpUntil(tester, find.text('1 service available'));

    await tester.enterText(find.byType(TextField), 'zzz-no-match');
    await pumpUntil(tester, find.text('No services found'));

    await tester.tap(find.text('Reset Filters'));
    await pumpUntil(tester, find.text('7 services available'));
  });

  testWidgets('Small screen (320x568) renders Home without overflow errors', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 568));
    expect(find.text('QuickServe'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Large screen (800x1280) renders multi-column Home layout cleanly', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(800, 1280));
    expect(find.text('QuickServe'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
