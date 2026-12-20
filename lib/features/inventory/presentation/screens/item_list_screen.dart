import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/app/routes.dart';
import 'package:inventory_app/core/widgets/state_views.dart';
import 'package:inventory_app/features/categories/presentation/controllers/category_controllers.dart';
import 'package:inventory_app/features/inventory/presentation/controllers/item_list_controller.dart';
import 'package:inventory_app/features/inventory/presentation/widgets/item_filter_bar.dart';
import 'package:inventory_app/features/inventory/presentation/widgets/item_tile.dart';

class ItemListScreen extends ConsumerWidget {
  const ItemListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(filteredItemsProvider);
    final hasFilters = !ref.watch(itemFilterProvider).isEmpty;
    final categoryNames = ref.watch(categoryNamesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            tooltip: 'Categories',
            icon: const Icon(Icons.category_outlined),
            onPressed: () => context.push(AppRoutes.categories),
          ),
        ],
      ),
      body: Column(
        children: [
          const ItemFilterBar(),
          Expanded(
            child: items.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(error: error),
              data: (list) {
                if (list.isEmpty) {
                  return hasFilters
                      ? const EmptyState(
                          icon: Icons.search_off,
                          title: 'No matching items',
                          message: 'Try a different search or filter.',
                        )
                      : const EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'No items yet',
                          message: 'Tap "Add item" to start tracking stock.',
                        );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return ItemTile(
                      item: item,
                      categoryName: categoryNames[item.categoryId],
                      onTap: () => context.push(AppRoutes.itemDetail(item.id)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newItem),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }
}
