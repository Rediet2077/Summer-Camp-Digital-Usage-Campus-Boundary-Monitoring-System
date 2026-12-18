import 'package:geolocator/geolocator.dart';

import '../models/camp_boundary.dart';

class GeoPoint {
  final double latitude;
  final double longitude;
  final double accuracyMeters;

  const GeoPoint(this.latitude, this.longitude, {this.accuracyMeters = 0});
}

class LocationUnavailable implements Exception {
  final String message;
  const LocationUnavailable(this.message);

  @override
  String toString() => message;
}

/// Where the device position comes from.
abstract class LocationSource {
  /// Current position. Throws [LocationUnavailable] when it cannot be read.
  Future<GeoPoint> currentPosition();
}

/// Real GPS position through the geolocator package.
class GpsLocationSource implements LocationSource {
  @override
  Future<GeoPoint> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationUnavailable('Location services are turned off. Please turn them on.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationUnavailable('Location permission was denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable('Location permission is blocked. Allow it in the device settings.');
    }
    final p = await Geolocator.getCurrentPosition();
    return GeoPoint(p.latitude, p.longitude, accuracyMeters: p.accuracy);
  }
}

/// Fake position for demo mode: near the camp center, or outside when
/// [outside] is true. Lets the geofence be shown without walking anywhere.
class SimulatedLocationSource implements LocationSource {
  final CampBoundary Function() boundary;
  bool outside = false;

  SimulatedLocationSource(this.boundary);

  @override
  Future<GeoPoint> currentPosition() async {
    final b = boundary();
    // 1 degree of latitude is about 111 km.
    final metersNorth = outside ? b.radiusMeters * 1.6 : b.radiusMeters * 0.35;
    return GeoPoint(b.centerLatitude + metersNorth / 111000, b.centerLongitude + 0.0008,
        accuracyMeters: 8);
  }
}
