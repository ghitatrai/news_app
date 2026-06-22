import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/check_auth_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../../auth/data/datasources/auth_local_datasource.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final CheckAuthUseCase _checkAuthUseCase;
  final AuthLocalDataSource _localDataSource;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required CheckAuthUseCase checkAuthUseCase,
    required AuthLocalDataSource localDataSource,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase,
        _checkAuthUseCase = checkAuthUseCase,
        _localDataSource = localDataSource,
        super(const AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<ForgotPasswordSubmitted>(_onForgotPasswordSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<OnboardingCompleted>(_onOnboardingCompleted);
  }

  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthSplash());

    print("🔎 AUTH_TRACE: 1. Splash emitted. Entering 2-second animation delay...");
    await Future.delayed(const Duration(seconds: 2));
    print("🔎 AUTH_TRACE: 2. Animation delay finished.");

    try {
      print("🔎 AUTH_TRACE: 3. Attempting to read onboarding flag from local data source...");
      final isDone = _localDataSource.isOnboardingComplete == true;
      print("🔎 AUTH_TRACE: 4. Onboarding flag successfully evaluated to: $isDone");

      if (!isDone) {
        print("🔎 AUTH_TRACE: Redirecting -> AuthOnboarding");
        emit(const AuthOnboarding());
        return;
      }

      print("🔎 AUTH_TRACE: 5. Invoking CheckAuthUseCase framework call...");
      final user = await _checkAuthUseCase();
      print("🔎 AUTH_TRACE: 6. CheckAuthUseCase successfully returned: $user");

      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e, stack) {
      print("❌ AUTH_TRACE: Exception thrown during boot sequence: $e");
      print(stack);
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _loginUseCase(
      LoginParams(
        email: event.email,
        password: event.password,
        rememberMe: event.rememberMe,
      ),
    );

    if (result.failure != null) {
      emit(AuthFailureState(message: result.failure!.message));
    } else {
      emit(AuthAuthenticated(user: result.user!));
    }
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _registerUseCase(
      RegisterParams(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
        confirmPassword: event.confirmPassword,
      ),
    );

    if (result.failure != null) {
      emit(AuthFailureState(message: result.failure!.message));
    } else {
      emit(const RegisterSuccess());
    }
  }

  Future<void> _onForgotPasswordSubmitted(
    ForgotPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    emit(const ForgotPasswordSuccess());
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _logoutUseCase();
    emit(const AuthUnauthenticated());
  }

  Future<void> _onOnboardingCompleted(
    OnboardingCompleted event,
    Emitter<AuthState> emit,
  ) async {
    await _localDataSource.setOnboardingComplete();
    emit(const AuthUnauthenticated());
  }
}