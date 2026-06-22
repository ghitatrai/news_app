import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final NetworkInfo _networkInfo;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

  @override
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final user = await _remote.login(email: email, password: password);

      // Cache user locally
      await _local.cacheUser(user);

      // Save credentials if remember me
      if (rememberMe) {
        await _local.saveCredentials(email, password);
      }

      return (user: user, failure: null);
    } on AuthException catch (e) {
      return (user: null, failure: AuthFailure(e.message));
    } on ServerException catch (e) {
      return (user: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (user: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({UserEntity? user, Failure? failure})> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final user = await _remote.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      await _local.cacheUser(user);
      return (user: user, failure: null);
    } on AuthException catch (e) {
      return (user: null, failure: AuthFailure(e.message));
    } catch (e) {
      return (user: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> logout() async {
    try {
      await _local.clearUser();
      return (success: true, failure: null);
    } catch (e) {
      return (success: false, failure: CacheFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> forgotPassword({
    required String email,
  }) async {
    try {
      await _remote.forgotPassword(email: email);
      return (success: true, failure: null);
    } on AuthException catch (e) {
      return (success: false, failure: AuthFailure(e.message));
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<UserEntity?> getLoggedInUser() async {
    return _local.getCachedUser();
  }
}