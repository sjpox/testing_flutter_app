import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_category.freezed.dart';

// Named `ItemCategory` rather than `Category` to avoid clashing with
// Flutter's own `Category` annotation exported by foundation.dart.
@freezed
abstract class ItemCategory with _$ItemCategory {
  const factory ItemCategory({
    required String id,
    required String name,
    required DateTime createdAt,
  }) = _ItemCategory;
}
