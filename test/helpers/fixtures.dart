import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';

final fixedNow = DateTime(2026, 1, 15, 10, 30);

/// Returns an id generator producing `id-0`, `id-1`, …
String Function() sequentialIds() {
  var next = 0;
  return () => 'id-${next++}';
}

Item buildItem({
  String id = 'item-1',
  String name = 'Widget',
  String sku = 'WGT-001',
  String? categoryId,
  String unit = 'pcs',
  int quantity = 10,
  int lowStockThreshold = 2,
}) => Item(
  id: id,
  name: name,
  sku: sku,
  categoryId: categoryId,
  unit: unit,
  quantity: quantity,
  lowStockThreshold: lowStockThreshold,
  createdAt: fixedNow,
  updatedAt: fixedNow,
);

StockMovement buildMovement({
  String id = 'mv-1',
  String itemId = 'item-1',
  int delta = 5,
  StockReason reason = StockReason.purchase,
}) => StockMovement(
  id: id,
  itemId: itemId,
  delta: delta,
  reason: reason,
  createdAt: fixedNow,
);
