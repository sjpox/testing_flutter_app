import 'package:material_ui/material_ui.dart';
import 'package:inventory_app/core/utils/formatters.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';

class MovementTile extends StatelessWidget {
  const MovementTile({super.key, required this.movement});

  final StockMovement movement;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = movement.isInbound ? colors.primary : colors.error;
    final note = movement.note;

    return ListTile(
      leading: Icon(
        movement.isInbound ? Icons.south_west : Icons.north_east,
        color: color,
      ),
      title: Text(movement.reason.label),
      subtitle: Text(
        [Formatters.dateTime(movement.createdAt), ?note].join('\n'),
      ),
      isThreeLine: note != null,
      trailing: Text(
        Formatters.signed(movement.delta),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
