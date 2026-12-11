import 'package:flutter_test/flutter_test.dart';
import 'package:quickserve/models/service_model.dart';

void main() {
  group('ServiceModel', () {
    const sampleMap = {
      'id': 1,
      'name': 'Home Cleaning',
      'category': 'Cleaning',
      'description': 'Full apartment cleaning service.',
      'price': 499,
      'duration_minutes': 120,
      'image_asset': 'assets/images/service_home_cleaning.jpg',
      'is_featured': 1,
      'is_popular': 1,
      'is_active': 1,
      'created_at': '2026-12-10T10:00:00.000Z',
      'updated_at': '2026-12-10T10:00:00.000Z',
    };

    test('fromMap parses fields accurately', () {
      final service = ServiceModel.fromMap(sampleMap);

      expect(service.id, 1);
      expect(service.name, 'Home Cleaning');
      expect(service.category, 'Cleaning');
      expect(service.price, 499);
      expect(service.durationMinutes, 120);
      expect(service.isFeatured, isTrue);
      expect(service.isPopular, isTrue);
      expect(service.isActive, isTrue);
    });

    test('toMap round-trips back to database map', () {
      final service = ServiceModel.fromMap(sampleMap);
      final roundTrip = service.toMap();

      expect(roundTrip, equals(sampleMap));
    });

    test('copyWith creates modified copy without mutating original', () {
      final original = ServiceModel.fromMap(sampleMap);
      final updated = original.copyWith(price: 599, isFeatured: false);

      expect(original.price, 499);
      expect(original.isFeatured, isTrue);
      expect(updated.price, 599);
      expect(updated.isFeatured, isFalse);
      expect(updated.name, 'Home Cleaning');
    });
  });
}
