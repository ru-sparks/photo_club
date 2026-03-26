// lib\features\auth\bloc\auth_state.dart
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

// Initial or unauthenticated state
class AuthUnauthenticated extends AuthState {}

// Loading state: e.g., logging in or registering in progress
class AuthLoading extends AuthState {}

// Authenticated state: user is logged in
class AuthAuthenticated extends AuthState {
  final String userId;
  final String userEmail; // or Firebase User object

  AuthAuthenticated({required this.userId, required this.userEmail});

  @override
  List<Object?> get props => [userId, userEmail];
}

// Error state: authentication failed
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
