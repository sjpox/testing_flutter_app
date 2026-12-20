import 'package:drift/drift.dart';
import 'package:inventory_app/core/database/app_database.dart';
import 'package:inventory_app/core/database/tables.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [Categories, Items])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.attachedDatabase);

  Stream<List<CategoryRow>> watchAll() => (select(
    categories,
  )..orderBy([(t) => OrderingTerm(expression: t.name.lower())])).watch();

  Future<bool> nameExists(String name, {String? excludeId}) async {
    final query = select(categories)
      ..where((t) {
        var predicate = t.name.lower().equals(name.toLowerCase());
        if (excludeId != null) {
          predicate = predicate & t.id.equals(excludeId).not();
        }
        return predicate;
      })
      ..limit(1);
    return (await query.get()).isNotEmpty;
  }

  Future<void> insertCategory(CategoriesCompanion category) =>
      into(categories).insert(category);

  Future<int> renameCategory(String id, String name) =>
      (update(categories)..where((t) => t.id.equals(id))).write(
        CategoriesCompanion(name: Value(name)),
      );

  /// Un-assigns items explicitly (not only via FK `SET NULL`) so Drift
  /// notifies item list watchers of the change.
  Future<int> deleteCategory(String id) => transaction(() async {
    await (update(items)..where((t) => t.categoryId.equals(id))).write(
      const ItemsCompanion(categoryId: Value(null)),
    );
    return (delete(categories)..where((t) => t.id.equals(id))).go();
  });
}
