import 'package:flutter/foundation.dart';

import '../models/alert.dart';
import '../models/user.dart';
import '../services/alert_api.dart';
import '../services/api_client.dart';

/// Notifications list: filtering, read state, resolve and dismiss.
class AlertProvider extends ChangeNotifier {
  final AlertApi _api;

  AlertProvider(this._api);

  static const categories = ['All', 'Usage', 'Location', 'System'];
  static const severities = ['Critical', 'High', 'Medium', 'Low'];

  List<Alert> _alerts = [];
  String _category = 'All';
  String? _severity;
  bool _loading = false;
  String? _error;

  String get category => _category;
  String? get severity => _severity;
  bool get loading => _loading;
  String? get error => _error;
  List<Alert> get all => List.unmodifiable(_alerts);

  int get unreadCount => _alerts.where((a) => !a.isRead).length;

  /// Alerts for the selected tab and severity, newest first.
  List<Alert> get visible {
    final list = _alerts
        .where((a) => _category == 'All' || a.category == _category)
        .where((a) => _severity == null || a.severity == _severity)
        .toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    return list;
  }

  int countFor(String category) =>
      category == 'All' ? _alerts.length : _alerts.where((a) => a.category == category).length;

  Future<void> load(User user) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _alerts = await _api.getAlerts(user);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _category = category;
    notifyListeners();
  }

  void setSeverity(String? severity) {
    _severity = severity;
    notifyListeners();
  }

  Future<void> markRead(Alert alert) => _replace(alert.copyWith(isRead: true));

  Future<void> resolve(Alert alert) => _replace(alert.copyWith(isRead: true, isResolved: true));

  Future<void> markAllRead() async {
    _alerts = _alerts.map((a) => a.copyWith(isRead: true)).toList();
    notifyListeners();
    await _api.markAllRead();
  }

  Future<void> dismiss(Alert alert) async {
    _alerts.removeWhere((a) => a.id == alert.id);
    notifyListeners();
    await _api.delete(alert.id);
  }

  /// Adds an alert raised on this device (for example, leaving the camp).
  Future<void> add(Alert alert) async {
    _alerts.insert(0, alert);
    notifyListeners();
    try {
      await _api.create(alert);
    } on ApiException {
      // Kept locally; the server will get it on the next sync.
    }
  }

  void reset() {
    _alerts = [];
    _category = 'All';
    _severity = null;
    notifyListeners();
  }

  Future<void> _replace(Alert updated) async {
    final i = _alerts.indexWhere((a) => a.id == updated.id);
    if (i < 0) return;
    _alerts[i] = updated;
    notifyListeners();
    await _api.update(updated);
  }
}
