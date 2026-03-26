// lib\features\auth\bloc\auth_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_auth_app/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_auth_app/features/auth/domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  // Depend on the repository abstraction to preserve clean boundaries.
  final IAuthRepository _authRepository;

  AuthCubit({required IAuthRepository authRepository})
    : _authRepository = authRepository,
      super(AuthUnauthenticated());

  Future<void> login(String email, String password) async {
    // Tell the UI to show loading while the async request is in progress.
    emit(AuthLoading());

    try {
      final user = await _authRepository.signIn(
        email: email,
        password: password,
      );
      emit(
        AuthAuthenticated(
          userId: user.uid,
          userEmail: user.email ?? email.trim(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      // Firebase exceptions are converted into an app-level error state.
      emit(AuthError(e.message ?? "Login failed. Please try again."));
    } catch (_) {
      emit(AuthError("Login failed. Please try again."));
    }
  }

  Future<void> register(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.register(
        email: email,
        password: password,
      );
      emit(
        AuthAuthenticated(
          userId: user.uid,
          userEmail: user.email ?? email.trim(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      emit(AuthError(e.message ?? "Registration failed. Please try again."));
    } catch (_) {
      emit(AuthError("Registration failed. Please try again."));
    }
  }

  AuthUser? get currentUser => _authRepository.getCurrentUser();

  Future<void> logout() async {
    await _authRepository.signOut();
    emit(AuthUnauthenticated());
  }
}
