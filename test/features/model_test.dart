import 'package:expense/features/auth/domain/models/app_user.dart';
import 'package:expense/features/expenses/domain/models/expense.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppUser', () {
    test('serializes and restores an anonymous user', () {
      final user = AppUser(
        uid: 'user-123',
        isAnonymous: true,
        createdAt: DateTime.utc(2026, 12, 17),
      );

      final restored = AppUser.fromJson(user.toJson());

      expect(restored, user);
      expect(restored.currencyCode, 'EUR');
      expect(restored.isAnonymous, isTrue);
    });
  });

  group('Expense', () {
    test('serializes categories and preserves exact minor units', () {
      final expense = Expense(
        id: 'expense-123',
        userId: 'user-123',
        title: 'Courses',
        amountMinorUnits: 1299,
        category: ExpenseCategory.food,
        occurredAt: DateTime.utc(2026, 12, 16),
        createdAt: DateTime.utc(2026, 12, 16),
      );

      final json = expense.toJson();
      final restored = Expense.fromJson(json);

      expect(json['category'], 'food');
      expect(restored, expense);
      expect(restored.amountMinorUnits, 1299);
      expect(restored.currencyCode, 'EUR');
    });
  });
}
