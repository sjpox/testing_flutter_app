import 'dart:async';

import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';
import 'package:inventory_app/features/categories/domain/repositories/category_repository.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/item_query.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/domain/repositories/item_repository.dart';

/// In-memory [ItemRepository] for widget tests. Because the UI only depends
/// on the abstraction, swapping this in needs no database at all.
class FakeItemRepository implements ItemRepository {
  FakeItemRepository([List<Item> items = const []])
    : _items = {for (final item in items) item.id: item};

  final Map<String, Item> _items;
  final List<StockMovement> _movements = [];
  final _changes = StreamController<void>.broadcast();

  Stream<T> _live<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  void _notify() => _changes.add(null);

  @override
  Stream<List<Item>> watchItems(ItemQuery query) => _live(() {
    final search = query.search.trim().toLowerCase();
    return _items.values
        .where(
          (i) =>
              search.isEmpty ||
              i.name.toLowerCase().contains(search) ||
              i.sku.toLowerCase().contains(search),
        )
        .where(
          (i) => query.categoryId == null || i.categoryId == query.categoryId,
        )
        .where((i) => !query.lowStockOnly || i.isLowStock)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  });

  @override
  Stream<Item?> watchItem(String id) => _live(() => _items[id]);

  @override
  Stream<List<StockMovement>> watchMovements(String itemId) => _live(
    () =>
        _movements.where((m) => m.itemId == itemId).toList().reversed.toList(),
  );

  @override
  Future<Result<Item>> getById(String id) async {
    final item = _items[id];
    return item == null ? const Err(NotFoundFailure()) : Ok(item);
  }

  @override
  Future<Result<void>> create(Item item, {StockMovement? openingStock}) async {
    _items[item.id] = item;
    if (openingStock != null) _movements.add(openingStock);
    _notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> update(Item item) async {
    _items[item.id] = item;
    _notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> delete(String id) async {
    _items.remove(id);
    _movements.removeWhere((m) => m.itemId == id);
    _notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> recordMovement(StockMovement movement) async {
    final item = _items[movement.itemId];
    if (item == null) return const Err(NotFoundFailure());
    _movements.add(movement);
    _items[item.id] = item.copyWith(quantity: item.quantity + movement.delta);
    _notify();
    return const Ok(null);
  }
}

class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository([this.categories = const []]);

  final List<ItemCategory> categories;

  @override
  Stream<List<ItemCategory>> watchAll() => Stream.value(categories);

  @override
  Future<Result<void>> create(ItemCategory category) async => const Ok(null);

  @override
  Future<Result<void>> rename(String id, String name) async => const Ok(null);

  @override
  Future<Result<void>> delete(String id) async => const Ok(null);
}
