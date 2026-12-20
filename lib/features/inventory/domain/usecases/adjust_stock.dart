import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/core/utils/clock_and_ids.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/domain/repositories/item_repository.dart';

/// Records a stock in/out movement while enforcing the business rules:
/// quantity must be positive, and stock may never go below zero.
class AdjustStock {
  AdjustStock(
    this._repository, {
    required this._newId,
    required this._now,
  });

  final ItemRepository _repository;
  final IdGenerator _newId;
  final Clock _now;

  Future<Result<void>> call({
    required String itemId,
    required int quantity,
    required StockReason reason,
    String? note,
  }) async {
    if (quantity <= 0) {
      return const Err(
        ValidationFailure('Quantity must be greater than zero.'),
      );
    }
    if (reason == StockReason.initial) {
      return const Err(
        ValidationFailure(
          'Opening stock can only be set when creating an item.',
        ),
      );
    }

    final delta = reason.direction == StockDirection.inbound
        ? quantity
        : -quantity;

    final current = await _repository.getById(itemId);
    switch (current) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final item):
        if (item.quantity + delta < 0) {
          return Err(
            InsufficientStockFailure(
              'Only ${item.quantity} ${item.unit} in stock.',
            ),
          );
        }
    }

    final trimmedNote = note?.trim();
    return _repository.recordMovement(
      StockMovement(
        id: _newId(),
        itemId: itemId,
        delta: delta,
        reason: reason,
        note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
        createdAt: _now(),
      ),
    );
  }
}
