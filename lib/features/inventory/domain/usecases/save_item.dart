import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/core/utils/clock_and_ids.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/domain/repositories/item_repository.dart';

/// Raw form input for creating or editing an item.
class ItemInput {
  const ItemInput({
    this.id,
    required this.name,
    required this.sku,
    this.categoryId,
    this.unit = 'pcs',
    this.openingQuantity = 0,
    this.lowStockThreshold = 0,
  });

  /// `null` when creating a new item.
  final String? id;
  final String name;
  final String sku;
  final String? categoryId;
  final String unit;

  /// Only used when creating. Ignored on edit.
  final int openingQuantity;
  final int lowStockThreshold;
}

/// Validates input and creates or updates an item.
class SaveItem {
  SaveItem(this._repository, {required this._newId, required this._now});

  final ItemRepository _repository;
  final IdGenerator _newId;
  final Clock _now;

  Future<Result<Item>> call(ItemInput input) async {
    final name = input.name.trim();
    final sku = input.sku.trim().toUpperCase();
    final unit = input.unit.trim().isEmpty ? 'pcs' : input.unit.trim();

    if (name.isEmpty) return const Err(ValidationFailure('Name is required.'));
    if (sku.isEmpty) return const Err(ValidationFailure('SKU is required.'));
    if (input.lowStockThreshold < 0) {
      return const Err(
        ValidationFailure('Low-stock threshold cannot be negative.'),
      );
    }
    if (input.openingQuantity < 0) {
      return const Err(
        ValidationFailure('Opening quantity cannot be negative.'),
      );
    }

    final now = _now();
    final id = input.id;

    if (id == null) {
      final item = Item(
        id: _newId(),
        name: name,
        sku: sku,
        categoryId: input.categoryId,
        unit: unit,
        quantity: input.openingQuantity,
        lowStockThreshold: input.lowStockThreshold,
        createdAt: now,
        updatedAt: now,
      );
      final openingStock = input.openingQuantity > 0
          ? StockMovement(
              id: _newId(),
              itemId: item.id,
              delta: input.openingQuantity,
              reason: StockReason.initial,
              createdAt: now,
            )
          : null;
      final result = await _repository.create(item, openingStock: openingStock);
      return result.map((_) => item);
    }

    final existing = await _repository.getById(id);
    switch (existing) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final current):
        final updated = current.copyWith(
          name: name,
          sku: sku,
          categoryId: input.categoryId,
          unit: unit,
          lowStockThreshold: input.lowStockThreshold,
          updatedAt: now,
        );
        final result = await _repository.update(updated);
        return result.map((_) => updated);
    }
  }
}
