import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/data/models/property.dart';

void main() {
  group('Property.fromMap', () {
    test('parses a complete Supabase/Postgres row', () {
      final property = Property.fromMap('prop-1', <String, dynamic>{
        'ownerId': 'owner-1',
        'title': 'Sunny room near metro',
        'description': 'Well lit room with attached bathroom.',
        'category': 'pg',
        'city': 'Jaipur',
        'state': 'Rajasthan',
        'locality': 'Malviya Nagar',
        'addressLine': '12, Main Road',
        'landmark': 'Near metro station',
        'pinCode': '302017',
        'latitude': 26.85,
        'longitude': 75.81,
        'monthlyRent': 8500,
        'deposit': 17000,
        'furnishing': 'semiFurnished',
        'imageUrls': <String>['https://example.com/one.jpg'],
        'status': 'approved',
        'isFeatured': true,
        'ownerVerified': true,
      });

      expect(property.id, 'prop-1');
      expect(property.ownerId, 'owner-1');
      expect(property.category, PropertyCategory.pg);
      expect(property.furnishing, FurnishingStatus.semiFurnished);
      expect(property.status, PropertyStatus.approved);
      expect(property.status.isPubliclyVisible, isTrue);
      expect(property.monthlyRent, 8500);
      expect(property.deposit, 17000);
      expect(property.imageUrls, hasLength(1));
      expect(property.hasLocation, isTrue);
      expect(property.isFeatured, isTrue);
      expect(property.ownerVerified, isTrue);
      expect(property.displayLocation, 'Malviya Nagar, Jaipur, Rajasthan');
    });

    test('falls back safely for a minimal document', () {
      final property = Property.fromMap('prop-2', <String, dynamic>{});
      expect(property.ownerId, '');
      expect(property.category, PropertyCategory.room);
      expect(property.furnishing, FurnishingStatus.unfurnished);
      expect(property.status, PropertyStatus.draft);
      expect(property.monthlyRent, 0);
      expect(property.hasLocation, isFalse);
      expect(property.displayLocation, '');
    });

    test('toMap round-trips the core fields', () {
      const original = Property(
        id: 'prop-3',
        ownerId: 'owner-3',
        title: 'Studio flat',
        description: 'Compact studio in the city centre.',
        category: PropertyCategory.flat,
        city: 'Pune',
        state: 'Maharashtra',
        locality: 'Kothrud',
        monthlyRent: 15000,
        deposit: 30000,
        furnishing: FurnishingStatus.furnished,
        status: PropertyStatus.pendingApproval,
      );
      final map = original.toMap();
      final restored = Property.fromMap(original.id, map);
      expect(restored.title, original.title);
      expect(restored.category, original.category);
      expect(restored.monthlyRent, original.monthlyRent);
      expect(restored.status, original.status);
      expect(restored.furnishing, original.furnishing);
    });
  });

  group('PropertySearchCriteria query parameters', () {
    test('parses and serializes filters', () {
      final criteria = PropertySearchCriteria.fromQueryParameters(
        <String, String>{
          'city': 'Jaipur',
          'category': 'flat',
          'maxRent': '20000',
          'q': 'balcony',
        },
      );
      expect(criteria.city, 'Jaipur');
      expect(criteria.category, PropertyCategory.flat);
      expect(criteria.maxMonthlyRent, 20000);
      expect(criteria.query, 'balcony');

      final encoded = criteria.toQueryParameters();
      expect(encoded['city'], 'Jaipur');
      expect(encoded['category'], 'flat');
      expect(encoded['maxRent'], '20000');
    });

    test('ignores invalid category and rent values', () {
      final criteria = PropertySearchCriteria.fromQueryParameters(
        <String, String>{'category': 'villa', 'maxRent': 'abc'},
      );
      expect(criteria.category, isNull);
      expect(criteria.maxMonthlyRent, isNull);
    });
  });
}
