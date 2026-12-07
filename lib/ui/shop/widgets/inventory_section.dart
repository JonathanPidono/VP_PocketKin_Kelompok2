import 'package:flutter/material.dart';
import '../../../domain/models/inventory_entry.dart';
import '../../../domain/models/item.dart';

class InventorySection extends StatelessWidget {
  const InventorySection({
    super.key,
    required this.entries,
    required this.totalCount,
    required this.maxCapacity,
    required this.sellPriceOf,
    required this.onSell,
  });

  final List<InventoryEntry> entries;
  final int totalCount;
  final int maxCapacity;
  final int Function(Item item) sellPriceOf;
  final void Function(String itemId) onSell;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Chip(
              label: Text('$totalCount/$maxCapacity'),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Tas masih kosong.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ...entries.map((entry) {
            final sellPrice = sellPriceOf(entry.item);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${entry.item.name} ×${entry.quantity}'),
                subtitle: Text('Jual 1 item: +$sellPrice Koin'),
                trailing: OutlinedButton(
                  onPressed: () => onSell(entry.item.id),
                  child: const Text('Jual'),
                ),
              ),
            );
          }),
      ],
    );
  }
}