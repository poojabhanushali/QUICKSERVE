import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:quickserve/core/constants/app_constants.dart';
import 'package:quickserve/core/database/database_helper.dart';
import 'package:quickserve/core/utils/date_utils.dart';
import 'package:quickserve/repositories/booking_repository.dart';
import 'package:quickserve/repositories/service_repository.dart';
import 'package:quickserve/repositories/time_slot_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late String dbPath;
  late DatabaseHelper dbHelper;
  late ServiceRepository serviceRepo;
  late TimeSlotRepository slotRepo;
  late BookingRepository bookingRepo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('quickserve_db_test_');
    dbPath = p.join(tempDir.path, 'test_quickserve.db');
    dbHelper = DatabaseHelper.testable();
    await dbHelper.initWithPath(dbPath);
    serviceRepo = ServiceRepository(dbHelper);
    slotRepo = TimeSlotRepository(dbHelper);
    bookingRepo = BookingRepository(dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('seeds 7 services, 7 time slots, and 6 demo bookings idempotently',
      () async {
    final services = await serviceRepo.getAllServices();
    expect(services.length, 7);

    final tomorrow = BookingDateUtils.toStorageDate(
      DateTime.now().add(const Duration(days: 1)),
    );
    final slots = await slotRepo.getSlotsForDate(tomorrow);
    expect(slots.length, 7);

    final bookings = await bookingRepo.getAllBookings();
    expect(bookings.length, 6);

    // Reopening the database must NOT duplicate seeded records
    await dbHelper.close();
    final reopenedHelper = DatabaseHelper.testable();
    await reopenedHelper.initWithPath(dbPath);
    final reopenedServices =
        await ServiceRepository(reopenedHelper).getAllServices();
    final reopenedBookings =
        await BookingRepository(reopenedHelper).getAllBookings();
    expect(reopenedServices.length, 7);
    expect(reopenedBookings.length, 6);
    await reopenedHelper.close();
  });

  test(
      'creates booking, locks slot, prevents duplicates, cancels and restores slot, and persists across restart',
      () async {
    final services = await serviceRepo.getAllServices();
    final homeCleaning = services.firstWhere((s) => s.name == 'Home Cleaning');

    final futureDate = BookingDateUtils.toStorageDate(
      DateTime.now().add(const Duration(days: 4)),
    );

    // Verify slot 2 (10:00 AM - 11:00 AM) is initially available
    final slotsBefore = await slotRepo.getSlotsForDate(futureDate);
    final tenAmSlot = slotsBefore.firstWhere((s) => s.startTime == '10:00 AM');
    expect(tenAmSlot.isAvailable, isTrue);

    // Create booking inside transaction
    final created = await bookingRepo.createBooking(
      serviceId: homeCleaning.id,
      bookingDate: futureDate,
      timeSlotId: tenAmSlot.id,
    );
    expect(created.id, isNotNull);
    expect(created.serviceNameSnapshot, 'Home Cleaning');
    expect(created.priceSnapshot, 499);
    expect(created.status, AppConstants.statusUpcoming);

    // Verify slot availability changed dynamically
    final slotsAfterBook = await slotRepo.getSlotsForDate(futureDate);
    final bookedSlotState =
        slotsAfterBook.firstWhere((s) => s.id == tenAmSlot.id);
    expect(bookedSlotState.isAvailable, isFalse);

    // Duplicate active booking on same date + slot must be rejected
    expect(
      () => bookingRepo.createBooking(
        serviceId: homeCleaning.id,
        bookingDate: futureDate,
        timeSlotId: tenAmSlot.id,
      ),
      throwsA(isA<BookingValidationException>()),
    );

    // Past date booking must be rejected
    final pastDate = BookingDateUtils.toStorageDate(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    expect(
      () => bookingRepo.createBooking(
        serviceId: homeCleaning.id,
        bookingDate: pastDate,
        timeSlotId: tenAmSlot.id,
      ),
      throwsA(isA<BookingValidationException>()),
    );

    // Cancel booking and verify slot availability is restored
    final cancelled = await bookingRepo.cancelBooking(created.id!);
    expect(cancelled.status, AppConstants.statusCancelled);
    expect(cancelled.cancelledAt, isNotNull);

    final slotsAfterCancel = await slotRepo.getSlotsForDate(futureDate);
    final restoredSlot =
        slotsAfterCancel.firstWhere((s) => s.id == tenAmSlot.id);
    expect(restoredSlot.isAvailable, isTrue);

    // Simulate app restart by closing and reopening the SQLite database file
    await dbHelper.close();
    final restartedHelper = DatabaseHelper.testable();
    await restartedHelper.initWithPath(dbPath);
    final restartedBookingRepo = BookingRepository(restartedHelper);

    final persisted = await restartedBookingRepo.getBookingById(created.id!);
    expect(persisted, isNotNull);
    expect(persisted!.status, AppConstants.statusCancelled);
    expect(persisted.bookingReference, created.bookingReference);
    await restartedHelper.close();
  });

  test('search, category filtering, and sorting read directly from SQLite',
      () async {
    final cleaningOnly = await serviceRepo.getAllServices(category: 'Cleaning');
    expect(cleaningOnly.length, 2);

    final searchAc = await serviceRepo.getAllServices(searchQuery: 'AC Repair');
    expect(searchAc.length, 1);
    expect(searchAc.first.price, 799);

    final emptySearch =
        await serviceRepo.getAllServices(searchQuery: 'NonExistentXyz');
    expect(emptySearch, isEmpty);

    final sortedLowHigh = await serviceRepo.getAllServices(
      sortOption: ServiceSortOption.priceLowToHigh,
    );
    expect(sortedLowHigh.first.price, 349);
    expect(sortedLowHigh.last.price, 1499);
  });
}
