import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/expense.dart';
import 'expense_controller.dart';

part 'expense_stream_provider.g.dart';

@riverpod
Stream<List<Expense>> expenseStream(Ref ref) {
  return ref.read(expenseControllerProvider.notifier).watchExpenses();
}
