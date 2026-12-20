import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/domain/repositories/item_repository.dart';
import 'package:inventory_app/features/inventory/domain/usecases/adjust_stock.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class MockItemRepository extends Mock implements ItemRepository {}

void main() {
  late MockItemRepository repository;
  late AdjustStock adjustStock;

  setUpAll(() => registerFallbackValue(buildMovement()));

  setUp(() {
    repository = MockItemRepository();
    adjustStock = AdjustStock(
      repository,
      newId: sequentialIds(),
      now: () => fixedNow,
    );
    when(() => repository.getById(any()))
        .thenAnswer((_) async => Ok(buildItem(quantity: 10)));
    when(() => repository.recordMovement(any()))
        .thenAnswer((_) async => const Ok(null));
  });

  test('records a positive delta for inbound reasons', () async {
    final result = await adjustStock(
      itemId: 'item-1',
      quantity: 5,
      reason: StockReason.purchase,
    );

    expect(result.isOk, isTrue);
    final movement =
        verify(() => repository.recordMovement(captureAny())).captured.single
            as StockMovement;
    expect(movement.delta, 5);
    expect(movement.reason, StockReason.purchase);
    expect(movement.createdAt, fixedNow);
  });

  test(
    'records a negative delta for outbound reasons and trims note',
    () async {
      await adjustStock(
        itemId: 'item-1',
        quantity: 3,
        reason: StockReason.sale,
        note: '  order #42  ',
      );

      final movement =
          verify(() => repository.recordMovement(captureAny())).captured.single
              as StockMovement;
      expect(movement.delta, -3);
      expect(movement.note, 'order #42');
    },
  );

  test('rejects removing more than is in stock', () async {
    final result = await adjustStock(
      itemId: 'item-1',
      quantity: 11,
      reason: StockReason.sale,
    );

    expect(result, isA<Err<void>>());
    expect((result as Err).failure, isA<InsufficientStockFailure>());
    verifyNever(() => repository.recordMovement(any()));
  });

  test(
    'rejects non-positive quantities without touching the repository',
    () async {
      final result = await adjustStock(
        itemId: 'item-1',
        quantity: 0,
        reason: StockReason.purchase,
      );

      expect((result as Err).failure, isA<ValidationFailure>());
      verifyZeroInteractions(repository);
    },
  );

  test('rejects manual opening-stock movements', () async {
    final result = await adjustStock(
      itemId: 'item-1',
      quantity: 1,
      reason: StockReason.initial,
    );

    expect((result as Err).failure, isA<ValidationFailure>());
  });

  test('propagates not-found from the repository', () async {
    when(() => repository.getById(any()))
        .thenAnswer((_) async => const Err(NotFoundFailure()));

    final result = await adjustStock(
      itemId: 'missing',
      quantity: 1,
      reason: StockReason.purchase,
    );

    expect((result as Err).failure, isA<NotFoundFailure>());
  });
}
