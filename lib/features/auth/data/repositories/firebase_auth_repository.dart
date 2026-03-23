// lib/features/auth/data/repositories/firebase_auth_repository.dart
//
// Concrete data-layer implementation backed by FirebaseAuth.
// All direct Firebase calls stay here so upper layers remain clean.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_auth_app/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_auth_app/features/auth/domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements IAuthRepository {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    // Trim user input defensively so accidental whitespace does not break auth.
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    final result = await _firebaseAuth.signInWithEmailAndPassword(
      email: trimmedEmail,
      password: trimmedPassword,
    );

    // Firebase should always return a user here, but we guard anyway for safety.
    final firebaseUser = result.user ?? _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Sign-in succeeded but no authenticated user was returned.',
      );
    }

    return AuthUser(uid: firebaseUser.uid, email: firebaseUser.email);
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    final result = await _firebaseAuth.createUserWithEmailAndPassword(
      email: trimmedEmail,
      password: trimmedPassword,
    );

    final firebaseUser = result.user ?? _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message:
            'Registration succeeded but no authenticated user was returned.',
      );
    }

    return AuthUser(uid: firebaseUser.uid, email: firebaseUser.email);
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  @override
  AuthUser? getCurrentUser() {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    return AuthUser(uid: user.uid, email: user.email);
  }
}
