import 'package:flutter/material.dart';
import '../../../domain/models/item.dart';

class CatalogItemTile extends StatelessWidget {
  const CatalogItemTile({
    super.key,
    required this.item,
    required this.unitPrice,
    required this.quantity,
    required this.minQuantity,
    required this.maxQuantity,
    required this.isAnyPurchasing,
    required this.isThisItemPurchasing,
    required this.onDecrement,
    required this.onIncrement,
    required this.onBuy,
  });

  final Item item;
  final int unitPrice;
  final int quantity;
  final int minQuantity;
  final int maxQuantity;
  final bool isAnyPurchasing;
  final bool isThisItemPurchasing;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onBuy;

  String _effectLabel(Item item) => switch (item.type) {
        ItemType.food => 'Hunger -${item.hungerRestore}',
        ItemType.medicine => 'Sembuhkan Sakit (Hunger -30, Happiness +30)',
        ItemType.supplement => 'Energy +40 (1x per pet per hari)',
        ItemType.toy => 'Bonus Main (tidak habis, maks. 1)',
      };

  @override
  Widget build(BuildContext context) {
    final totalPrice = unitPrice * quantity;
    final hasDiscount = unitPrice < item.price;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                if (hasDiscount) ...[
                  Text(
                    '${item.price}',
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  '$unitPrice Koin',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: hasDiscount ? Colors.green.shade700 : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _effectLabel(item),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                  ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton(
                  onPressed: isAnyPurchasing || quantity <= minQuantity
                      ? null
                      : onDecrement,
                  icon: const Icon(Icons.remove_circle_outline),
                  visualDensity: VisualDensity.compact,
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    '$quantity',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: isAnyPurchasing || quantity >= maxQuantity
                      ? null
                      : onIncrement,
                  icon: const Icon(Icons.add_circle_outline),
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                FilledButton(
                  onPressed: isAnyPurchasing ? null : onBuy,
                  child: isThisItemPurchasing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text('Beli ($totalPrice)'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}