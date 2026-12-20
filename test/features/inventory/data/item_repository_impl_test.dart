import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/database/app_database.dart';
import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/categories/data/daos/categories_dao.dart';
import 'package:inventory_app/features/categories/data/repositories/category_repository_impl.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';
import 'package:inventory_app/features/inventory/data/daos/items_dao.dart';
import 'package:inventory_app/features/inventory/data/repositories/item_repository_impl.dart';
import 'package:inventory_app/features/inventory/domain/entities/item_query.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late ItemRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    repository = ItemRepositoryImpl(ItemsDao(db));
  });

  tearDown(() => db.close());

  test('create stores the item and its opening movement atomically', () async {
    final item = buildItem(quantity: 10);
    final opening = buildMovement(delta: 10, reason: StockReason.initial);

    final result = await repository.create(item, openingStock: opening);

    expect(result.isOk, isTrue);
    expect((await repository.getById(item.id) as Ok).value, item);
    final movements = await repository.watchMovements(item.id).first;
    expect(movements.single.reason, StockReason.initial);
  });

  test('create rejects a duplicate SKU (case-insensitive)', () async {
    await repository.create(buildItem(id: 'a', sku: 'ABC'));

    final result = await repository.create(buildItem(id: 'b', sku: 'abc'));

    expect((result as Err).failure, isA<DuplicateFailure>());
  });

  test('recordMovement updates quantity and history together', () async {
    await repository.create(buildItem(quantity: 10));

    await repository.recordMovement(buildMovement(id: 'm1', delta: 5));
    await repository.recordMovement(
      buildMovement(id: 'm2', delta: -3, reason: StockReason.sale),
    );

    final item = (await repository.getById('item-1') as Ok).value;
    expect(item.quantity, 12);
    expect(await repository.watchMovements('item-1').first, hasLength(2));
  });

  test('recordMovement refuses to go below zero and writes nothing', () async {
    await repository.create(buildItem(quantity: 2));

    final result = await repository.recordMovement(
      buildMovement(delta: -3, reason: StockReason.sale),
    );

    expect((result as Err).failure, isA<InsufficientStockFailure>());
    expect(((await repository.getById('item-1')) as Ok).value.quantity, 2);
    expect(await repository.watchMovements('item-1').first, isEmpty);
  });

  test('update changes details but never quantity', () async {
    final item = buildItem(quantity: 10);
    await repository.create(item);

    await repository.update(item.copyWith(name: 'Gadget', quantity: 999));

    final stored = (await repository.getById(item.id) as Ok).value;
    expect(stored.name, 'Gadget');
    expect(stored.quantity, 10);
  });

  test('watchItems filters by search text and low stock', () async {
    await repository.create(
      buildItem(id: 'a', name: 'Apple', sku: 'A', quantity: 1),
    );
    await repository.create(
      buildItem(id: 'b', name: 'Banana', sku: 'B', quantity: 50),
    );

    final search = await repository
        .watchItems(const ItemQuery(search: 'ban'))
        .first;
    final lowStock = await repository
        .watchItems(const ItemQuery(lowStockOnly: true))
        .first;

    expect(search.map((i) => i.id), ['b']);
    expect(lowStock.map((i) => i.id), ['a']);
  });

  test('delete removes the item and its history', () async {
    await repository.create(buildItem(), openingStock: buildMovement());

    final result = await repository.delete('item-1');

    expect(result.isOk, isTrue);
    expect(await repository.watchItem('item-1').first, isNull);
    expect(await repository.watchMovements('item-1').first, isEmpty);
  });

  test('deleting a category un-assigns its items', () async {
    final categories = CategoryRepositoryImpl(CategoriesDao(db));
    await categories.create(
      ItemCategory(id: 'cat-1', name: 'Tools', createdAt: fixedNow),
    );
    await repository.create(buildItem(categoryId: 'cat-1'));

    await categories.delete('cat-1');

    final item = (await repository.getById('item-1') as Ok).value;
    expect(item.categoryId, isNull);
  });
}
