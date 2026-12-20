import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/item_query.dart';
import 'package:inventory_app/features/inventory/inventory_providers.dart';

/// Holds the current search text and filters of the item list.
class ItemFilterController extends Notifier<ItemQuery> {
  @override
  ItemQuery build() => const ItemQuery();

  void setSearch(String search) => state = state.copyWith(search: search);

  void setCategory(String? categoryId) =>
      state = state.copyWith(categoryId: categoryId);

  void toggleLowStockOnly() =>
      state = state.copyWith(lowStockOnly: !state.lowStockOnly);

  void clear() => state = const ItemQuery();
}

final itemFilterProvider = NotifierProvider<ItemFilterController, ItemQuery>(
  ItemFilterController.new,
);

/// Items matching the current filter. Updates live as the database changes.
final filteredItemsProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final query = ref.watch(itemFilterProvider);
  return ref.watch(itemRepositoryProvider).watchItems(query);
});
