import 'package:expense/features/profile/presentation/profile_page.dart';
import 'package:expense/features/profile/presentation/profile_view_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows profile information and settings', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProfilePage(
          profile: ProfileViewData(
            displayName: 'Amina Diallo',
            email: 'amina@example.com',
            isAnonymous: false,
            memberSince: DateTime(2026, 12, 17),
          ),
          onSignOut: () async {},
          onChangePassword: (_, _) async {},
          onLanguageChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Amina Diallo'), findsOneWidget);
    expect(find.text('amina@example.com'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le mot de passe'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);

    await tester.tap(find.text('Modifier le mot de passe'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le mot de passe'), findsWidgets);
    expect(find.text('Mot de passe actuel'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('shows loading when profile data is unavailable', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProfilePage(
          profile: null,
          onSignOut: () async {},
          onChangePassword: (_, _) async {},
          onLanguageChanged: (_) {},
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
