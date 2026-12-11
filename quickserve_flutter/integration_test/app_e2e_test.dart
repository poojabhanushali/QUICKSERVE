import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:quickserve/app.dart';
import 'package:quickserve/core/database/database_helper.dart';
import 'package:quickserve/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets(
    'MOB-015 Mandatory 14-step end-to-end booking, cancellation, and restart persistence',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final tempDir =
          await Directory.systemTemp.createTemp('quickserve_e2e_test_');
      final dbPath = p.join(tempDir.path, 'e2e_quickserve.db');

      try {
        // 1. Launch application
        var dbHelper = DatabaseHelper.testable();
        await dbHelper.initWithPath(dbPath);
        final themeProvider = ThemeProvider();
        await themeProvider.loadPreferences();

        await tester.pumpWidget(
          QuickServeApp(
            dbHelper: dbHelper,
            themeProvider: themeProvider,
            splashDelay: Duration.zero,
          ),
        );
        await tester.pumpAndSettle();

        // 2. Verify seeded services appear
        expect(find.text('Home Cleaning'), findsWidgets);

        // 3. Select Home Cleaning -> Service Details -> Continue to Booking
        await tester.tap(find.text('Home Cleaning').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue to Booking'));
        await tester.pumpAndSettle();

        // 4. Select a future date (Tomorrow)
        await tester.tap(find.text('Tomorrow'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Select Time Slot'));
        await tester.pumpAndSettle();

        // 5. Select 10:00 AM - 11:00 AM
        await tester.tap(find.text('10:00 AM – 11:00 AM'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Review Booking'));
        await tester.pumpAndSettle();

        // 6. Confirm booking
        await tester.tap(find.text('Confirm Booking'));
        await tester.pumpAndSettle();

        // 7. Verify unique booking reference on Booking Success
        expect(find.text('Booking Confirmed!'), findsOneWidget);
        final refFinder = find.textContaining('QS-');
        expect(refFinder, findsWidgets);
        final bookingRef = (tester.widget<Text>(refFinder.first)).data!;

        // 8. Verify booking in My Bookings
        await tester.tap(find.text('View My Bookings'));
        await tester.pumpAndSettle();
        expect(find.text(bookingRef), findsOneWidget);

        // 9. Verify slot availability changed to unavailable for Tomorrow
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quick Book'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tomorrow'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Select Time Slot'));
        await tester.pumpAndSettle();
        expect(find.text('Unavailable · Already Booked'), findsWidgets);

        // Return to Bookings and cancel the newly created booking
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bookings'));
        await tester.pumpAndSettle();

        // 10. Cancel the booking
        await tester.tap(find.text(bookingRef));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel Booking'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm Cancellation'));
        await tester.pumpAndSettle();

        // 11. Verify cancellation status
        expect(find.text('Cancelled'), findsWidgets);

        // 12. Verify slot availability is restored on Tomorrow
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quick Book'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tomorrow'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Select Time Slot'));
        await tester.pumpAndSettle();
        expect(find.text('10:00 AM – 11:00 AM'), findsOneWidget);

        // 13. Simulate application restart by closing DB and remounting app
        await dbHelper.close();
        dbHelper = DatabaseHelper.testable();
        await dbHelper.initWithPath(dbPath);

        await tester.pumpWidget(
          QuickServeApp(
            dbHelper: dbHelper,
            themeProvider: themeProvider,
            splashDelay: Duration.zero,
          ),
        );
        await tester.pumpAndSettle();

        // 14. Verify all saved records remain correct after restart
        await tester.tap(find.text('Bookings'));
        await tester.pumpAndSettle();
        expect(find.text(bookingRef), findsOneWidget);

        await dbHelper.close();
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    },
  );
}
