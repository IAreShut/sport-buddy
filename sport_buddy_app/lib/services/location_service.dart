import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/models.dart';

class LocationResult {
  const LocationResult({this.position, this.errorMessage});

  final LatLng? position;
  final String? errorMessage;

  bool get hasPosition => position != null;
}

typedef LocationFetcher = Future<LocationResult> Function({
  bool requestPermission,
});

const _distanceCalculator = Distance();

/// Returns distance in kilometers between [from] and the given coordinates.
double distanceKm(LatLng from, double latitude, double longitude) {
  final meters = _distanceCalculator.as(
    LengthUnit.Meter,
    from,
    LatLng(latitude, longitude),
  );
  return meters / 1000.0;
}

String formatDistance(double km) {
  if (km < 1.0) {
    final meters = (km * 1000).round();
    return '$meters m';
  }
  if (km < 10.0) {
    return '${km.toStringAsFixed(1)} km';
  }
  return '${km.round()} km';
}

bool hasVenueCoords(VenuePreset venue) =>
    venue.latitude != null && venue.longitude != null;

String venueKey(VenuePreset venue) =>
    '${venue.id ?? venue.name}-${venue.sportId ?? 0}-${venue.region}';

/// Fetches the device location on Android and Web without using dart:io.
/// When [requestPermission] is false, it returns silently if permission has
/// not been granted yet so opening the Map tab never ambushes the user.
Future<LocationResult> fetchCurrentLocation({
  bool requestPermission = true,
}) async {
  try {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationResult(
        errorMessage: requestPermission
            ? 'Location services are turned off. Enable GPS to see nearby courts.'
            : null,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      if (!requestPermission) {
        return const LocationResult();
      }
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const LocationResult(
          errorMessage:
              'Location permission denied. You can still browse all listed courts.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return LocationResult(
        errorMessage: requestPermission
            ? 'Location permission is blocked in settings. Allow access to sort courts by distance.'
            : null,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 8),
      ),
    );
    return LocationResult(
      position: LatLng(position.latitude, position.longitude),
    );
  } on TimeoutException {
    return LocationResult(
      errorMessage: requestPermission
          ? 'Could not detect your location in time. Please try again.'
          : null,
    );
  } catch (_) {
    return LocationResult(
      errorMessage: requestPermission
          ? 'Could not get your current location right now. Please try again.'
          : null,
    );
  }
}
