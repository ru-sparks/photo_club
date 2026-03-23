// lib/features/auth/domain/repositories/auth_repository.dart
//
// Contract (abstraction) for auth operations.
// Presentation and Cubit depend on this interface, not on Firebase.

import 'package:flutter_auth_app/features/auth/domain/entities/auth_user.dart';

abstract class IAuthRepository {
  /// Signs in and returns the authenticated app-level user.
  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  /// Registers a new account and returns the authenticated app-level user.
  Future<AuthUser> register({
    required String email,
    required String password,
  });

  /// Signs out the current user session.
  Future<void> signOut();

  /// Snapshot of the current signed-in user (if any).
  AuthUser? getCurrentUser();
}
