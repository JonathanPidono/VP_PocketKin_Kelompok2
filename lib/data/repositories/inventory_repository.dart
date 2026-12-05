import 'package:flutter/foundation.dart';
import '../../domain/models/inventory_entry.dart';
import '../../domain/models/item.dart';

abstract interface class InventoryRepository implements Listenable {
  List<InventoryEntry> get entries;

  int get totalItemCount;

  bool get isFull;

  bool hasItem(String itemId);

  int quantityOf(String itemId);

  InventoryEntry? findEntry(String itemId);

  Future<void> load();

  Future<void> addItem(Item item, int quantity);

  Future<bool> consumeItem(String itemId, {int quantity = 1});
}