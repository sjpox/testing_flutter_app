import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock_movement.freezed.dart';

enum StockDirection { inbound, outbound }

/// Why stock changed. Each reason implies a direction, so the user picks a
/// reason and a positive quantity, and the sign is derived for them.
enum StockReason {
  initial('Opening stock', StockDirection.inbound),
  purchase('Purchase / restock', StockDirection.inbound),
  customerReturn('Customer return', StockDirection.inbound),
  countGain('Count correction (+)', StockDirection.inbound),
  sale('Sale', StockDirection.outbound),
  damaged('Damaged / lost', StockDirection.outbound),
  countLoss('Count correction (−)', StockDirection.outbound);

  const StockReason(this.label, this.direction);

  final String label;
  final StockDirection direction;

  /// Reasons a user can pick manually (opening stock is set on create).
  static List<StockReason> selectable(StockDirection direction) => values
      .where((r) => r != StockReason.initial && r.direction == direction)
      .toList();
}

@freezed
abstract class StockMovement with _$StockMovement {
  const StockMovement._();

  const factory StockMovement({
    required String id,
    required String itemId,

    /// Positive for stock in, negative for stock out.
    required int delta,
    required StockReason reason,
    String? note,
    required DateTime createdAt,
  }) = _StockMovement;

  bool get isInbound => delta > 0;
}
