import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String email,
    required String password,
  });

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> forgotPassword({required String email});
}

/// LOCAL MOCK — Simulates a real backend.
/// When you have a real API, replace ONLY this class.
/// All other layers stay exactly the same. ← This is Clean Architecture's power.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  // Simulated user database
  static final List<Map<String, String>> _users = [
    {
      'id': '1',
      'fullName': 'Demo User',
      'email': 'demo@news.com',
      'password': '123456',
    },
  ];

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final user = _users.where(
      (u) => u['email'] == email.toLowerCase().trim() &&
             u['password'] == password,
    );

    if (user.isEmpty) {
      throw AuthException(
        message: 'Invalid email or password. Try demo@news.com / 123456',
      );
    }

    final u = user.first;
    return UserModel(
      id: u['id']!,
      fullName: u['fullName']!,
      email: u['email']!,
      createdAt: DateTime(2024),
    );
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    // Check if email already registered
    final exists = _users.any(
      (u) => u['email'] == email.toLowerCase().trim(),
    );

    if (exists) {
      throw AuthException(message: 'Email already registered');
    }

    final newUser = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'fullName': fullName,
      'email': email.toLowerCase().trim(),
      'password': password,
    };

    _users.add(newUser);

    return UserModel.mock(fullName: fullName, email: email);
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    await Future.delayed(const Duration(seconds: 1));

    final exists = _users.any(
      (u) => u['email'] == email.toLowerCase().trim(),
    );

    if (!exists) {
      throw AuthException(message: 'No account found with this email');
    }
    // In a real app: trigger email sending via API
  }
}