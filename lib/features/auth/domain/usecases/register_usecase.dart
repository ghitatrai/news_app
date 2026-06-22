import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterParams {
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;

  const RegisterParams({
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });
}

class RegisterUseCase {
  final AuthRepository _repository;
  const RegisterUseCase(this._repository);

  Future<({UserEntity? user, Failure? failure})> call(
    RegisterParams params,
  ) {
    if (params.password != params.confirmPassword) {
      return Future.value((
        user: null,
        failure: const ValidationFailure('Passwords do not match'),
      ));
    }
    if (params.password.length < 6) {
      return Future.value((
        user: null,
        failure: const ValidationFailure(
          'Password must be at least 6 characters',
        ),
      ));
    }

    return _repository.register(
      fullName: params.fullName,
      email: params.email,
      password: params.password,
    );
  }
}