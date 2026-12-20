import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';

abstract interface class CategoryRepository {
  /// Sorted by name.
  Stream<List<ItemCategory>> watchAll();

  Future<Result<void>> create(ItemCategory category);

  Future<Result<void>> rename(String id, String name);

  /// Items in the category become uncategorised; they are not deleted.
  Future<Result<void>> delete(String id);
}
