import '../constants/app_constants.dart';
import '../models/device.dart';
import '../models/student.dart';
import 'api_client.dart';
import 'mock_backend.dart';

/// Student management and device enrollment.
class StudentApi {
  final ApiClient client;
  final MockBackend? mock;

  StudentApi(this.client, {this.mock});

  Future<List<Student>> getStudents() async {
    if (mock != null) {
      await mock!.delay();
      return List.of(mock!.students);
    }
    final list = await client.get(AppConstants.studentEndpoint) as List;
    return list.map((e) => Student.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Student> addStudent(Student student) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.addStudent(student);
    }
    final json = await client.post(AppConstants.studentEndpoint, body: student.toJson());
    return Student.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<List<Device>> getMyDevices() async {
    if (mock != null) {
      await mock!.delay();
      return List.of(mock!.devices);
    }
    final list = await client.get('${AppConstants.deviceEndpoint}/mine') as List;
    return list.map((e) => Device.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Device> registerDevice({
    required String name,
    required String platform,
    required String enrollmentCode,
  }) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.registerDevice(name: name, platform: platform, code: enrollmentCode);
    }
    final json = await client.post(AppConstants.deviceEndpoint, body: {
      'name': name.trim(),
      'platform': platform,
      'enrollmentCode': enrollmentCode.trim().toUpperCase(),
    });
    return Device.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
