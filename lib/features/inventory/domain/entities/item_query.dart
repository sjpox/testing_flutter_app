import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_query.freezed.dart';

/// Search and filter criteria for the item list.
@freezed
abstract class ItemQuery with _$ItemQuery {
  const ItemQuery._();

  const factory ItemQuery({
    @Default('') String search,
    String? categoryId,
    @Default(false) bool lowStockOnly,
  }) = _ItemQuery;

  bool get isEmpty =>
      search.trim().isEmpty && categoryId == null && !lowStockOnly;
}
