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
      'createdAt': FieldValue.serverTimestamp(),
    });
    return document.id;
  }
}
