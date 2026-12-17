import 'dart:async';

import 'package:expense/app/router/auth_refresh_notifier.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolves auth state from the first stream event', () async {
    final authEvents = StreamController<User?>.broadcast();
    final authState = AuthRefreshNotifier(
      authStateChanges: authEvents.stream,
      initialUser: null,
    );
    addTearDown(() async {
      authState.dispose();
      await authEvents.close();
    });

    expect(authState.isResolved, isFalse);

    final resolved = Completer<void>();
    authState.addListener(() {
      if (authState.isResolved && !resolved.isCompleted) {
        resolved.complete();
      }
    });
    authEvents.add(null);
    await resolved.future.timeout(const Duration(seconds: 1));

    expect(authState.isResolved, isTrue);
    expect(authState.user, isNull);
    expect(authState.error, isNull);
  });
}
