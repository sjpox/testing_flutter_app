import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/presentation/action_controller.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/categories/categories_providers.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';

/// All categories, sorted by name. Shared with the inventory feature.
final categoriesProvider = StreamProvider<List<ItemCategory>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);

/// Lookup table for showing a category name next to an item.
final categoryNamesProvider = Provider<Map<String, String>>((ref) {
  final categories = ref.watch(categoriesProvider).value ?? const [];
  return {for (final c in categories) c.id: c.name};
});

class CategoryActionsController extends ActionController {
  Future<Result<void>> create(String name) =>
      run(() => ref.read(saveCategoryProvider)(name: name));

  Future<Result<void>> rename(String id, String name) =>
      run(() => ref.read(saveCategoryProvider)(id: id, name: name));

  Future<Result<void>> delete(String id) =>
      run(() => ref.read(categoryRepositoryProvider).delete(id));
}

final categoryActionsProvider =
    AsyncNotifierProvider.autoDispose<CategoryActionsController, void>(
      CategoryActionsController.new,
    );
