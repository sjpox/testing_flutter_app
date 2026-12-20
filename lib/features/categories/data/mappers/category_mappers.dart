import 'package:inventory_app/core/database/app_database.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';

extension CategoryRowMapper on CategoryRow {
  ItemCategory toEntity() =>
      ItemCategory(id: id, name: name, createdAt: createdAt);
}

extension CategoryEntityMapper on ItemCategory {
  CategoriesCompanion toCompanion() =>
      CategoriesCompanion.insert(id: id, name: name, createdAt: createdAt);
}
