import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../models/device.dart';
import '../models/student.dart';
import '../services/api_client.dart';
import '../services/student_api.dart';

enum StudentSort { name, id, group, location }

/// Student directory for staff, plus the signed-in user's devices.
class StudentProvider extends ChangeNotifier {
  final StudentApi _api;

  StudentProvider(this._api);

  List<Student> _students = [];
  List<Device> _devices = [];
  String _query = '';
  String _filter = 'All';
  StudentSort _sort = StudentSort.name;
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;
  String get filter => _filter;
  StudentSort get sort => _sort;
  List<Student> get all => List.unmodifiable(_students);
  List<Device> get devices => List.unmodifiable(_devices);

  /// Filter chips: fixed ones plus one per group.
  List<String> get filterOptions {
    final groups = _students.map((s) => s.group).where((g) => g.isNotEmpty).toSet().toList()..sort();
    return ['All', 'Active', 'Inside', 'Outside', 'Offline', ...groups];
  }

  int get total => _students.length;
  int get activeCount => _students.where((s) => s.isActive).length;
  int get insideCount => _students.where((s) => s.isInside).length;
  int get outsideCount => _students.where((s) => s.isOutside).length;

  List<Student> get visible {
    final q = _query.trim().toLowerCase();
    final list = _students.where((s) {
      if (q.isNotEmpty &&
          !s.fullName.toLowerCase().contains(q) &&
          !s.id.toLowerCase().contains(q)) {
        return false;
      }
      return switch (_filter) {
        'All' => true,
        'Active' => s.isActive,
        'Inside' => s.isInside,
        'Outside' => s.isOutside,
        'Offline' => s.isOffline,
        _ => s.group == _filter,
      };
    }).toList();
    list.sort(switch (_sort) {
      StudentSort.name => (a, b) => a.fullName.compareTo(b.fullName),
      StudentSort.id => (a, b) => a.id.compareTo(b.id),
      StudentSort.group => (a, b) => a.group.compareTo(b.group),
      // Outside first: those need attention.
      StudentSort.location => (a, b) => _locationRank(a).compareTo(_locationRank(b)),
    });
    return list;
  }

  Student? byId(String id) {
    for (final s in _students) {
      if (s.id == id) return s;
    }
    return null;
  }

  static int _locationRank(Student s) => switch (s.boundaryStatus) {
        AppConstants.boundaryOutside => 0,
        AppConstants.boundaryUnknown => 1,
        _ => 2,
      };

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _students = await _api.getStudents();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadDevices() async {
    try {
      _devices = await _api.getMyDevices();
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
    }
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSort(StudentSort sort) {
    _sort = sort;
    notifyListeners();
  }

  /// Returns null on success, or an error message.
  Future<String?> addStudent(Student student) async {
    try {
      final saved = await _api.addStudent(student);
      _students.insert(0, saved);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// Returns the new device, or throws [ApiException].
  Future<Device> registerDevice({
    required String name,
    required String platform,
    required String enrollmentCode,
  }) async {
    final device = await _api.registerDevice(
        name: name, platform: platform, enrollmentCode: enrollmentCode);
    _devices.add(device);
    notifyListeners();
    return device;
  }

  void reset() {
    _students = [];
    _devices = [];
    _query = '';
    _filter = 'All';
    notifyListeners();
  }
}
