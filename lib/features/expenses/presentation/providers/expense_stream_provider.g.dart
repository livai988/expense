// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_stream_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(expenseStream)
final expenseStreamProvider = ExpenseStreamProvider._();

final class ExpenseStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Expense>>,
          List<Expense>,
          Stream<List<Expense>>
        >
    with $FutureModifier<List<Expense>>, $StreamProvider<List<Expense>> {
  ExpenseStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expenseStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<Expense>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Expense>> create(Ref ref) {
    return expenseStream(ref);
  }
}

String _$expenseStreamHash() => r'bcbad34f46cb545f9ee9e0740f9a64bf865d7ee6';
