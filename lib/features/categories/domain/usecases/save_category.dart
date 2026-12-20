import 'package:inventory_app/core/error/failure.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/core/utils/clock_and_ids.dart';
import 'package:inventory_app/features/categories/domain/entities/item_category.dart';
import 'package:inventory_app/features/categories/domain/repositories/category_repository.dart';

/// Creates a category, or renames one when [id] is given.
class SaveCategory {
  SaveCategory(
    this._repository, {
    required this._newId,
    required this._now,
  });

  final CategoryRepository _repository;
  final IdGenerator _newId;
  final Clock _now;

  static const maxLength = 100;

  Future<Result<void>> call({String? id, required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure('Category name is required.'));
    }
    if (trimmed.length > maxLength) {
      return const Err(
        ValidationFailure(
          'Category name must be at most $maxLength characters.',
        ),
      );
    }

    if (id != null) return _repository.rename(id, trimmed);

    return _repository.create(
      ItemCategory(id: _newId(), name: trimmed, createdAt: _now()),
    );
  }
}
