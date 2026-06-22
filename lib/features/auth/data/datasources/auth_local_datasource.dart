import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  UserModel? getCachedUser();
  Future<void> clearUser();
  Future<void> saveCredentials(String email, String password);
  ({String? email, String? password}) getSavedCredentials();
  bool get isOnboardingComplete;
  Future<void> setOnboardingComplete();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final LocalStorage _localStorage;

  const AuthLocalDataSourceImpl({required LocalStorage localStorage})
      : _localStorage = localStorage;

  static const String _savedEmailKey = 'SAVED_EMAIL';
  static const String _savedPasswordKey = 'SAVED_PASSWORD';

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      await _localStorage.setString(
        AppConstants.authTokenKey,
        user.toJsonString(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache user: $e');
    }
  }

  @override
  UserModel? getCachedUser() {
    try {
      final jsonString = _localStorage.getString(AppConstants.authTokenKey);
      if (jsonString == null) return null;
      return UserModel.fromJsonString(jsonString);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearUser() async {
    await _localStorage.remove(AppConstants.authTokenKey);
  }

  @override
  Future<void> saveCredentials(String email, String password) async {
    await _localStorage.setString(_savedEmailKey, email);
    await _localStorage.setString(_savedPasswordKey, password);
    await _localStorage.setBool(AppConstants.rememberMeKey, value: true);
  }

  @override
  ({String? email, String? password}) getSavedCredentials() {
    final rememberMe = _localStorage.getBool(AppConstants.rememberMeKey);
    if (!rememberMe) return (email: null, password: null);
    return (
      email: _localStorage.getString(_savedEmailKey),
      password: _localStorage.getString(_savedPasswordKey),
    );
  }

  @override
  bool get isOnboardingComplete =>
      _localStorage.getBool(AppConstants.onboardingKey);

  @override
  Future<void> setOnboardingComplete() =>
      _localStorage.setBool(AppConstants.onboardingKey, value: true);
}