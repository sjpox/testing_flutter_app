import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/domain/repositories/item_repository.dart';
import 'package:inventory_app/features/inventory/domain/usecases/save_item.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class MockItemRepository extends Mock implements ItemRepository {}

void main() {
  late MockItemRepository repository;
  late SaveItem saveItem;
  final later = fixedNow.add(const Duration(hours: 1));

  setUpAll(() {
    registerFallbackValue(buildItem());
    registerFallbackValue(buildMovement());
  });

  setUp(() {
    repository = MockItemRepository();
    saveItem = SaveItem(repository, newId: sequentialIds(), now: () => later);
    when(
      () => repository.create(any(), openingStock: any(named: 'openingStock')),
    ).thenAnswer((_) async => const Ok(null));
    when(() => repository.update(any()))
        .thenAnswer((_) async => const Ok(null));
  });

  group('validation', () {
    test('requires a name', () async {
      final result = await saveItem(const ItemInput(name: '  ', sku: 'A1'));
      expect((result as Err).failure, isA<ValidationFailure>());
      verifyZeroInteractions(repository);
    });

    test('requires a SKU', () async {
      final result = await saveItem(const ItemInput(name: 'Bolt', sku: ''));
      expect((result as Err).failure, isA<ValidationFailure>());
    });

    test('rejects a negative threshold', () async {
      final result = await saveItem(
        const ItemInput(name: 'Bolt', sku: 'B1', lowStockThreshold: -1),
      );
      expect((result as Err).failure, isA<ValidationFailure>());
    });
  });

  test(
    'creates an item with normalised fields and an opening movement',
    () async {
      final result = await saveItem(
        const ItemInput(
          name: '  Bolt M6 ',
          sku: ' b-m6 ',
          unit: '',
          openingQuantity: 25,
          lowStockThreshold: 5,
        ),
      );

      final item = (result as Ok<Item>).value;
      expect(item.name, 'Bolt M6');
      expect(item.sku, 'B-M6');
      expect(item.unit, 'pcs');
      expect(item.quantity, 25);

      final captured = verify(
        () => repository.create(
          captureAny(),
          openingStock: captureAny(named: 'openingStock'),
        ),
      ).captured;
      final opening = captured[1] as StockMovement;
      expect(opening.itemId, item.id);
      expect(opening.delta, 25);
      expect(opening.reason, StockReason.initial);
    },
  );

  test('creates without an opening movement when quantity is zero', () async {
    await saveItem(const ItemInput(name: 'Bolt', sku: 'B1'));

    final captured = verify(
      () => repository.create(
        any(),
        openingStock: captureAny(named: 'openingStock'),
      ),
    ).captured;
    expect(captured.single, isNull);
  });

  test('update keeps quantity and createdAt, bumps updatedAt', () async {
    final existing = buildItem(quantity: 7);
    when(() => repository.getById(existing.id))
        .thenAnswer((_) async => Ok(existing));

    final result = await saveItem(
      ItemInput(
        id: existing.id,
        name: 'Renamed',
        sku: existing.sku,
        openingQuantity: 999, // must be ignored on edit
      ),
    );

    final updated = (result as Ok<Item>).value;
    expect(updated.name, 'Renamed');
    expect(updated.quantity, 7);
    expect(updated.createdAt, existing.createdAt);
    expect(updated.updatedAt, later);
    verify(() => repository.update(updated)).called(1);
  });
}
