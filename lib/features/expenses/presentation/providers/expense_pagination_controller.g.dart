// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_pagination_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ExpensePaginationController)
final expensePaginationControllerProvider =
    ExpensePaginationControllerProvider._();

final class ExpensePaginationControllerProvider
    extends
        $AsyncNotifierProvider<
          ExpensePaginationController,
          PaginationState<Expense>
        > {
  ExpensePaginationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expensePaginationControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expensePaginationControllerHash();

  @$internal
  @override
  ExpensePaginationController create() => ExpensePaginationController();
}

String _$expensePaginationControllerHash() =>
    r'12555f4c641e22db2cc411bd0f1036333e08b342';

abstract class _$ExpensePaginationController
    extends $AsyncNotifier<PaginationState<Expense>> {
  FutureOr<PaginationState<Expense>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<PaginationState<Expense>>,
              PaginationState<Expense>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PaginationState<Expense>>,
                PaginationState<Expense>
              >,
              AsyncValue<PaginationState<Expense>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
