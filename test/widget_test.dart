import 'package:expense/features/auth/data/auth_repository.dart';
import 'package:expense/features/auth/presentation/auth_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AuthPage displays email, password and social options', (
    tester,
  ) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'test-api-key',
        appId: 'test-app-id',
        messagingSenderId: 'test-sender',
        projectId: 'test-project',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: AuthPage(authRepository: AuthRepository())),
    );

    expect(find.text('Bienvenue'), findsOneWidget);
    expect(find.text('Adresse e-mail'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(find.text('Continuer anonymement'), findsOneWidget);
  });
}
