import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/expense.dart';

class ExpenseRepository {
  ExpenseRepository({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  }) : this._(firebaseAuth, firestore);

  ExpenseRepository._(this._firebaseAuth, this._firestore);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _expenses =>
      _firestore.collection('expenses');

  Stream<List<Expense>> watchExpenses({required int limit}) {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return Stream<List<Expense>>.error(
        FirebaseAuthException(code: 'user-not-found'),
      );
    }

    return _expenses
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          final expenses = snapshot.docs
              .map((document) => _fromFirestore(document))
              .toList();

          return expenses;
        });
  }

  Future<String> createExpense({
    required String title,
    required int amountMinorUnits,
    required ExpenseCategory category,
    required DateTime occurredAt,
    String? notes,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }

    final document = _expenses.doc();
    await document.set({
      'userId': user.uid,
      'title': title.trim(),
      'amountMinorUnits': amountMinorUnits,
      'currencyCode': 'EUR',
      'category': category.name,
      'occurredAt': Timestamp.fromDate(occurredAt),
      'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });
    return document.id;
  }

  Future<void> updateExpense(Expense expense) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    if (expense.userId != user.uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }

    await _expenses.doc(expense.id).update({
      'title': expense.title.trim(),
      'amountMinorUnits': expense.amountMinorUnits,
      'currencyCode': expense.currencyCode,
      'category': expense.category.name,
      'occurredAt': Timestamp.fromDate(expense.occurredAt),
      'notes': expense.notes?.trim().isEmpty == true
          ? null
          : expense.notes?.trim(),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteExpense(Expense expense) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    if (expense.userId != user.uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }

    await _expenses.doc(expense.id).delete();
  }

  Expense _fromFirestore(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    final categoryName = data['category'] as String?;
    if (categoryName == null) {
      throw const FormatException('La dépense ne contient pas de catégorie.');
    }

    final createdAt = _asDateTime(data['createdAt']);
    final occurredAt = _asDateTime(data['occurredAt']);
    if (createdAt == null || occurredAt == null) {
      throw const FormatException(
        'La dépense ne contient pas une date valide.',
      );
    }

    return Expense(
      id: document.id,
      userId: data['userId'] as String,
      title: data['title'] as String,
      amountMinorUnits: data['amountMinorUnits'] as int,
      currencyCode: data['currencyCode'] as String? ?? 'EUR',
      category: ExpenseCategory.values.byName(categoryName),
      occurredAt: occurredAt,
      notes: data['notes'] as String?,
      createdAt: createdAt,
    );
  }

  DateTime? _asDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
