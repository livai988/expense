import 'package:expense/features/auth/domain/models/app_user.dart';
import 'package:expense/features/profile/data/providers/profile_providers.dart';
import 'package:expense/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows profile information and settings', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStreamProvider.overrideWith(
            (ref, uid) => Stream.value(
              AppUser(
                uid: uid,
                displayName: 'Amina Diallo',
                email: 'amina@example.com',
                createdAt: DateTime(2026, 12, 17),
              ),
            ),
          ),
        ],
        child: MaterialApp(
          home: ProfilePage(
            uid: 'user-123',
            onSignOut: () async {},
            onLanguageChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amina Diallo'), findsOneWidget);
    expect(find.text('amina@example.com'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le mot de passe'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('shows empty state when profile data is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStreamProvider.overrideWith((ref, uid) => Stream.value(null)),
        ],
        child: MaterialApp(
          home: ProfilePage(
            uid: 'user-123',
            onSignOut: () async {},
            onLanguageChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profil introuvable.'), findsOneWidget);
  });
}
