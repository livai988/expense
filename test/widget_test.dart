import 'package:expense/features/auth/presentation/pages/auth_page.dart';
import 'package:expense/features/auth/presentation/providers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AuthPage displays email, password and social options', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authControllerProvider.overrideWith(AuthController.new)],
        child: const MaterialApp(home: AuthPage()),
      ),
    );

    expect(find.text('Bienvenue'), findsOneWidget);
    expect(find.text('Adresse e-mail'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(find.text('Continuer anonymement'), findsOneWidget);
  });
}
