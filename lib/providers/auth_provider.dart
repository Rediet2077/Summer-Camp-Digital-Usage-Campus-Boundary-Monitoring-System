import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_api.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

/// Who is signed in. Keeps the session in local storage so the user stays
/// logged in after closing the app.
class AuthProvider extends ChangeNotifier {
  final AuthApi _api;
  final ApiClient _client;

  AuthProvider(this._api, this._client);

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  String? _token;
  bool _busy = false;
  String? _error;

  AuthStatus get status => _status;
  User? get user => _user;
  bool get isLoggedIn => _status == AuthStatus.loggedIn;
  bool get busy => _busy;
  String? get error => _error;

  /// Restores a saved session. Call once at start-up.
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    if (token == null) {
      _setLoggedOut();
      return;
    }
    _client.token = token;
    try {
      _user = await _api.me(token);
      _token = token;
      _status = AuthStatus.loggedIn;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _clearStorage();
        _setLoggedOut(notify: false);
      } else {
        // Offline: keep the saved user so the app still opens.
        final saved = prefs.getString(AppConstants.userJsonKey);
        if (saved != null) {
          _user = User.fromJson(jsonDecode(saved) as Map<String, dynamic>);
          _token = token;
          _status = AuthStatus.loggedIn;
        } else {
          _setLoggedOut(notify: false);
        }
      }
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) =>
      _run(() => _api.login(email, password));

  Future<bool> loginWithGoogle() => _run(() => _api.loginWithGoogle());

  Future<void> logout() async {
    final token = _token;
    if (token != null) await _api.logout(token);
    await _clearStorage();
    _setLoggedOut();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<LoginResult> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await action();
      _token = result.token;
      _user = result.user;
      _client.token = result.token;
      _status = AuthStatus.loggedIn;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.tokenKey, result.token);
      await prefs.setString(AppConstants.userIdKey, result.user.id);
      await prefs.setString(AppConstants.userNameKey, result.user.fullName);
      await prefs.setString(AppConstants.userRoleKey, result.user.role);
      await prefs.setString(AppConstants.userJsonKey, jsonEncode(result.user.toJson()));
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void _setLoggedOut({bool notify = true}) {
    _user = null;
    _token = null;
    _client.token = null;
    _status = AuthStatus.loggedOut;
    if (notify) notifyListeners();
  }

  Future<void> _clearStorage() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in [
      AppConstants.tokenKey,
      AppConstants.userIdKey,
      AppConstants.userNameKey,
      AppConstants.userRoleKey,
      AppConstants.userJsonKey,
    ]) {
      await prefs.remove(k);
    }
  }
}
