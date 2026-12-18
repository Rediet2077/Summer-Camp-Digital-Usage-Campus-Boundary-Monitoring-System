import 'package:flutter/foundation.dart';

import '../models/app_usage.dart';
import '../services/api_client.dart';
import '../services/usage_api.dart';

/// Usage statistics for the Daily, Weekly and Monthly views.
class UsageProvider extends ChangeNotifier {
  final UsageApi _api;

  UsageProvider(this._api);

  static const periods = ['Daily', 'Weekly', 'Monthly'];

  final Map<String, UsageSummary> _summaries = {};
  String _period = 'Daily';
  bool _loading = false;
  String? _error;

  String get period => _period;
  bool get loading => _loading;
  String? get error => _error;
  UsageSummary? get current => _summaries[_period];
  UsageSummary? get today => _summaries['Daily'];

  Future<void> setPeriod(String period) async {
    _period = period;
    notifyListeners();
    if (!_summaries.containsKey(period)) await load(period);
  }

  Future<void> load([String? period, bool force = false]) async {
    final p = period ?? _period;
    if (_summaries.containsKey(p) && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _summaries[p] = await _api.getSummary(p);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _summaries.clear();
    await load(_period, true);
    if (_period != 'Daily') await load('Daily', true);
  }

  void reset() {
    _summaries.clear();
    _period = 'Daily';
    _error = null;
    notifyListeners();
  }
}
