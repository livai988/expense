import 'package:expense/features/profile/data/providers/profile_providers.dart';
import 'package:expense/features/profile/data/repositories/profile_repository.dart';
import 'package:expense/features/profile/presentation/providers/profile_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps Firebase password errors to ProfileFailure', () async {
    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(_FakeProfileRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(profileControllerProvider.notifier)
        .updatePassword(currentPassword: 'wrong', newPassword: 'new-password');

    final state = container.read(profileControllerProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ProfileFailure>());
    expect(
      (state.error as ProfileFailure).message,
      'Le mot de passe actuel est incorrect.',
    );
  });
}

class _FakeProfileRepository implements ProfileRepository {
  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    throw FirebaseAuthException(code: 'invalid-credential');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
