import 'package:flutter_test/flutter_test.dart';
import 'package:quickserve/core/utils/booking_reference_generator.dart';
import 'package:quickserve/core/utils/date_utils.dart';
import 'package:quickserve/core/utils/price_formatter.dart';

void main() {
  group('BookingReferenceGenerator', () {
    test('generates valid unique references', () {
      final fixedDate = DateTime(2026, 12, 11);
      final refs = List.generate(
        100,
        (_) => BookingReferenceGenerator.generate(now: fixedDate),
      );

      for (final ref in refs) {
        expect(ref.startsWith('QS-20261211-'), isTrue);
        expect(BookingReferenceGenerator.isValidFormat(ref), isTrue);
      }

      // Extremely high probability of 100 distinct 5-char tokens
      expect(refs.toSet().length, greaterThan(95));
    });
  });

  group('BookingDateUtils', () {
    final today = DateTime(2026, 12, 10);

    test('accepts today and future dates', () {
      expect(
        BookingDateUtils.isValidBookingDate(DateTime(2026, 12, 10),
            today: today),
        isTrue,
      );
      expect(
        BookingDateUtils.isValidBookingDate(DateTime(2026, 12, 11),
            today: today),
        isTrue,
      );
      expect(
        BookingDateUtils.validateBookingDateString('2026-12-15', today: today),
        isNull,
      );
    });

    test('rejects past dates and malformed strings', () {
      expect(
        BookingDateUtils.isValidBookingDate(DateTime(2026, 12, 9),
            today: today),
        isFalse,
      );
      expect(
        BookingDateUtils.validateBookingDateString('2026-12-09', today: today),
        isNotNull,
      );
      expect(
        BookingDateUtils.validateBookingDateString('', today: today),
        isNotNull,
      );
      expect(
        BookingDateUtils.validateBookingDateString('invalid-date',
            today: today),
        isNotNull,
      );
    });
  });

  group('PriceFormatter', () {
    test('formats INR currency and durations cleanly', () {
      expect(PriceFormatter.formatInr(499), '₹499');
      expect(PriceFormatter.formatInr(1499), '₹1,499');
      expect(PriceFormatter.formatDuration(60), '1 hr');
      expect(PriceFormatter.formatDuration(90), '1h 30m');
      expect(PriceFormatter.formatDuration(240), '4 hrs');
    });
  });
}
