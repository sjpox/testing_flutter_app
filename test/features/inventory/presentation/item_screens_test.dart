import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/app/app.dart';
import 'package:inventory_app/core/utils/clock_and_ids.dart';
import 'package:inventory_app/features/categories/categories_providers.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/inventory_providers.dart';

import '../../../helpers/fake_repositories.dart';
import '../../../helpers/fixtures.dart';

void main() {
  Future<FakeItemRepository> pumpApp(
    WidgetTester tester, {
    List<Item> items = const [],
  }) async {
    final repository = FakeItemRepository(items);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(repository),
          categoryRepositoryProvider.overrideWithValue(
            FakeCategoryRepository(),
          ),
          idGeneratorProvider.overrideWithValue(sequentialIds()),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
        child: const InventoryApp(),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('shows an empty state when there are no items', (tester) async {
    await pumpApp(tester);

    expect(find.text('No items yet'), findsOneWidget);
  });

  testWidgets('lists items and flags low stock', (tester) async {
    await pumpApp(
      tester,
      items: [
        buildItem(id: 'a', name: 'Apple', sku: 'APL', quantity: 1),
        buildItem(id: 'b', name: 'Banana', sku: 'BAN', quantity: 40),
      ],
    );

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('APL · Low stock'), findsOneWidget);
    expect(find.text('BAN'), findsOneWidget);
  });

  testWidgets('search narrows the list', (tester) async {
    await pumpApp(
      tester,
      items: [
        buildItem(id: 'a', name: 'Apple', sku: 'APL'),
        buildItem(id: 'b', name: 'Banana', sku: 'BAN'),
      ],
    );

    await tester.enterText(find.byType(SearchBar), 'ban');
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsNothing);
    expect(find.text('Banana'), findsOneWidget);
  });

  testWidgets('create item → stock out updates quantity and history', (
    tester,
  ) async {
    await pumpApp(tester);

    // Create an item with opening stock.
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Bolt');
    await tester.enterText(find.widgetWithText(TextFormField, 'SKU'), 'b-1');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Opening quantity'),
      '10',
    );
    await tester.tap(find.text('Create item'));
    await tester.pumpAndSettle();

    // We land on the detail page.
    expect(find.text('Bolt'), findsOneWidget);
    expect(find.text('10 pcs'), findsOneWidget);
    expect(find.text('Opening stock'), findsOneWidget);

    // Remove 4.
    await tester.tap(find.text('Stock out'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Quantity'), '4');
    await tester.tap(find.text('Remove stock'));
    await tester.pumpAndSettle();

    expect(find.text('6 pcs'), findsOneWidget);
    expect(find.text('Sale'), findsOneWidget);
    expect(find.text('-4'), findsOneWidget);
  });
}
