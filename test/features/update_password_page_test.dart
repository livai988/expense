import 'package:expense/features/profile/presentation/providers/profile_controller.dart';
import 'package:expense/features/profile/presentation/pages/update_password_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('validates update password fields', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileControllerProvider.overrideWith(ProfileController.new),
        ],
        child: const MaterialApp(home: UpdatePasswordPage()),
      ),
    );

    expect(find.text('Modifier le mot de passe'), findsWidgets);
    expect(find.text('Mot de passe actuel'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, 'Modifier le mot de passe'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saisissez votre mot de passe actuel.'), findsOneWidget);
    expect(find.text('Saisissez un nouveau mot de passe.'), findsOneWidget);
  });
}
