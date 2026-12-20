import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/features/categories/presentation/controllers/category_controllers.dart';
import 'package:inventory_app/features/inventory/presentation/controllers/item_list_controller.dart';

/// Search field plus filter chips for the item list.
class ItemFilterBar extends ConsumerWidget {
  const ItemFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(itemFilterProvider);
    final controller = ref.read(itemFilterProvider.notifier);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SearchBar(
            hintText: 'Search by name or SKU',
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: controller.setSearch,
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              FilterChip(
                label: const Text('Low stock'),
                avatar: const Icon(Icons.warning_amber_rounded, size: 18),
                selected: filter.lowStockOnly,
                onSelected: (_) => controller.toggleLowStockOnly(),
              ),
              if (categories.isNotEmpty) ...[
                const VerticalDivider(indent: 12, endIndent: 12, width: 24),
                ChoiceChip(
                  label: const Text('All'),
                  selected: filter.categoryId == null,
                  onSelected: (_) => controller.setCategory(null),
                ),
                for (final category in categories)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(category.name),
                      selected: filter.categoryId == category.id,
                      onSelected: (selected) =>
                          controller.setCategory(selected ? category.id : null),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
