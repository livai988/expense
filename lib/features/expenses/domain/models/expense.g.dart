// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Expense _$ExpenseFromJson(Map<String, dynamic> json) => _Expense(
  id: json['id'] as String,
  userId: json['userId'] as String,
  title: json['title'] as String,
  amountMinorUnits: (json['amountMinorUnits'] as num).toInt(),
  currencyCode: json['currencyCode'] as String? ?? 'EUR',
  category: $enumDecode(_$ExpenseCategoryEnumMap, json['category']),
  occurredAt: DateTime.parse(json['occurredAt'] as String),
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ExpenseToJson(_Expense instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'title': instance.title,
  'amountMinorUnits': instance.amountMinorUnits,
  'currencyCode': instance.currencyCode,
  'category': _$ExpenseCategoryEnumMap[instance.category]!,
  'occurredAt': instance.occurredAt.toIso8601String(),
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$ExpenseCategoryEnumMap = {
  ExpenseCategory.food: 'food',
  ExpenseCategory.transportation: 'transportation',
  ExpenseCategory.housing: 'housing',
  ExpenseCategory.utilities: 'utilities',
  ExpenseCategory.health: 'health',
  ExpenseCategory.shopping: 'shopping',
  ExpenseCategory.entertainment: 'entertainment',
  ExpenseCategory.travel: 'travel',
  ExpenseCategory.education: 'education',
  ExpenseCategory.subscriptions: 'subscriptions',
  ExpenseCategory.other: 'other',
};
