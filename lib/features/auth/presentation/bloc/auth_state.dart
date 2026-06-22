import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

/// App is checking if user is logged in
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Splash screen showing
class AuthSplash extends AuthState {
  const AuthSplash();
}

/// Need to show onboarding
class AuthOnboarding extends AuthState {
  const AuthOnboarding();
}

/// Need to show login
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Loading (login/register in progress)
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User is authenticated
class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

/// Auth action failed
class AuthFailureState extends AuthState {
  final String message;
  const AuthFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Forgot password email sent
class ForgotPasswordSuccess extends AuthState {
  const ForgotPasswordSuccess();
}

/// Register success — navigate to login
class RegisterSuccess extends AuthState {
  const RegisterSuccess();
}