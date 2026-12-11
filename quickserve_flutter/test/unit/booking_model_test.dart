import 'package:flutter_test/flutter_test.dart';
import 'package:quickserve/core/constants/app_constants.dart';
import 'package:quickserve/models/booking_model.dart';

void main() {
  group('BookingModel', () {
    const sampleMap = {
      'id': 12,
      'booking_reference': 'QS-20261215-A4K9P',
      'service_id': 2,
      'service_name_snapshot': 'AC Repair',
      'booking_date': '2026-12-15',
      'time_slot_id': 2,
      'start_time_snapshot': '10:00 AM',
      'end_time_snapshot': '11:00 AM',
      'price_snapshot': 799,
      'duration_snapshot': 90,
      'status': AppConstants.statusUpcoming,
      'notes': 'Split AC in living room',
      'is_demo': 0,
      'created_at': '2026-12-10T10:00:00.000Z',
      'updated_at': '2026-12-10T10:00:00.000Z',
      'cancelled_at': null,
    };

    test('fromMap and status helpers work correctly', () {
      final booking = BookingModel.fromMap(sampleMap);

      expect(booking.id, 12);
      expect(booking.bookingReference, 'QS-20261215-A4K9P');
      expect(booking.timeSlotLabel, '10:00 AM – 11:00 AM');
      expect(booking.isUpcoming, isTrue);
      expect(booking.canCancel, isTrue);
      expect(booking.isCancelled, isFalse);
      expect(booking.isCompleted, isFalse);
    });

    test('cancelled status disables further cancellation', () {
      final upcoming = BookingModel.fromMap(sampleMap);
      final cancelled = upcoming.copyWith(
        status: AppConstants.statusCancelled,
        cancelledAt: '2026-12-11T09:00:00.000Z',
      );

      expect(cancelled.isCancelled, isTrue);
      expect(cancelled.canCancel, isFalse);
      expect(cancelled.cancelledAt, isNotNull);
    });
  });
}
