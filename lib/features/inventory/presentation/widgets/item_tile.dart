import 'package:material_ui/material_ui.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/presentation/widgets/stock_badge.dart';

class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    this.categoryName,
    required this.onTap,
  });

  final Item item;
  final String? categoryName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = stockStatusLabel(item);
    final subtitle = [item.sku, ?categoryName, ?status].join(' · ');

    return ListTile(
      onTap: onTap,
      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: StockBadge(item: item),
    );
  }
}
