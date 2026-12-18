import '../constants/app_constants.dart';
import '../models/report.dart';
import 'api_client.dart';
import 'mock_backend.dart';

/// Daily and weekly reports.
class ReportApi {
  final ApiClient client;
  final MockBackend? mock;

  ReportApi(this.client, {this.mock});

  /// [type] is Daily or Weekly. [day] is any day inside the wanted period.
  Future<UsageReport> getReport(String type, DateTime day) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.report(type, day);
    }
    final json = await client.get(AppConstants.reportsEndpoint, query: {
      'type': type.toLowerCase(),
      'date': DateTime(day.year, day.month, day.day).toIso8601String(),
    });
    return UsageReport.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
