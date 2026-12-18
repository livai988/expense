import 'package:expense/features/expenses/data/providers/expense_providers.dart';
import 'package:expense/features/expenses/data/repositories/expense_repository.dart';
import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/presentation/pages/update_expense_page.dart';
import 'package:expense/features/expenses/presentation/providers/expense_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('updates a pre-filled expense and returns', (tester) async {
    final repository = _FakeExpenseRepository();
    final expense = Expense(
      id: 'expense-123',
      userId: 'user-123',
      title: 'Courses',
      amountMinorUnits: 1299,
      category: ExpenseCategory.food,
      occurredAt: DateTime(2026, 12, 18),
      notes: 'Ancienne note',
      createdAt: DateTime(2026, 12, 18),
    );
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('Accueil')),
        ),
        GoRoute(
          path: '/edit',
          builder: (_, _) => UpdateExpensePage(expense: expense),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(repository),
          expenseControllerProvider.overrideWith(ExpenseController.new),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/edit');
    await tester.pumpAndSettle();

    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('Ancienne note'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Note'),
      'Nouvelle note',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, 'Enregistrer les modifications'),
    );
    await tester.pumpAndSettle();

    expect(repository.updatedExpense?.notes, 'Nouvelle note');
    expect(find.text('Accueil'), findsOneWidget);
  });
}

class _FakeExpenseRepository implements ExpenseRepository {
  Expense? updatedExpense;

  @override
  Future<void> updateExpense(Expense expense) async {
    updatedExpense = expense;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
