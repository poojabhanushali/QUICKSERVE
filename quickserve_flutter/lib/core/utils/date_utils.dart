import 'package:intl/intl.dart';

class BookingDateUtils {
  BookingDateUtils._();

  /// Normalizes a DateTime to midnight local date (YYYY-MM-DD).
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Formats a DateTime to ISO storage key YYYY-MM-DD.
  static String toStorageDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses YYYY-MM-DD storage date safely.
  static DateTime? fromStorageDate(String raw) {
    try {
      final parts = raw.split('-');
      if (parts.length != 3) return null;
      final y = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final d = int.parse(parts[2]);
      return DateTime(y, m, d);
    } catch (_) {
      return null;
    }
  }

  /// Returns true if [candidate] is today or in the future relative to [today].
  static bool isValidBookingDate(DateTime candidate, {DateTime? today}) {
    final base = dateOnly(today ?? DateTime.now());
    final target = dateOnly(candidate);
    return !target.isBefore(base);
  }

  /// Validates a YYYY-MM-DD string for new booking creation.
  static String? validateBookingDateString(String? rawDate, {DateTime? today}) {
    if (rawDate == null || rawDate.trim().isEmpty) {
      return 'Please select a preferred service date.';
    }
    final parsed = fromStorageDate(rawDate.trim());
    if (parsed == null) {
      return 'Invalid booking date format.';
    }
    if (!isValidBookingDate(parsed, today: today)) {
      return 'Past dates cannot be booked. Choose today or a future date.';
    }
    return null;
  }

  /// Readable date format, e.g., "Fri, 11 Dec 2026".
  static String formatReadable(String storageDate) {
    final parsed = fromStorageDate(storageDate);
    if (parsed == null) return storageDate;
    return DateFormat('EEE, d MMM yyyy').format(parsed);
  }

  /// Long readable format, e.g., "Friday, 11 December 2026".
  static String formatLongReadable(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy').format(date);
  }

  static String formatDayShort(DateTime date) => DateFormat('EEE').format(date);
  static String formatMonthYear(DateTime date) =>
      DateFormat('MMMM yyyy').format(date);
}
