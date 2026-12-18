import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/profile_providers.dart';

part 'profile_controller.g.dart';

enum ProfileControllerStatus { idle, passwordUpdated }

@immutable
class ProfileControllerState {
  const ProfileControllerState({this.status = ProfileControllerStatus.idle});

  final ProfileControllerStatus status;
}

@immutable
class ProfileFailure implements Exception {
  const ProfileFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

@Riverpod(keepAlive: true)
class ProfileController extends _$ProfileController {
  @override
  FutureOr<ProfileControllerState> build() => const ProfileControllerState();

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<ProfileControllerState>(() async {
      try {
        await ref
            .read(profileRepositoryProvider)
            .updatePassword(
              currentPassword: currentPassword,
              newPassword: newPassword,
            );
        return const ProfileControllerState(
          status: ProfileControllerStatus.passwordUpdated,
        );
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(_toFailure(error), stackTrace);
      }
    });
  }

  ProfileFailure _toFailure(Object error) {
    if (error is FirebaseAuthException) {
      return ProfileFailure(_firebaseMessage(error));
    }
    return const ProfileFailure(
      'Impossible de modifier le mot de passe. Réessayez.',
    );
  }

  String _firebaseMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'wrong-password' ||
      'invalid-credential' => 'Le mot de passe actuel est incorrect.',
      'requires-recent-login' =>
        'Reconnectez-vous puis réessayez de modifier le mot de passe.',
      'weak-password' =>
        'Le nouveau mot de passe doit contenir au moins 6 caractères.',
      'operation-not-allowed' =>
        'Ce compte ne prend pas en charge le mot de passe.',
      'user-not-found' => 'Utilisateur introuvable.',
      'network-request-failed' => 'Vérifiez votre connexion puis réessayez.',
      _ => error.message ?? 'Impossible de modifier le mot de passe.',
    };
  }
}
