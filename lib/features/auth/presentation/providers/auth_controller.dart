import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/auth_providers.dart';
import '../../../profile/data/providers/profile_providers.dart';

part 'auth_controller.g.dart';

enum AuthControllerStatus { idle, passwordResetSent }

@immutable
class AuthControllerState {
  const AuthControllerState({this.status = AuthControllerStatus.idle});

  final AuthControllerStatus status;
}

@immutable
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  FutureOr<AuthControllerState> build() => const AuthControllerState();

  Future<void> createAccount({
    required String email,
    required String password,
  }) {
    return _run(() async {
      await ref
          .read(authRepositoryProvider)
          .createAccount(email: email, password: password);
      await _upsertCurrentUser();
    });
  }

  Future<void> signIn({required String email, required String password}) {
    return _run(() async {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password);
      await _upsertCurrentUser();
    });
  }

  Future<void> signInAnonymously() {
    return _run(() async {
      await ref.read(authRepositoryProvider).signInAnonymously();
      await _upsertCurrentUser();
    });
  }

  Future<void> signInWithGoogle() {
    return _run(() async {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      await _upsertCurrentUser();
    });
  }

  Future<void> resetPassword(String email) {
    return _run(
      () => ref.read(authRepositoryProvider).sendPasswordResetEmail(email),
      status: AuthControllerStatus.passwordResetSent,
    );
  }

  Future<void> signOut() {
    return _run(() => ref.read(authRepositoryProvider).signOut());
  }

  Future<void> _upsertCurrentUser() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    await ref.read(profileRepositoryProvider).upsertUser(user);
  }

  Future<void> _run(
    Future<void> Function() action, {
    AuthControllerStatus status = AuthControllerStatus.idle,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<AuthControllerState>(() async {
      try {
        await action();
        return AuthControllerState(status: status);
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(_toFailure(error), stackTrace);
      }
    });
  }

  AuthFailure _toFailure(Object error) {
    if (error is FirebaseAuthException) {
      return AuthFailure(_firebaseMessage(error));
    }

    if (error is GoogleSignInException) {
      return AuthFailure(_googleMessage(error));
    }

    return const AuthFailure('Une erreur inattendue est survenue. Réessayez.');
  }

  String _firebaseMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'Adresse e-mail invalide.',
      'user-disabled' => 'Ce compte a été désactivé.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'E-mail ou mot de passe incorrect.',
      'email-already-in-use' =>
        'Un compte existe déjà avec cette adresse e-mail.',
      'weak-password' => 'Le mot de passe doit contenir au moins 6 caractères.',
      'operation-not-allowed' =>
        'Cette méthode de connexion n’est pas activée.',
      _ => error.message ?? 'Une erreur d’authentification est survenue.',
    };
  }

  String _googleMessage(GoogleSignInException error) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled => 'Connexion Google annulée.',
      GoogleSignInExceptionCode.interrupted =>
        'La connexion Google a été interrompue. Réessayez.',
      GoogleSignInExceptionCode.uiUnavailable =>
        'La fenêtre Google ne peut pas être ouverte sur cet appareil.',
      _ => error.description ?? 'Erreur Google Sign-In (${error.code.name}).',
    };
  }
}
