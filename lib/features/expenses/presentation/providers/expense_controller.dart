import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/expense_providers.dart';
import '../../domain/models/expense.dart';

part 'expense_controller.g.dart';

enum ExpenseControllerStatus { idle, created }

@immutable
class ExpenseControllerState {
  const ExpenseControllerState({this.status = ExpenseControllerStatus.idle});

  final ExpenseControllerStatus status;
}

@immutable
class ExpenseFailure implements Exception {
  const ExpenseFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

@Riverpod(keepAlive: true)
class ExpenseController extends _$ExpenseController {
  @override
  FutureOr<ExpenseControllerState> build() => const ExpenseControllerState();

  Stream<List<Expense>> watchExpenses() {
    return ref.read(expenseRepositoryProvider).watchExpenses();
  }

  Future<void> createExpense({
    required String title,
    required int amountMinorUnits,
    required ExpenseCategory category,
    required DateTime occurredAt,
    String? notes,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<ExpenseControllerState>(() async {
      try {
        await ref
            .read(expenseRepositoryProvider)
            .createExpense(
              title: title,
              amountMinorUnits: amountMinorUnits,
              category: category,
              occurredAt: occurredAt,
              notes: notes,
            );
        return const ExpenseControllerState(
          status: ExpenseControllerStatus.created,
        );
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(_toFailure(error), stackTrace);
      }
    });
  }

  ExpenseFailure _toFailure(Object error) {
    if (error is FirebaseAuthException) {
      return ExpenseFailure(_authMessage(error));
    }
    if (error is FirebaseException) {
      return ExpenseFailure(_firestoreMessage(error));
    }
    return const ExpenseFailure('Impossible de créer la dépense. Réessayez.');
  }

  String _authMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'user-not-found' => 'Reconnectez-vous pour créer une dépense.',
      _ => 'Vous devez être connecté pour créer une dépense.',
    };
  }

  String _firestoreMessage(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' =>
        'Vous n’avez pas la permission de créer cette dépense.',
      'unavailable' => 'Firestore est temporairement indisponible. Réessayez.',
      'deadline-exceeded' => 'La création a pris trop de temps. Réessayez.',
      _ => error.message ?? 'Impossible de créer la dépense.',
    };
  }
}
