import 'dart:math' as math;

class GeoUtils {
  static const double earthRadiusMeters = 6371000;

  /// Great-circle distance between two points (haversine formula).
  static double distanceMeters(double lat1, double lon1, double lat2, double lon2) {
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.sin(dLon / 2) * math.sin(dLon / 2);
    return earthRadiusMeters * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Offset in meters (east, north) of a point from a center point.
  /// Good enough for drawing a camp-sized map.
  static ({double east, double north}) offsetMeters(
      double centerLat, double centerLon, double lat, double lon) {
    final north = _rad(lat - centerLat) * earthRadiusMeters;
    final east = _rad(lon - centerLon) * earthRadiusMeters * math.cos(_rad(centerLat));
    return (east: east, north: north);
  }

  static double _rad(double deg) => deg * math.pi / 180;
}
