import 'dart:async';

import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../models/alert.dart';
import '../models/camp_boundary.dart';
import '../models/location_event.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/location_api.dart';
import '../services/location_service.dart';

/// Geofence status: is the student inside the camp boundary?
///
/// Reads the position, compares it with the camp circle, and when the
/// student crosses the boundary it records a location event and raises an alert.
class LocationProvider extends ChangeNotifier {
  final LocationApi _api;
  final LocationSource _source;

  /// Called when a boundary crossing should create a notification.
  final Future<void> Function(Alert alert)? onAlert;

  LocationProvider(this._api, this._source, {this.onAlert});

  CampBoundary? _boundary;
  GeoPoint? _position;
  String _status = AppConstants.boundaryUnknown;
  DateTime? _updatedAt;
  DateTime? _leftAt;
  List<LocationEvent> _events = [];
  bool _loading = false;
  String? _error;
  User? _user;
  Timer? _timer;

  CampBoundary? get boundary => _boundary;
  GeoPoint? get position => _position;
  String get status => _status;
  bool get isInside => _status == AppConstants.boundaryInside;
  bool get isOutside => _status == AppConstants.boundaryOutside;
  DateTime? get updatedAt => _updatedAt;
  bool get loading => _loading;
  String? get error => _error;
  List<LocationEvent> get events => List.unmodifiable(_events);

  /// True in demo mode, where the position can be simulated.
  bool get canSimulate => _source is SimulatedLocationSource;
  bool get simulatingOutside => _source is SimulatedLocationSource && _source.outside;

  double? get distanceFromCenter => (_boundary != null && _position != null)
      ? _boundary!.distanceTo(_position!.latitude, _position!.longitude)
      : null;

  List<LocationEvent> eventsOfType(String? type) =>
      type == null ? events : _events.where((e) => e.type == type).toList();

  /// Total time spent outside the camp today.
  Duration get outsideToday {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    var total = Duration.zero;
    for (final e in _events) {
      if (e.isEntered && e.time.isAfter(start) && e.outsideDuration != null) {
        total += e.outsideDuration!;
      }
    }
    if (isOutside && _leftAt != null) total += now.difference(_leftAt!);
    return total;
  }

  /// Loads the boundary and history, then checks the position. Re-checks
  /// every [interval] until [stop] is called.
  Future<void> start(User user, {Duration interval = const Duration(minutes: 1)}) async {
    _user = user;
    try {
      _boundary = await _api.getBoundary();
      _events = await _api.getEvents(studentId: user.isStudent ? user.id : null);
      final last = _events.isEmpty ? null : _events.first;
      if (last != null) {
        _status = last.statusLabel;
        if (last.isLeft) _leftAt = last.time;
      }
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    if (user.isStudent) {
      await refresh();
      _timer?.cancel();
      _timer = Timer.periodic(interval, (_) => refresh());
    }
  }

  Future<void> refresh() async {
    final boundary = _boundary;
    final user = _user;
    if (boundary == null || user == null) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final p = await _source.currentPosition();
      _position = p;
      _updatedAt = DateTime.now();
      final newStatus = boundary.contains(p.latitude, p.longitude)
          ? AppConstants.boundaryInside
          : AppConstants.boundaryOutside;
      if (newStatus != _status) await _onCrossing(newStatus, p, user);
      _status = newStatus;
    } on LocationUnavailable catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Could not read your location.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Demo mode only: pretend the student walked out of (or back into) camp.
  Future<void> toggleSimulatedOutside() async {
    final s = _source;
    if (s is! SimulatedLocationSource) return;
    s.outside = !s.outside;
    await refresh();
  }

  Future<void> _onCrossing(String newStatus, GeoPoint p, User user) async {
    final wasKnown = _status != AppConstants.boundaryUnknown;
    final now = DateTime.now();
    final entering = newStatus == AppConstants.boundaryInside;
    // The first reading only sets the status; nothing was crossed.
    if (!wasKnown && entering) return;

    final outsideFor = entering && _leftAt != null ? now.difference(_leftAt!) : null;
    final event = LocationEvent(
      id: 'ev-${now.microsecondsSinceEpoch}',
      studentId: user.id,
      type: entering ? AppConstants.eventEnteredCamp : AppConstants.eventLeftCamp,
      time: now,
      latitude: p.latitude,
      longitude: p.longitude,
      outsideDuration: outsideFor,
    );
    _leftAt = entering ? null : now;
    _events.insert(0, event);
    try {
      await _api.reportEvent(event);
    } on ApiException {
      // Kept locally if the server cannot be reached.
    }

    await onAlert?.call(Alert(
      id: 'al-${now.microsecondsSinceEpoch}',
      category: 'Location',
      type: entering ? 'Entered Camp' : AppConstants.alertLeftCamp,
      severity: entering ? AppConstants.severityLow : AppConstants.severityHigh,
      title: entering ? 'You are inside camp' : 'You left the camp area',
      message: entering
          ? 'Welcome back. You entered the camp${outsideFor != null ? ' after ${outsideFor.inMinutes} minutes outside' : ''}.'
          : 'You are outside the camp boundary. Your supervisor has been told.',
      time: now,
      studentId: user.id,
    ));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void reset() {
    stop();
    _user = null;
    _position = null;
    _status = AppConstants.boundaryUnknown;
    _events = [];
    _leftAt = null;
    _updatedAt = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
