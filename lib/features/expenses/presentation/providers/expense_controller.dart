import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/expense_providers.dart';
import '../../domain/models/expense.dart';

part 'expense_controller.g.dart';

enum ExpenseControllerStatus { idle, created, updated }

@immutable
class ExpenseControllerState {
  const ExpenseControllerState({
    this.status = ExpenseControllerStatus.idle,
    this.creationCount = 0,
    this.updateCount = 0,
  });

  final ExpenseControllerStatus status;
  final int creationCount;
  final int updateCount;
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
  int _creationCount = 0;
  int _updateCount = 0;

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
        _creationCount++;
        return ExpenseControllerState(
          status: ExpenseControllerStatus.created,
          creationCount: _creationCount,
        );
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(_toFailure(error), stackTrace);
      }
    });
  }

  Future<void> updateExpense(Expense expense) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<ExpenseControllerState>(() async {
      try {
        await ref.read(expenseRepositoryProvider).updateExpense(expense);
        _updateCount++;
        return ExpenseControllerState(
          status: ExpenseControllerStatus.updated,
          updateCount: _updateCount,
        );
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(
          _toFailure(error, isUpdate: true),
          stackTrace,
        );
      }
    });
  }

  ExpenseFailure _toFailure(Object error, {bool isUpdate = false}) {
    if (error is FirebaseAuthException) {
      return ExpenseFailure(_authMessage(error, isUpdate: isUpdate));
    }
    if (error is FirebaseException) {
      return ExpenseFailure(_firestoreMessage(error, isUpdate: isUpdate));
    }
    return ExpenseFailure(
      isUpdate
          ? 'Impossible de modifier la dépense. Réessayez.'
          : 'Impossible de créer la dépense. Réessayez.',
    );
  }

  String _authMessage(FirebaseAuthException error, {required bool isUpdate}) {
    return switch (error.code) {
      'user-not-found' =>
        isUpdate
            ? 'Reconnectez-vous pour modifier une dépense.'
            : 'Reconnectez-vous pour créer une dépense.',
      _ =>
        isUpdate
            ? 'Vous devez être connecté pour modifier une dépense.'
            : 'Vous devez être connecté pour créer une dépense.',
    };
  }

  String _firestoreMessage(FirebaseException error, {required bool isUpdate}) {
    return switch (error.code) {
      'permission-denied' =>
        isUpdate
            ? 'Vous n’avez pas la permission de modifier cette dépense.'
            : 'Vous n’avez pas la permission de créer cette dépense.',
      'unavailable' => 'Firestore est temporairement indisponible. Réessayez.',
      'deadline-exceeded' =>
        isUpdate
            ? 'La modification a pris trop de temps. Réessayez.'
            : 'La création a pris trop de temps. Réessayez.',
      _ =>
        error.message ??
            (isUpdate
                ? 'Impossible de modifier la dépense.'
                : 'Impossible de créer la dépense.'),
    };
  }
}
