import 'package:equatable/equatable.dart';

/// Pure Dart class — no Flutter, no JSON, no external deps.
/// This is what the rest of the app knows about a "user".
class UserEntity extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final String? avatarUrl;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.avatarUrl,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, email];
}