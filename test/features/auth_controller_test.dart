import 'package:expense/features/auth/data/auth_providers.dart';
import 'package:expense/features/auth/data/auth_repository.dart';
import 'package:expense/features/auth/presentation/auth_controller.dart';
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
