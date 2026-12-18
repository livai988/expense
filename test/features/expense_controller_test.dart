import 'package:expense/features/expenses/data/providers/expense_providers.dart';
import 'package:expense/features/expenses/data/repositories/expense_repository.dart';
import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/presentation/providers/expense_controller.dart';
import 'package:expense/features/expenses/presentation/providers/expense_stream_provider.dart';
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
      'Reconnectez-vous pour créer une dépense.',
    );
  });

  test('delegates expense stream access to the repository', () async {
    final expense = _expense();
    final container = ProviderContainer(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(
          _FakeExpenseRepository(expenses: [expense]),
        ),
      ],
    );
    addTearDown(container.dispose);

    final stream = container
        .read(expenseControllerProvider.notifier)
        .watchExpenses();

    expect(await stream.first, [expense]);
  });

  test('expense stream provider exposes the controller stream', () async {
    final expense = _expense();
    final container = ProviderContainer(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(
          _FakeExpenseRepository(expenses: [expense]),
        ),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(expenseStreamProvider, (_, _) {});
    addTearDown(subscription.close);
    final expenses = await container.read(expenseStreamProvider.future);

    expect(expenses, [expense]);
  });
}

class _FakeExpenseRepository implements ExpenseRepository {
  _FakeExpenseRepository({this.error, this.expenses = const []});

  final Object? error;
  final List<Expense> expenses;
  Expense? updatedExpense;

  @override
  Stream<List<Expense>> watchExpenses() {
    if (error != null) return Stream.error(error!);
    return Stream.value(expenses);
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
