import '../constants/app_constants.dart';
import '../models/alert.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'mock_backend.dart';

/// Alerts and notifications.
class AlertApi {
  final ApiClient client;
  final MockBackend? mock;

  AlertApi(this.client, {this.mock});

  Future<List<Alert>> getAlerts(User user) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.alertsFor(user);
    }
    final list = await client.get(AppConstants.alertsEndpoint) as List;
    return list.map((e) => Alert.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Alert> create(Alert alert) async {
    if (mock != null) {
      mock!.alerts.insert(0, alert);
      return alert;
    }
    final json = await client.post(AppConstants.alertsEndpoint, body: alert.toJson());
    return Alert.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<void> update(Alert alert) async {
    if (mock != null) {
      final i = mock!.alerts.indexWhere((a) => a.id == alert.id);
      if (i >= 0) mock!.alerts[i] = alert;
      return;
    }
    await client.patch('${AppConstants.alertsEndpoint}/${alert.id}',
        body: {'isRead': alert.isRead, 'isResolved': alert.isResolved});
  }

  Future<void> markAllRead() async {
    if (mock != null) {
      for (var i = 0; i < mock!.alerts.length; i++) {
        mock!.alerts[i] = mock!.alerts[i].copyWith(isRead: true);
      }
      return;
    }
    await client.post('${AppConstants.alertsEndpoint}/read-all');
  }

  Future<void> delete(String id) async {
    if (mock != null) {
      mock!.alerts.removeWhere((a) => a.id == id);
      return;
    }
    await client.delete('${AppConstants.alertsEndpoint}/$id');
  }
}
