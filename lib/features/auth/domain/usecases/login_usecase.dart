import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginParams({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });
}

class LoginUseCase {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  Future<({UserEntity? user, Failure? failure})> call(
    LoginParams params,
  ) {
    // Validate before hitting the repo
    if (params.email.isEmpty || params.password.isEmpty) {
      return Future.value((
        user: null,
        failure: const ValidationFailure('Email and password are required'),
      ));
    }

    return _repository.login(
      email: params.email,
      password: params.password,
      rememberMe: params.rememberMe,
    );
  }
}