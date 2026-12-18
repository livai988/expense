import 'dart:async';

import 'package:expense/features/expenses/data/providers/expense_providers.dart';
import 'package:expense/features/expenses/data/repositories/expense_repository.dart';
import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/presentation/pages/create_page.dart';
import 'package:expense/features/expenses/presentation/providers/expense_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('validates and creates an expense', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = _FakeExpenseRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(repository),
          expenseControllerProvider.overrideWith(ExpenseController.new),
        ],
        child: const MaterialApp(home: CreatePage()),
      ),
    );

    expect(find.text('Ajouter une dépense'), findsOneWidget);
    expect(find.text('Titre'), findsOneWidget);
    expect(find.text('Montant'), findsOneWidget);
    expect(find.text('Catégorie'), findsOneWidget);

    final submitButton = find.widgetWithText(FilledButton, 'Créer la dépense');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    expect(find.text('Saisissez un titre.'), findsOneWidget);
    expect(find.text('Saisissez un montant.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Courses');
    await tester.enterText(find.byType(TextFormField).at(1), '12,99');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(repository.createdExpenseTitle, 'Courses');
    expect(repository.createdAmountMinorUnits, 1299);
    expect(find.text('Dépense créée avec succès.'), findsOneWidget);
  });

  testWidgets('shows a full-screen loading state while creating', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final createCompleter = Completer<String>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(
            _DelayedExpenseRepository(createCompleter.future),
          ),
          expenseControllerProvider.overrideWith(ExpenseController.new),
        ],
        child: const MaterialApp(home: CreatePage()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Courses');
    await tester.enterText(find.byType(TextFormField).at(1), '12,99');
    final submitButton = find.widgetWithText(FilledButton, 'Créer la dépense');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Ajouter une dépense'), findsNothing);

    createCompleter.complete('expense-123');
    await tester.pumpAndSettle();
  });

  testWidgets('resets and shows a snackbar for consecutive creations', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(_FakeExpenseRepository()),
          expenseControllerProvider.overrideWith(ExpenseController.new),
        ],
        child: const MaterialApp(home: CreatePage()),
      ),
    );

    final submitButton = find.widgetWithText(FilledButton, 'Créer la dépense');
    await tester.enterText(find.byType(TextFormField).at(0), 'Courses');
    await tester.enterText(find.byType(TextFormField).at(1), '12,99');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Courses'), findsNothing);
    expect(find.text('12,99'), findsNothing);
    expect(find.text('Dépense créée avec succès.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.enterText(find.byType(TextFormField).at(0), 'Transport');
    await tester.enterText(find.byType(TextFormField).at(1), '5,00');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Transport'), findsNothing);
    expect(find.text('5,00'), findsNothing);
    expect(find.text('Dépense créée avec succès.'), findsOneWidget);
  });
}

class _FakeExpenseRepository implements ExpenseRepository {
  String? createdExpenseTitle;
  int? createdAmountMinorUnits;

  @override
  Future<String> createExpense({
    required String title,
    required int amountMinorUnits,
    required ExpenseCategory category,
    required DateTime occurredAt,
    String? notes,
  }) async {
    createdExpenseTitle = title;
    createdAmountMinorUnits = amountMinorUnits;
    return 'expense-123';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DelayedExpenseRepository implements ExpenseRepository {
  _DelayedExpenseRepository(this._result);

  final Future<String> _result;

  @override
  Future<String> createExpense({
    required String title,
    required int amountMinorUnits,
    required ExpenseCategory category,
    required DateTime occurredAt,
    String? notes,
  }) {
    return _result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
