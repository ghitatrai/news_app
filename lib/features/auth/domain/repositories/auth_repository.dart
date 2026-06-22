import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

/// Abstract contract — Domain defines WHAT, Data decides HOW.
/// The domain layer never imports from data layer. Ever.
abstract class AuthRepository {
  /// Returns a [UserEntity] on success, [Failure] on error.
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<({UserEntity? user, Failure? failure})> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<({bool success, Failure? failure})> logout();

  Future<({bool success, Failure? failure})> forgotPassword({
    required String email,
  });

  /// Check if user is already logged in (for splash screen)
  Future<UserEntity?> getLoggedInUser();
}