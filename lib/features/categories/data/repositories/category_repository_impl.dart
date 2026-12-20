import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/categories/data/daos/categories_dao.dart';
import 'package:inventory_app/features/categories/data/mappers/category_mappers.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';
import 'package:inventory_app/features/categories/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._dao);

  final CategoriesDao _dao;

  static const _notFound = NotFoundFailure('This category no longer exists.');

  @override
  Stream<List<ItemCategory>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map((row) => row.toEntity()).toList());

  @override
  Future<Result<void>> create(ItemCategory category) => guard<void>(() async {
    if (await _dao.nameExists(category.name)) {
      return Err(_duplicate(category.name));
    }
    await _dao.insertCategory(category.toCompanion());
    return const Ok(null);
  });

  @override
  Future<Result<void>> rename(String id, String name) => guard<void>(() async {
    if (await _dao.nameExists(name, excludeId: id)) {
      return Err(_duplicate(name));
    }
    final updated = await _dao.renameCategory(id, name);
    if (updated == 0) return const Err(_notFound);
    return const Ok(null);
  });

  @override
  Future<Result<void>> delete(String id) => guard<void>(() async {
    final deleted = await _dao.deleteCategory(id);
    if (deleted == 0) return const Err(_notFound);
    return const Ok(null);
  });

  DuplicateFailure _duplicate(String name) =>
      DuplicateFailure('A category named "$name" already exists.');
}
