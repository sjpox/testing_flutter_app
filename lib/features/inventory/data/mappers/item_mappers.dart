import 'package:drift/drift.dart';
import 'package:inventory_app/core/database/app_database.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';

// Translate between Drift rows and domain entities so storage details
// (column types, enum encoding) never leak outside the data layer.

extension ItemRowMapper on ItemRow {
  Item toEntity() => Item(
    id: id,
    name: name,
    sku: sku,
    categoryId: categoryId,
    unit: unit,
    quantity: quantity,
    lowStockThreshold: lowStockThreshold,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension ItemEntityMapper on Item {
  ItemsCompanion toInsertCompanion() => ItemsCompanion.insert(
    id: id,
    name: name,
    sku: sku,
    categoryId: Value(categoryId),
    unit: Value(unit),
    quantity: Value(quantity),
    lowStockThreshold: Value(lowStockThreshold),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  /// Editable fields only: quantity and createdAt are deliberately absent.
  ItemsCompanion toDetailsCompanion() => ItemsCompanion(
    name: Value(name),
    sku: Value(sku),
    categoryId: Value(categoryId),
    unit: Value(unit),
    lowStockThreshold: Value(lowStockThreshold),
    updatedAt: Value(updatedAt),
  );
}

extension StockMovementRowMapper on StockMovementRow {
  StockMovement toEntity() => StockMovement(
    id: id,
    itemId: itemId,
    delta: delta,
    reason: StockReason.values.asNameMap()[reason] ?? StockReason.countGain,
    note: note,
    createdAt: createdAt,
  );
}

extension StockMovementEntityMapper on StockMovement {
  StockMovementsCompanion toCompanion() => StockMovementsCompanion.insert(
    id: id,
    itemId: itemId,
    delta: delta,
    reason: reason.name,
    note: Value(note),
    createdAt: createdAt,
  );
}
