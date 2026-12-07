import 'package:flutter/material.dart';
import '../../../domain/models/item.dart';

/// Kartu 1 item katalog di ShopScreen (UI-03) — selaras gaya kartu Ekspedisi.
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
        ItemType.food => 'Efek: Hunger -${item.hungerRestore}',
        ItemType.medicine => 'Efek: Sembuhkan Sakit (Hunger -30, Happiness +30)',
        ItemType.supplement => 'Efek: Energy +40 (1x per pet per hari)',
        ItemType.toy => 'Efek: Bonus Main (tidak habis, maks. 1)',
      };

  IconData _itemIcon(ItemType type) => switch (type) {
        ItemType.food => Icons.restaurant,
        ItemType.medicine => Icons.medication,
        ItemType.supplement => Icons.bolt,
        ItemType.toy => Icons.sports_soccer,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final totalPrice = unitPrice * quantity;
    final hasDiscount = unitPrice < item.price;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _itemIcon(item.type),
                  color: colorScheme.primary,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (hasDiscount) ...[
                  Text(
                    '${item.price}',
                    style: textTheme.bodySmall?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: hasDiscount
                        ? Colors.orange.shade50
                        : Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$unitPrice koin',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: hasDiscount
                          ? Colors.orange.shade900
                          : Colors.teal.shade800,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              _effectLabel(item),
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Total: $totalPrice koin ($quantity × $unitPrice)',
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.orange.shade800,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: isAnyPurchasing || quantity <= minQuantity
                            ? null
                            : onDecrement,
                        icon: const Icon(Icons.remove, size: 18),
                        visualDensity: VisualDensity.compact,
                      ),
                      SizedBox(
                        width: 28,
                        child: Text(
                          '$quantity',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: isAnyPurchasing || quantity >= maxQuantity
                            ? null
                            : onIncrement,
                        icon: const Icon(Icons.add, size: 18),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: isAnyPurchasing ? null : onBuy,
                  icon: isThisItemPurchasing
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.shopping_bag_outlined, size: 18),
                  label: Text('Beli ($totalPrice)'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}