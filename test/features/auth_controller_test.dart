import 'package:expense/features/auth/data/providers/auth_providers.dart';
import 'package:expense/features/auth/data/repositories/auth_repository.dart';
import 'package:expense/features/auth/presentation/providers/auth_controller.dart';
import 'package:expense/features/profile/data/providers/profile_providers.dart';
import 'package:expense/features/profile/data/repositories/profile_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps Firebase auth failures to a user-facing AuthFailure', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(authControllerProvider.notifier);
    await controller.signIn(email: 'user@example.com', password: 'bad');

    final state = container.read(authControllerProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<AuthFailure>());
    expect(
      (state.error as AuthFailure).message,
      'E-mail ou mot de passe incorrect.',
    );
  });

  test('sets password reset status after a successful reset', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(authControllerProvider.notifier);
    await controller.resetPassword('user@example.com');

    final state = container.read(authControllerProvider);
    expect(state.hasValue, isTrue);
    expect(state.value?.status, AuthControllerStatus.passwordResetSent);
  });

  test('creates or updates the Firestore profile after sign-in', () async {
    final profileRepository = _RecordingProfileRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_SuccessfulAuthRepository()),
        profileRepositoryProvider.overrideWithValue(profileRepository),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .signIn(email: 'user@example.com', password: 'password');

    expect(profileRepository.upsertedUserId, 'user-123');
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    throw FirebaseAuthException(code: 'invalid-credential');
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SuccessfulAuthRepository implements AuthRepository {
  @override
  User? get currentUser => _FakeUser();

  @override
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return _FakeUserCredential();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingProfileRepository implements ProfileRepository {
  String? upsertedUserId;

  @override
  Future<void> upsertUser(User user) async {
    upsertedUserId = user.uid;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  @override
  String get uid => 'user-123';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserCredential implements UserCredential {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
