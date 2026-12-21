import 'dart:async';

import 'package:expense/features/expenses/data/providers/expense_providers.dart';
import 'package:expense/features/expenses/data/repositories/expense_repository.dart';
import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/presentation/providers/expense_pagination_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads initial page with limit 15 and sets hasMore', () async {
    final repository = _StreamingFakeExpenseRepository();
    final container = ProviderContainer(
      overrides: [expenseRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(
      expensePaginationControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    expect(repository.requestedLimits, [15]);

    final firstPage = List.generate(15, _expense);
    repository.emit(15, firstPage);

    final state = await container.read(
      expensePaginationControllerProvider.future,
    );
    expect(state.items, firstPage);
    expect(state.isLoading, isFalse);
    expect(state.hasMore, isTrue);
  });

  test('loadNextPage preserves items while loading and bumps limit', () async {
    final repository = _StreamingFakeExpenseRepository();
    final container = ProviderContainer(
      overrides: [expenseRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(
      expensePaginationControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    final firstPage = List.generate(15, _expense);
    repository.emit(15, firstPage);
    await container.read(expensePaginationControllerProvider.future);

    final notifier = container.read(
      expensePaginationControllerProvider.notifier,
    );
    notifier.loadNextPage();

    // Duplicate call while loading is ignored.
    notifier.loadNextPage();

    final loadingState = container
        .read(expensePaginationControllerProvider)
        .requireValue;
    expect(loadingState.items, firstPage);
    expect(loadingState.isLoading, isTrue);
    expect(loadingState.hasMore, isTrue);
    expect(repository.requestedLimits, [15, 30]);

    // Stale event from previous subscription must be ignored.
    repository.emit(15, List.generate(2, _expense));
    await pumpEventQueue();
    expect(
      container.read(expensePaginationControllerProvider).requireValue.isLoading,
      isTrue,
    );

    final secondPage = List.generate(20, _expense);
    repository.emit(30, secondPage);
    await pumpEventQueue();

    final loadedState = container
        .read(expensePaginationControllerProvider)
        .requireValue;
    expect(loadedState.items, secondPage);
    expect(loadedState.isLoading, isFalse);
    expect(loadedState.hasMore, isFalse);

    // Calling loadNextPage when hasMore is false does nothing.
    notifier.loadNextPage();
    expect(repository.requestedLimits, [15, 30]);
  });

  test('invalidation resets limit back to 15', () async {
    final repository = _StreamingFakeExpenseRepository();
    final container = ProviderContainer(
      overrides: [expenseRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(
      expensePaginationControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    repository.emit(15, List.generate(15, _expense));
    await container.read(expensePaginationControllerProvider.future);

    container.read(expensePaginationControllerProvider.notifier).loadNextPage();
    expect(repository.requestedLimits, [15, 30]);

    container.invalidate(expensePaginationControllerProvider);
    await pumpEventQueue();

    expect(repository.requestedLimits, [15, 30, 15]);
  });
}

Expense _expense(int index) {
  return Expense(
    id: 'expense-$index',
    userId: 'user-123',
    title: 'Dépense $index',
    amountMinorUnits: 1000 + index,
    category: ExpenseCategory.food,
    occurredAt: DateTime(2026, 12, 18),
    createdAt: DateTime(2026, 12, 18),
  );
}

class _StreamingFakeExpenseRepository implements ExpenseRepository {
  final List<int> requestedLimits = [];
  final Map<int, List<StreamController<List<Expense>>>> _controllers = {};

  @override
  Stream<List<Expense>> watchExpenses({required int limit}) {
    requestedLimits.add(limit);
    final controller = StreamController<List<Expense>>.broadcast();
    _controllers.putIfAbsent(limit, () => []).add(controller);
    return controller.stream;
  }

  void emit(int limit, List<Expense> items) {
    final list = _controllers[limit];
    if (list == null || list.isEmpty) {
      throw StateError('No stream registered for limit $limit');
    }
    list.last.add(items);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
