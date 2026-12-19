import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/expense_providers.dart';
import '../../domain/models/expense.dart';

part 'expense_controller.g.dart';

enum ExpenseControllerStatus { idle, created, updated, deleted }

@immutable
class ExpenseControllerState {
  const ExpenseControllerState({
    this.status = ExpenseControllerStatus.idle,
    this.creationCount = 0,
    this.updateCount = 0,
    this.deletionCount = 0,
  });

  final ExpenseControllerStatus status;
  final int creationCount;
  final int updateCount;
  final int deletionCount;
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
  int _deletionCount = 0;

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

  Future<void> deleteExpense(Expense expense) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<ExpenseControllerState>(() async {
      try {
        await ref.read(expenseRepositoryProvider).deleteExpense(expense);
        _deletionCount++;
        return ExpenseControllerState(
          status: ExpenseControllerStatus.deleted,
          deletionCount: _deletionCount,
        );
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(
          _toFailure(error, isDelete: true),
          stackTrace,
        );
      }
    });
  }

  ExpenseFailure _toFailure(
    Object error, {
    bool isUpdate = false,
    bool isDelete = false,
  }) {
    if (error is FirebaseAuthException) {
      return ExpenseFailure(
        _authMessage(error, isUpdate: isUpdate, isDelete: isDelete),
      );
    }
    if (error is FirebaseException) {
      return ExpenseFailure(
        _firestoreMessage(error, isUpdate: isUpdate, isDelete: isDelete),
      );
    }
    return ExpenseFailure(
      isUpdate
          ? 'Impossible de modifier la dépense. Réessayez.'
          : isDelete
          ? 'Impossible de supprimer la dépense. Réessayez.'
          : 'Impossible de créer la dépense. Réessayez.',
    );
  }

  String _authMessage(
    FirebaseAuthException error, {
    required bool isUpdate,
    required bool isDelete,
  }) {
    return switch (error.code) {
      'user-not-found' => switch ((isUpdate, isDelete)) {
        (true, _) => 'Vous devez être connecté pour modifier une dépense.',
        (_, true) => 'Vous devez être connecté pour supprimer une dépense.',
        _ => 'Vous devez être connecté pour créer une dépense.',
      },
      _ => switch ((isUpdate, isDelete)) {
        (true, _) => 'Impossible de modifier la dépense. Réessayez.',
        (_, true) => 'Impossible de supprimer la dépense. Réessayez.',
        _ => 'Impossible de créer la dépense. Réessayez.',
      },
    };
  }

  String _firestoreMessage(
    FirebaseException error, {
    required bool isUpdate,
    required bool isDelete,
  }) {
    return switch (error.code) {
      'permission-denied' => switch ((isUpdate, isDelete)) {
        (true, _) =>
          'Vous n\'avez pas la permission de modifier cette dépense.',
        (_, true) =>
          'Vous n\'avez pas la permission de supprimer cette dépense.',
        _ => 'Vous n\'avez pas la permission de créer une dépense.',
      },
      'unavailable' => 'Firestore est temporairement indisponible. Réessayez.',
      'deadline-exceeded' => switch ((isUpdate, isDelete)) {
        (true, _) => 'La modification a pris trop de temps. Réessayez.',
        (_, true) => 'La suppression a pris trop de temps. Réessayez.',
        _ => 'La création a pris trop de temps. Réessayez.',
      },
      _ =>
        error.message ??
            (isUpdate
                ? 'Impossible de modifier la dépense. Réessayez.'
                : isDelete
                ? 'Impossible de supprimer la dépense. Réessayez.'
                : 'Impossible de créer la dépense. Réessayez.'),
    };
  }
}
