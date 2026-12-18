import '../constants/app_constants.dart';
import '../models/camp_boundary.dart';
import '../models/location_event.dart';
import 'api_client.dart';
import 'mock_backend.dart';

/// Camp boundary and boundary-crossing events.
class LocationApi {
  final ApiClient client;
  final MockBackend? mock;

  LocationApi(this.client, {this.mock});

  Future<CampBoundary> getBoundary() async {
    if (mock != null) return mock!.boundary;
    final json = await client.get(AppConstants.boundaryEndpoint);
    return CampBoundary.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<List<LocationEvent>> getEvents({String? studentId}) async {
    if (mock != null) {
      await mock!.delay();
      final list = mock!.events.where((e) => studentId == null || e.studentId == studentId).toList()
        ..sort((a, b) => b.time.compareTo(a.time));
      return list;
    }
    final list = await client.get(AppConstants.locationEndpoint,
        query: {if (studentId != null) 'studentId': studentId}) as List;
    return list.map((e) => LocationEvent.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  /// Reports a boundary crossing detected on this device.
  Future<LocationEvent> reportEvent(LocationEvent event) async {
    if (mock != null) {
      mock!.events.insert(0, event);
      return event;
    }
    final json = await client.post(AppConstants.locationEndpoint, body: event.toJson());
    return LocationEvent.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
