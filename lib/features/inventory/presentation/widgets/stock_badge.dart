import 'package:material_ui/material_ui.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';

/// Quantity with a colour that signals out-of-stock / low-stock / healthy.
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (item) {
      Item(isOutOfStock: true) => (
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      Item(isLowStock: true) => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      _ => (colors.secondaryContainer, colors.onSecondaryContainer),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${item.quantity} ${item.unit}',
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: foreground),
      ),
    );
  }
}

/// Short status label, or `null` when stock is healthy.
String? stockStatusLabel(Item item) => switch (item) {
  Item(isOutOfStock: true) => 'Out of stock',
  Item(isLowStock: true) => 'Low stock',
  _ => null,
};
