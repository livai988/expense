import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/presentation/providers/expense_stream_provider.dart';
import 'package:expense/features/home/presentation/pages/home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows expenses from the expense stream provider', (
    tester,
  ) async {
    final expense = Expense(
      id: 'expense-123',
      userId: 'user-123',
      title: 'Courses',
      amountMinorUnits: 1299,
      category: ExpenseCategory.food,
      occurredAt: DateTime(2026, 12, 18),
      createdAt: DateTime(2026, 12, 18),
    );

    Expense? editedExpense;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseStreamProvider.overrideWith((ref) => Stream.value([expense])),
        ],
        child: MaterialApp(
          home: HomePage(
            user: _FakeUser(),
            onSignOut: () async {},
            onEditExpense: (expense) => editedExpense = expense,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('12,99 €'), findsOneWidget);
    expect(find.textContaining('Alimentation'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pump();

    expect(editedExpense, expense);
  });
}

class _FakeUser implements User {
  @override
  bool get isAnonymous => false;

  @override
  String? get displayName => 'Amina';

  @override
  String? get email => 'amina@example.com';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
