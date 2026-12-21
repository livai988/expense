import 'package:expense/features/expenses/data/providers/expense_providers.dart';
import 'package:expense/features/expenses/data/repositories/expense_repository.dart';
import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/presentation/providers/expense_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates an expense and exposes the created status', () async {
    final container = ProviderContainer(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(_FakeExpenseRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(expenseControllerProvider.notifier)
        .createExpense(
          title: 'Courses',
          amountMinorUnits: 1299,
          category: ExpenseCategory.food,
          occurredAt: DateTime(2026, 12, 18),
        );

    final state = container.read(expenseControllerProvider);
    expect(state.hasValue, isTrue);
    expect(state.value?.status, ExpenseControllerStatus.created);
  });

  test('increments creation count for consecutive creations', () async {
    final container = ProviderContainer(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(_FakeExpenseRepository()),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(expenseControllerProvider.notifier);
    await controller.createExpense(
      title: 'Courses',
      amountMinorUnits: 1299,
      category: ExpenseCategory.food,
      occurredAt: DateTime(2026, 12, 18),
    );
    final firstCount = container
        .read(expenseControllerProvider)
        .value
        ?.creationCount;

    await controller.createExpense(
      title: 'Transport',
      amountMinorUnits: 500,
      category: ExpenseCategory.transportation,
      occurredAt: DateTime(2026, 12, 18),
    );
    final secondCount = container
        .read(expenseControllerProvider)
        .value
        ?.creationCount;

    expect(firstCount, 1);
    expect(secondCount, 2);
  });

  test('updates an expense and increments update count', () async {
    final repository = _FakeExpenseRepository();
    final container = ProviderContainer(
      overrides: [expenseRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container
        .read(expenseControllerProvider.notifier)
        .updateExpense(_expense());

    final state = container.read(expenseControllerProvider);
    expect(repository.updatedExpense?.id, 'expense-123');
    expect(state.hasValue, isTrue);
    expect(state.value?.status, ExpenseControllerStatus.updated);
    expect(state.value?.updateCount, 1);
  });

  test('maps an unauthenticated user to ExpenseFailure', () async {
    final container = ProviderContainer(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(
          _FakeExpenseRepository(
            error: FirebaseAuthException(code: 'user-not-found'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(expenseControllerProvider.notifier)
        .createExpense(
          title: 'Courses',
          amountMinorUnits: 1299,
          category: ExpenseCategory.food,
          occurredAt: DateTime(2026, 12, 18),
        );

    final state = container.read(expenseControllerProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ExpenseFailure>());
    expect(
      (state.error as ExpenseFailure).message,
      'Vous devez être connecté pour créer une dépense.',
    );
  });
}

class _FakeExpenseRepository implements ExpenseRepository {
  _FakeExpenseRepository({this.error});

  final Object? error;
  Expense? updatedExpense;

  @override
  Stream<List<Expense>> watchExpenses({required int limit}) {
    if (error != null) return Stream.error(error!);
    return Stream.value(const []);
  }

  @override
  Future<String> createExpense({
    required String title,
    required int amountMinorUnits,
    required ExpenseCategory category,
    required DateTime occurredAt,
    String? notes,
  }) async {
    if (error != null) throw error!;
    return 'expense-123';
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    if (error != null) throw error!;
    updatedExpense = expense;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Expense _expense() {
  return Expense(
    id: 'expense-123',
    userId: 'user-123',
    title: 'Courses',
    amountMinorUnits: 1299,
    category: ExpenseCategory.food,
    occurredAt: DateTime(2026, 12, 18),
    createdAt: DateTime(2026, 12, 18),
  );
}
