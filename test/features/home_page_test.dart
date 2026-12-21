import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/domain/models/pagination_state.dart';
import 'package:expense/features/expenses/presentation/providers/expense_pagination_controller.dart';
import 'package:expense/features/home/presentation/pages/home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows expenses from the pagination controller', (tester) async {
    final expense = _expense(0);
    final fakeController = _FakeExpensePaginationController(
      PaginationState<Expense>(
        items: [expense],
        isLoading: false,
        hasMore: false,
      ),
    );

    Expense? editedExpense;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expensePaginationControllerProvider.overrideWith(
            () => fakeController,
          ),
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

    expect(find.text('Dépense 0'), findsOneWidget);
    expect(find.text('12,99 €'), findsOneWidget);
    expect(find.textContaining('Alimentation'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pump();

    expect(editedExpense, expense);
  });

  testWidgets('loads next page when scrolling near bottom', (tester) async {
    final expenses = List.generate(15, _expense);
    final fakeController = _FakeExpensePaginationController(
      PaginationState<Expense>(
        items: expenses,
        isLoading: false,
        hasMore: true,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expensePaginationControllerProvider.overrideWith(
            () => fakeController,
          ),
        ],
        child: MaterialApp(
          home: HomePage(
            user: _FakeUser(),
            onSignOut: () async {},
            onEditExpense: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fakeController.loadNextPageCalls, 0);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pump();

    expect(fakeController.loadNextPageCalls, greaterThanOrEqualTo(1));
  });

  testWidgets('shows bottom spinner while loading next page', (tester) async {
    final expenses = List.generate(15, _expense);
    final fakeController = _FakeExpensePaginationController(
      PaginationState<Expense>(
        items: expenses,
        isLoading: true,
        hasMore: true,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expensePaginationControllerProvider.overrideWith(
            () => fakeController,
          ),
        ],
        child: MaterialApp(
          home: HomePage(
            user: _FakeUser(),
            onSignOut: () async {},
            onEditExpense: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

Expense _expense(int index) {
  return Expense(
    id: 'expense-$index',
    userId: 'user-123',
    title: 'Dépense $index',
    amountMinorUnits: 1299,
    category: ExpenseCategory.food,
    occurredAt: DateTime(2026, 12, 18),
    createdAt: DateTime(2026, 12, 18),
  );
}

class _FakeExpensePaginationController extends ExpensePaginationController {
  _FakeExpensePaginationController(this._initialState);

  final PaginationState<Expense> _initialState;
  int loadNextPageCalls = 0;

  @override
  Future<PaginationState<Expense>> build() async => _initialState;

  @override
  void loadNextPage() {
    loadNextPageCalls++;
  }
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
