import 'package:freezed_annotation/freezed_annotation.dart';

part 'item.freezed.dart';

@freezed
abstract class Item with _$Item {
  const Item._();

  const factory Item({
    required String id,
    required String name,
    required String sku,
    String? categoryId,
    @Default('pcs') String unit,
    @Default(0) int quantity,
    @Default(0) int lowStockThreshold,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Item;

  bool get isOutOfStock => quantity == 0;
  bool get isLowStock => quantity <= lowStockThreshold;
}
