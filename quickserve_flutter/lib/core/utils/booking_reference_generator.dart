import 'dart:math';

class BookingReferenceGenerator {
  BookingReferenceGenerator._();

  static final Random _random = Random();
  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Generates a deterministic-format unique booking reference:
  /// e.g., QS-20261211-K8P4M
  static String generate({DateTime? now}) {
    final date = now ?? DateTime.now();
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final suffix = List.generate(
      5,
      (_) => _alphabet[_random.nextInt(_alphabet.length)],
    ).join();
    return 'QS-$y$m$d-$suffix';
  }

  static bool isValidFormat(String reference) {
    final pattern = RegExp(r'^QS-(?:DEMO-)?[A-Z0-9-]+$');
    return reference.trim().isNotEmpty && pattern.hasMatch(reference.trim());
  }
}
