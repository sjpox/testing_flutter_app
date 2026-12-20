import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/database/app_database.dart';
import 'package:inventory_app/core/utils/clock_and_ids.dart';
import 'package:inventory_app/features/inventory/data/daos/items_dao.dart';
import 'package:inventory_app/features/inventory/data/repositories/item_repository_impl.dart';
import 'package:inventory_app/features/inventory/domain/repositories/item_repository.dart';
import 'package:inventory_app/features/inventory/domain/usecases/adjust_stock.dart';
import 'package:inventory_app/features/inventory/domain/usecases/save_item.dart';

// Composition root for the inventory feature: the only place that knows
// which concrete implementation backs each abstraction. Override these
// providers in tests to swap implementations.

final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => ItemRepositoryImpl(ItemsDao(ref.watch(appDatabaseProvider))),
);

final saveItemProvider = Provider<SaveItem>(
  (ref) => SaveItem(
    ref.watch(itemRepositoryProvider),
    newId: ref.watch(idGeneratorProvider),
    now: ref.watch(clockProvider),
  ),
);

final adjustStockProvider = Provider<AdjustStock>(
  (ref) => AdjustStock(
    ref.watch(itemRepositoryProvider),
    newId: ref.watch(idGeneratorProvider),
    now: ref.watch(clockProvider),
  ),
);
