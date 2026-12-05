import 'item.dart';

class InventoryEntry {
  const InventoryEntry({
    required this.item,
    required this.quantity,
  });

  final Item item;
  final int quantity;

  InventoryEntry copyWith({
    Item? item,
    int? quantity,
  }) {
    return InventoryEntry(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'item': item.toJson(),
        'quantity': quantity,
      };

  factory InventoryEntry.fromJson(Map<String, dynamic> json) {
    return InventoryEntry(
      item: Item.fromJson(json['item'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num).toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryEntry &&
          item == other.item &&
          quantity == other.quantity;

  @override
  int get hashCode => Object.hash(item, quantity);
}