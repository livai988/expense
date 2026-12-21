import 'package:freezed_annotation/freezed_annotation.dart';

part 'pagination_state.freezed.dart';

@freezed
abstract class PaginationState<T> with _$PaginationState<T> {
  const factory PaginationState({
    required List<T> items,
    required bool isLoading,
    required bool hasMore,
  }) = _PaginationState<T>;
}
