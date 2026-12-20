import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/item_query.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';

/// Contract for item persistence. The domain depends on this abstraction;
/// the data layer provides the implementation (dependency inversion).
abstract interface class ItemRepository {
  /// Emits a fresh list whenever matching items change.
  Stream<List<Item>> watchItems(ItemQuery query);

  /// Emits `null` once the item is deleted.
  Stream<Item?> watchItem(String id);

  /// Newest first.
  Stream<List<StockMovement>> watchMovements(String itemId);

  Future<Result<Item>> getById(String id);

  /// Inserts [item]. If [openingStock] is given it is recorded in the same
  /// transaction so quantity and history never disagree.
  Future<Result<void>> create(Item item, {StockMovement? openingStock});

  /// Updates descriptive fields only. Quantity is never changed here:
  /// use [recordMovement] so every change leaves a history entry.
  Future<Result<void>> update(Item item);

  Future<Result<void>> delete(String id);

  /// Atomically stores [movement] and applies its delta to the item.
  Future<Result<void>> recordMovement(StockMovement movement);
}
