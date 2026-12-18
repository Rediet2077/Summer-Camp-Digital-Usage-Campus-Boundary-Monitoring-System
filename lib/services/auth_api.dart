import '../constants/app_constants.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'mock_backend.dart';

typedef LoginResult = ({String token, User user});

/// Authentication: login, Google login, current user and logout.
class AuthApi {
  final ApiClient client;
  final MockBackend? mock;

  AuthApi(this.client, {this.mock});

  Future<LoginResult> login(String email, String password) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.login(email, password);
    }
    final json = await client.post(AppConstants.loginEndpoint,
        body: {'email': email.trim(), 'password': password}) as Map<String, dynamic>;
    return (token: json['token'] as String, user: User.fromJson(json['user'] as Map<String, dynamic>));
  }

  /// In demo mode this signs in as the demo student. With a real backend,
  /// pass the Google ID token from the google_sign_in package.
  Future<LoginResult> loginWithGoogle({String? idToken}) async {
    if (mock != null) {
      await mock!.delay();
      return mock!.loginWithGoogle();
    }
    if (idToken == null) {
      throw const ApiException('Google sign-in is not set up for this build.');
    }
    final json = await client.post('${AppConstants.loginEndpoint}/google',
        body: {'idToken': idToken}) as Map<String, dynamic>;
    return (token: json['token'] as String, user: User.fromJson(json['user'] as Map<String, dynamic>));
  }

  Future<User> me(String token) async {
    if (mock != null) return mock!.userForToken(token);
    final json = await client.get(AppConstants.meEndpoint) as Map<String, dynamic>;
    return User.fromJson(json);
  }

  Future<void> logout(String token) async {
    if (mock != null) return mock!.logout(token);
    try {
      await client.post('/api/auth/logout');
    } on ApiException {
      // Logging out locally is enough if the server is unreachable.
    }
  }
}
