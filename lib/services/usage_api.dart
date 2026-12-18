import '../constants/app_constants.dart';
import '../models/app_usage.dart';
import 'api_client.dart';
import 'mock_backend.dart';

/// Application usage statistics.
class UsageApi {
  final ApiClient client;
  final MockBackend? mock;

  UsageApi(this.client, {this.mock});

  /// [period] is Daily, Weekly or Monthly.
  Future<UsageSummary> getSummary(String period, {String? studentId}) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.usage(period);
    }
    final json = await client.get('${AppConstants.usageEndpoint}/summary', query: {
      'period': period.toLowerCase(),
      if (studentId != null) 'studentId': studentId,
    });
    return UsageSummary.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// Minutes used in each hour of today (24 values) for one app.
  Future<List<int>> getHourlyUsage(String appName) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.hourlyUsage(appName);
    }
    final list = await client.get('${AppConstants.usageEndpoint}/hourly', query: {'app': appName}) as List;
    return list.map((e) => (e as num).toInt()).toList();
  }
}
