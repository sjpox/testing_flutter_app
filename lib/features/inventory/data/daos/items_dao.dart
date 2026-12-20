import 'package:drift/drift.dart';
import 'package:inventory_app/core/database/app_database.dart';
import 'package:inventory_app/core/database/tables.dart';

part 'items_dao.g.dart';

/// Raw SQL access for items and their stock movements.
/// Works with Drift rows only and knows nothing about domain entities.
@DriftAccessor(tables: [Items, StockMovements])
class ItemsDao extends DatabaseAccessor<AppDatabase> with _$ItemsDaoMixin {
  ItemsDao(super.attachedDatabase);

  Stream<List<ItemRow>> watchItems({
    String search = '',
    String? categoryId,
    bool lowStockOnly = false,
  }) {
    final query = select(items)
      ..where((t) {
        Expression<bool> predicate = const Constant(true);
        if (search.isNotEmpty) {
          final pattern = '%${search.toLowerCase()}%';
          predicate =
              predicate &
              (t.name.lower().like(pattern) | t.sku.lower().like(pattern));
        }
        if (categoryId != null) {
          predicate = predicate & t.categoryId.equals(categoryId);
        }
        if (lowStockOnly) {
          predicate =
              predicate & t.quantity.isSmallerOrEqual(t.lowStockThreshold);
        }
        return predicate;
      })
      ..orderBy([(t) => OrderingTerm(expression: t.name.lower())]);
    return query.watch();
  }

  Stream<ItemRow?> watchItem(String id) =>
      (select(items)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<ItemRow?> findItem(String id) =>
      (select(items)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<bool> skuExists(String sku, {String? excludeId}) async {
    final query = select(items)
      ..where((t) {
        var predicate = t.sku.lower().equals(sku.toLowerCase());
        if (excludeId != null) {
          predicate = predicate & t.id.equals(excludeId).not();
        }
        return predicate;
      })
      ..limit(1);
    return (await query.get()).isNotEmpty;
  }

  Future<void> insertItem(ItemsCompanion item) => into(items).insert(item);

  /// Returns the number of updated rows (0 if the item does not exist).
  Future<int> updateItem(String id, ItemsCompanion changes) =>
      (update(items)..where((t) => t.id.equals(id))).write(changes);

  /// Deletes the item and its history. Movements are deleted explicitly
  /// (not only via FK cascade) so Drift notifies their stream watchers.
  Future<int> deleteItem(String id) => transaction(() async {
    await (delete(stockMovements)..where((t) => t.itemId.equals(id))).go();
    return (delete(items)..where((t) => t.id.equals(id))).go();
  });

  Stream<List<StockMovementRow>> watchMovements(String itemId) =>
      (select(stockMovements)
            ..where((t) => t.itemId.equals(itemId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<void> insertMovement(StockMovementsCompanion movement) =>
      into(stockMovements).insert(movement);

  /// Adds [delta] to the stored quantity in a single SQL statement.
  Future<int> applyDelta(String itemId, int delta, DateTime at) =>
      (update(items)..where((t) => t.id.equals(itemId))).write(
        ItemsCompanion.custom(
          quantity: items.quantity + Variable(delta),
          updatedAt: Variable(at),
        ),
      );
}
