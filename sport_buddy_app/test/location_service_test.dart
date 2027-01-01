import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:sport_buddy_app/models/models.dart';
import 'package:sport_buddy_app/services/location_service.dart';

void main() {
  test('distanceKm calculates approximate KLCC to Stadium Merdeka distance', () {
    final klcc = const LatLng(3.1578, 101.7116);
    final km = distanceKm(klcc, 3.1445, 101.7010);
    expect(km, greaterThan(1.5));
    expect(km, lessThan(2.5));
  });

  test('formatDistance formats meters, decimal km, and rounded km', () {
    expect(formatDistance(0.452), '452 m');
    expect(formatDistance(2.36), '2.4 km');
    expect(formatDistance(14.8), '15 km');
  });

  test('hasVenueCoords checks both latitude and longitude', () {
    const pinned = VenuePreset(
      name: 'KLCC Park',
      city: 'KL',
      region: 'Klang Valley',
      latitude: 3.1556,
      longitude: 101.7148,
    );
    const unpinned = VenuePreset(
      name: 'Custom Court',
      city: 'PJ',
      region: 'Klang Valley',
    );
    expect(hasVenueCoords(pinned), isTrue);
    expect(hasVenueCoords(unpinned), isFalse);
  });
}
