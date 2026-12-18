import 'dart:async';

import 'package:expense/app/router/app_router.dart';
import 'package:expense/app/router/auth_refresh_notifier.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  test('configures home, create, and profile StatefulShellRoute branches', () {
    final authEvents = StreamController<User?>.broadcast();
    final authState = AuthRefreshNotifier(
      authStateChanges: authEvents.stream,
      initialUser: null,
    );
    final router = createAppRouter(
      authState: authState,
      onSignOut: () async {},
    );
    addTearDown(() async {
      router.dispose();
      authState.dispose();
      await authEvents.close();
    });

    final shellRoute = router.configuration.routes
        .whereType<StatefulShellRoute>()
        .single;
    final paths = shellRoute.branches
        .map((branch) => branch.routes.whereType<GoRoute>().single.path)
        .toList();
    final profileRoute = shellRoute.branches[2].routes
        .whereType<GoRoute>()
        .single;
    final homeRoute = shellRoute.branches[0].routes.whereType<GoRoute>().single;

    expect(paths, ['/', '/create', '/profile']);
    expect(
      profileRoute.routes.whereType<GoRoute>().single.path,
      'update-password',
    );
    expect(
      homeRoute.routes.whereType<GoRoute>().single.path,
      'expenses/:expenseId/edit',
    );
  });
}
