import 'dart:async';

import 'package:expense/features/expenses/data/providers/expense_providers.dart';
import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:expense/features/expenses/domain/models/pagination_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expense_pagination_controller.g.dart';

@Riverpod(keepAlive: true)
class ExpensePaginationController extends _$ExpensePaginationController {
  static const int _pageLimit = 15;

  int _currentLimit = _pageLimit;
  StreamSubscription<List<Expense>>? _subscription;
  int _generation = 0;

  @override
  Future<PaginationState<Expense>> build() {
    _currentLimit = _pageLimit;
    _generation++;
    final currentGeneration = _generation;
    final completer = Completer<PaginationState<Expense>>();

    ref.onDispose(() {
      _generation++;
      _subscription?.cancel();
      _subscription = null;
    });

    _subscribe(
      limit: _currentLimit,
      generation: currentGeneration,
      completer: completer,
    );

    return completer.future;
  }

  void loadNextPage() {
    final currentState = state.asData?.value;
    if (currentState == null ||
        currentState.isLoading ||
        !currentState.hasMore) {
      return;
    }

    _currentLimit += _pageLimit;
    _generation++;
    final currentGeneration = _generation;

    state = AsyncData(currentState.copyWith(isLoading: true));
    _subscribe(limit: _currentLimit, generation: currentGeneration);
  }

  void _subscribe({
    required int limit,
    required int generation,
    Completer<PaginationState<Expense>>? completer,
  }) {
    _subscription?.cancel();
    _subscription = ref
        .read(expenseRepositoryProvider)
        .watchExpenses(limit: limit)
        .listen(
          (expenses) {
            if (generation != _generation) return;

            final nextState = PaginationState<Expense>(
              items: expenses,
              isLoading: false,
              hasMore: expenses.length >= limit,
            );

            if (completer != null && !completer.isCompleted) {
              completer.complete(nextState);
            } else {
              state = AsyncData(nextState);
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (generation != _generation) return;

            if (completer != null && !completer.isCompleted) {
              completer.completeError(error, stackTrace);
            } else {
              state = AsyncError(error, stackTrace);
            }
          },
        );
  }
}
