import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/core/widgets/dialogs.dart';
import 'package:inventory_app/core/widgets/state_views.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';
import 'package:inventory_app/features/categories/presentation/controllers/category_controllers.dart';

class CategoryListScreen extends ConsumerWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final isBusy = ref.watch(categoryActionsProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: categories.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error: error),
        data: (list) => list.isEmpty
            ? const EmptyState(
                icon: Icons.category_outlined,
                title: 'No categories yet',
                message: 'Categories help you group and filter items.',
              )
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) =>
                    _CategoryTile(category: list[index], enabled: !isBusy),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isBusy ? null : () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add category'),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await showTextInputDialog(
      context,
      title: 'New category',
      label: 'Name',
      confirmLabel: 'Add',
    );
    if (name == null) return;
    final result = await ref
        .read(categoryActionsProvider.notifier)
        .create(name);
    if (result case Err(:final failure) when context.mounted) {
      context.showSnackBar(failure.message);
    }
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category, required this.enabled});

  final ItemCategory category;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      enabled: enabled,
      leading: const Icon(Icons.label_outline),
      title: Text(category.name),
      onTap: () => _rename(context, ref),
      trailing: IconButton(
        tooltip: 'Delete',
        icon: const Icon(Icons.delete_outline),
        onPressed: enabled ? () => _delete(context, ref) : null,
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await showTextInputDialog(
      context,
      title: 'Rename category',
      label: 'Name',
      initialValue: category.name,
    );
    if (name == null || name == category.name) return;
    final result = await ref
        .read(categoryActionsProvider.notifier)
        .rename(category.id, name);
    if (result case Err(:final failure) when context.mounted) {
      context.showSnackBar(failure.message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete "${category.name}"?',
      message:
          'Items in this category will become uncategorized. '
          'They will not be deleted.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    final result = await ref
        .read(categoryActionsProvider.notifier)
        .delete(category.id);
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        context.showSnackBar('Category deleted');
      case Err(:final failure):
        context.showSnackBar(failure.message);
    }
  }
}
