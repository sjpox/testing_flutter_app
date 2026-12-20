import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/inventory/data/daos/items_dao.dart';
import 'package:inventory_app/features/inventory/data/mappers/item_mappers.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/item_query.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/domain/repositories/item_repository.dart';

/// SQLite-backed [ItemRepository]. Maps rows to entities and converts
/// storage exceptions into [Failure]s.
class ItemRepositoryImpl implements ItemRepository {
  ItemRepositoryImpl(this._dao);

  final ItemsDao _dao;

  static const _notFound = NotFoundFailure('This item no longer exists.');

  @override
  Stream<List<Item>> watchItems(ItemQuery query) => _dao
      .watchItems(
        search: query.search.trim(),
        categoryId: query.categoryId,
        lowStockOnly: query.lowStockOnly,
      )
      .map((rows) => rows.map((row) => row.toEntity()).toList());

  @override
  Stream<Item?> watchItem(String id) =>
      _dao.watchItem(id).map((row) => row?.toEntity());

  @override
  Stream<List<StockMovement>> watchMovements(String itemId) => _dao
      .watchMovements(itemId)
      .map((rows) => rows.map((row) => row.toEntity()).toList());

  @override
  Future<Result<Item>> getById(String id) => guard<Item>(() async {
    final row = await _dao.findItem(id);
    if (row == null) return const Err(_notFound);
    return Ok(row.toEntity());
  });

  @override
  Future<Result<void>> create(Item item, {StockMovement? openingStock}) =>
      guard<void>(() async {
        if (await _dao.skuExists(item.sku)) return Err(_duplicateSku(item.sku));
        await _dao.transaction(() async {
          await _dao.insertItem(item.toInsertCompanion());
          if (openingStock != null) {
            await _dao.insertMovement(openingStock.toCompanion());
          }
        });
        return const Ok(null);
      });

  @override
  Future<Result<void>> update(Item item) => guard<void>(() async {
    if (await _dao.skuExists(item.sku, excludeId: item.id)) {
      return Err(_duplicateSku(item.sku));
    }
    final updated = await _dao.updateItem(item.id, item.toDetailsCompanion());
    if (updated == 0) return const Err(_notFound);
    return const Ok(null);
  });

  @override
  Future<Result<void>> delete(String id) => guard<void>(() async {
    final deleted = await _dao.deleteItem(id);
    if (deleted == 0) return const Err(_notFound);
    return const Ok(null);
  });

  @override
  Future<Result<void>> recordMovement(StockMovement movement) => guard<void>(
    () => _dao.transaction<Result<void>>(() async {
      // Re-checked inside the transaction as a data-integrity guard,
      // even though the AdjustStock use case validates it first.
      final row = await _dao.findItem(movement.itemId);
      if (row == null) return const Err(_notFound);
      if (row.quantity + movement.delta < 0) {
        return const Err(InsufficientStockFailure());
      }
      await _dao.insertMovement(movement.toCompanion());
      await _dao.applyDelta(
        movement.itemId,
        movement.delta,
        movement.createdAt,
      );
      return const Ok(null);
    }),
  );

  DuplicateFailure _duplicateSku(String sku) =>
      DuplicateFailure('SKU "$sku" is already used by another item.');
}
