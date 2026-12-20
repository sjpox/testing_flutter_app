import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/presentation/action_controller.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/domain/usecases/save_item.dart';
import 'package:inventory_app/features/inventory/inventory_providers.dart';

/// A single item, live. Emits `null` after the item is deleted.
final itemByIdProvider = StreamProvider.autoDispose.family<Item?, String>(
  (ref, id) => ref.watch(itemRepositoryProvider).watchItem(id),
);

/// Stock history of an item, newest first.
final itemMovementsProvider = StreamProvider.autoDispose
    .family<List<StockMovement>, String>(
      (ref, itemId) => ref.watch(itemRepositoryProvider).watchMovements(itemId),
    );

/// Commands that change items. Screens watch it for the loading state.
class ItemActionsController extends ActionController {
  Future<Result<Item>> save(ItemInput input) =>
      run(() => ref.read(saveItemProvider)(input));

  Future<Result<void>> adjustStock({
    required String itemId,
    required int quantity,
    required StockReason reason,
    String? note,
  }) => run(
    () => ref.read(adjustStockProvider)(
      itemId: itemId,
      quantity: quantity,
      reason: reason,
      note: note,
    ),
  );

  Future<Result<void>> delete(String id) =>
      run(() => ref.read(itemRepositoryProvider).delete(id));
}

final itemActionsProvider =
    AsyncNotifierProvider.autoDispose<ItemActionsController, void>(
      ItemActionsController.new,
    );
