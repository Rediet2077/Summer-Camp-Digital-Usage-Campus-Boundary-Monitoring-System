import '../utils/geo_utils.dart';

/// A circular geofence around the camp.
class CampBoundary {
  final String name;
  final double centerLatitude;
  final double centerLongitude;
  final double radiusMeters;

  const CampBoundary({
    required this.name,
    required this.centerLatitude,
    required this.centerLongitude,
    required this.radiusMeters,
  });

  double distanceTo(double latitude, double longitude) =>
      GeoUtils.distanceMeters(centerLatitude, centerLongitude, latitude, longitude);

  bool contains(double latitude, double longitude) =>
      distanceTo(latitude, longitude) <= radiusMeters;

  factory CampBoundary.fromJson(Map<String, dynamic> json) => CampBoundary(
        name: json['name'] as String? ?? 'Camp',
        centerLatitude: (json['centerLatitude'] as num).toDouble(),
        centerLongitude: (json['centerLongitude'] as num).toDouble(),
        radiusMeters: (json['radiusMeters'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'centerLatitude': centerLatitude,
        'centerLongitude': centerLongitude,
        'radiusMeters': radiusMeters,
      };
}
