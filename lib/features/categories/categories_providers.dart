import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/database/app_database.dart';
import 'package:inventory_app/core/utils/clock_and_ids.dart';
import 'package:inventory_app/features/categories/data/daos/categories_dao.dart';
import 'package:inventory_app/features/categories/data/repositories/category_repository_impl.dart';
import 'package:inventory_app/features/categories/domain/repositories/category_repository.dart';
import 'package:inventory_app/features/categories/domain/usecases/save_category.dart';

// Composition root for the categories feature: the only place that knows
// which concrete implementation backs each abstraction. Override these
// providers in tests to swap implementations.

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) =>
      CategoryRepositoryImpl(CategoriesDao(ref.watch(appDatabaseProvider))),
);

final saveCategoryProvider = Provider<SaveCategory>(
  (ref) => SaveCategory(
    ref.watch(categoryRepositoryProvider),
    newId: ref.watch(idGeneratorProvider),
    now: ref.watch(clockProvider),
  ),
);
