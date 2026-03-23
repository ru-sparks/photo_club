// lib/features/auth/domain/entities/auth_user.dart
//
// Domain entity for authenticated users.
// This keeps the app's core layers independent from Firebase-specific types.

class AuthUser {
  final String uid;
  final String? email;

  const AuthUser({
    required this.uid,
    required this.email,
  });
}
