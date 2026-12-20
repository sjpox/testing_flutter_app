import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/app/routes.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/core/utils/formatters.dart';
import 'package:inventory_app/core/widgets/dialogs.dart';
import 'package:inventory_app/core/widgets/state_views.dart';
import 'package:inventory_app/features/categories/presentation/controllers/category_controllers.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/presentation/controllers/item_controllers.dart';
import 'package:inventory_app/features/inventory/presentation/widgets/movement_tile.dart';
import 'package:inventory_app/features/inventory/presentation/widgets/stock_adjust_sheet.dart';
import 'package:inventory_app/features/inventory/presentation/widgets/stock_badge.dart';

class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemByIdProvider(itemId));

    return item.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error),
      ),
      data: (item) => item == null
          ? Scaffold(
              appBar: AppBar(),
              body: const EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'This item no longer exists',
              ),
            )
          : _ItemDetailView(item: item),
    );
  }
}

class _ItemDetailView extends ConsumerWidget {
  const _ItemDetailView({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(itemActionsProvider).isLoading;
    final movements = ref.watch(itemMovementsProvider(item.id));
    final categoryName = ref.watch(categoryNamesProvider)[item.categoryId];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.editItem(item.id)),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: isBusy ? null : () => _delete(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('In stock', style: theme.textTheme.titleMedium),
                      const Spacer(),
                      StockBadge(item: item),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: isBusy
                              ? null
                              : () => showStockAdjustSheet(
                                  context,
                                  item: item,
                                  direction: StockDirection.inbound,
                                ),
                          icon: const Icon(Icons.add),
                          label: const Text('Stock in'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: isBusy || item.isOutOfStock
                              ? null
                              : () => showStockAdjustSheet(
                                  context,
                                  item: item,
                                  direction: StockDirection.outbound,
                                ),
                          icon: const Icon(Icons.remove),
                          label: const Text('Stock out'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _InfoRow(label: 'SKU', value: item.sku),
                _InfoRow(label: 'Category', value: categoryName ?? '—'),
                _InfoRow(label: 'Unit', value: item.unit),
                _InfoRow(
                  label: 'Low-stock alert at',
                  value: '${item.lowStockThreshold} ${item.unit}',
                ),
                _InfoRow(
                  label: 'Last updated',
                  value: Formatters.dateTime(item.updatedAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('History', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          movements.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(),
            ),
            error: (error, _) => ErrorView(error: error),
            data: (list) => list.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No stock changes yet.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : Card(
                    child: Column(
                      children: [
                        for (final movement in list)
                          MovementTile(movement: movement),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete "${item.name}"?',
      message: 'The item and its stock history will be permanently deleted.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    final result = await ref.read(itemActionsProvider.notifier).delete(item.id);
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        context
          ..showSnackBar('"${item.name}" deleted')
          ..pop();
      case Err(:final failure):
        context.showSnackBar(failure.message);
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
