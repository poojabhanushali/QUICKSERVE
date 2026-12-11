import 'package:sqflite/sqflite.dart';

import '../../models/booking_model.dart';
import '../core/constants/app_constants.dart';
import '../core/database/database_helper.dart';
import '../core/utils/booking_reference_generator.dart';
import '../core/utils/date_utils.dart';

class BookingValidationException implements Exception {
  final String message;
  const BookingValidationException(this.message);

  @override
  String toString() => message;
}

class BookingRepository {
  final DatabaseHelper _dbHelper;

  BookingRepository(this._dbHelper);

  Future<List<BookingModel>> getAllBookings({String? status}) async {
    final db = await _dbHelper.database;

    final rows = await db.query(
      'bookings',
      where: status != null && status != 'All' ? 'status = ?' : null,
      whereArgs: status != null && status != 'All' ? [status] : null,
      orderBy: 'booking_date DESC, id DESC',
    );

    return rows.map(BookingModel.fromMap).toList();
  }

  Future<BookingModel?> getBookingById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BookingModel.fromMap(rows.first);
  }

  Future<BookingModel?> getNextUpcomingBooking() async {
    final db = await _dbHelper.database;
    final today = BookingDateUtils.toStorageDate(DateTime.now());
    final rows = await db.query(
      'bookings',
      where: 'status = ? AND booking_date >= ?',
      whereArgs: [AppConstants.statusUpcoming, today],
      orderBy: 'booking_date ASC, time_slot_id ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BookingModel.fromMap(rows.first);
  }

  /// Creates a booking atomically inside a SQLite transaction.
  /// Enforces date validation, service existence, slot availability,
  /// duplicate active booking prevention, and snapshot persistence.
  Future<BookingModel> createBooking({
    required int serviceId,
    required String bookingDate,
    required int timeSlotId,
    String? preferredReference,
    String? notes,
  }) async {
    final dateError = BookingDateUtils.validateBookingDateString(bookingDate);
    if (dateError != null) {
      throw BookingValidationException(dateError);
    }

    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      // 1. Validate service exists and is active
      final serviceRows = await txn.query(
        'services',
        where: 'id = ? AND is_active = 1',
        whereArgs: [serviceId],
        limit: 1,
      );
      if (serviceRows.isEmpty) {
        throw const BookingValidationException(
          'Selected service is no longer available.',
        );
      }
      final service = serviceRows.first;

      // 2. Validate time slot exists and is active
      final slotRows = await txn.query(
        'time_slots',
        where: 'id = ? AND is_active = 1',
        whereArgs: [timeSlotId],
        limit: 1,
      );
      if (slotRows.isEmpty) {
        throw const BookingValidationException(
          'Selected time slot is invalid or inactive.',
        );
      }
      final slot = slotRows.first;

      // 3. Prevent duplicate active booking for the same date & slot
      final existingActive = await txn.query(
        'bookings',
        columns: ['id', 'booking_reference'],
        where: 'booking_date = ? AND time_slot_id = ? AND status = ?',
        whereArgs: [bookingDate, timeSlotId, AppConstants.statusUpcoming],
        limit: 1,
      );
      if (existingActive.isNotEmpty) {
        throw const BookingValidationException(
          'This time slot is already booked for the selected date. Please choose another available slot.',
        );
      }

      // 4. Generate guaranteed-unique booking reference
      String reference = (preferredReference != null &&
              BookingReferenceGenerator.isValidFormat(preferredReference))
          ? preferredReference.trim()
          : BookingReferenceGenerator.generate();

      var collision = await txn.query(
        'bookings',
        columns: ['id'],
        where: 'booking_reference = ?',
        whereArgs: [reference],
        limit: 1,
      );
      while (collision.isNotEmpty) {
        reference = BookingReferenceGenerator.generate();
        collision = await txn.query(
          'bookings',
          columns: ['id'],
          where: 'booking_reference = ?',
          whereArgs: [reference],
          limit: 1,
        );
      }

      final nowIso = DateTime.now().toIso8601String();
      final row = {
        'booking_reference': reference,
        'service_id': service['id'] as int,
        'service_name_snapshot': service['name'] as String,
        'booking_date': bookingDate,
        'time_slot_id': slot['id'] as int,
        'start_time_snapshot': slot['start_time'] as String,
        'end_time_snapshot': slot['end_time'] as String,
        'price_snapshot': service['price'] as int,
        'duration_snapshot': service['duration_minutes'] as int,
        'status': AppConstants.statusUpcoming,
        'notes': notes?.trim().isEmpty ?? true ? null : notes?.trim(),
        'is_demo': 0,
        'created_at': nowIso,
        'updated_at': nowIso,
        'cancelled_at': null,
      };

      try {
        final newId = await txn.insert('bookings', row);
        return BookingModel.fromMap({...row, 'id': newId});
      } on DatabaseException catch (e) {
        if (e.isUniqueConstraintError()) {
          throw const BookingValidationException(
            'This time slot was just reserved. Please pick another slot.',
          );
        }
        rethrow;
      }
    });
  }

  /// Cancels an upcoming booking inside a SQLite transaction.
  /// Preserves the record in history and immediately restores slot availability.
  Future<BookingModel> cancelBooking(int bookingId) async {
    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      final rows = await txn.query(
        'bookings',
        where: 'id = ?',
        whereArgs: [bookingId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw const BookingValidationException('Booking record not found.');
      }

      final current = BookingModel.fromMap(rows.first);
      if (current.isCancelled) {
        throw const BookingValidationException(
          'This booking has already been cancelled.',
        );
      }
      if (!current.canCancel) {
        throw const BookingValidationException(
          'Only upcoming bookings can be cancelled.',
        );
      }

      final nowIso = DateTime.now().toIso8601String();
      await txn.update(
        'bookings',
        {
          'status': AppConstants.statusCancelled,
          'cancelled_at': nowIso,
          'updated_at': nowIso,
        },
        where: 'id = ?',
        whereArgs: [bookingId],
      );

      return current.copyWith(
        status: AppConstants.statusCancelled,
        cancelledAt: nowIso,
        updatedAt: nowIso,
      );
    });
  }
}
