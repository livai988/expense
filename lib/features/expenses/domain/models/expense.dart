import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense.freezed.dart';
part 'expense.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum ExpenseCategory {
  food,
  transportation,
  housing,
  utilities,
  health,
  shopping,
  entertainment,
  travel,
  education,
  subscriptions,
  other,
}

@freezed
abstract class Expense with _$Expense {
  const factory Expense({
    required String id,
    required String userId,
    required String title,
    required int amountMinorUnits,
    @Default('EUR') String currencyCode,
    required ExpenseCategory category,
    required DateTime occurredAt,
    String? notes,
    required DateTime createdAt,
  }) = _Expense;

  factory Expense.fromJson(Map<String, dynamic> json) =>
      _$ExpenseFromJson(json);
}
