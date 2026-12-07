import 'package:flutter/foundation.dart';
import '../../domain/models/inventory_entry.dart';
import '../../domain/models/item.dart';
import '../../domain/rules/game_rules.dart';
import '../services/storage_service.dart';
import 'inventory_repository.dart';

class LocalInventoryRepository extends ChangeNotifier
    implements InventoryRepository {
  LocalInventoryRepository(this._storage) {
    _resetToInitialState();
  }

  final StorageService _storage;
  final List<InventoryEntry> _entries = [];

  @override
  List<InventoryEntry> get entries => List.unmodifiable(_entries);

  @override
  int get totalItemCount =>
      _entries.fold<int>(0, (sum, entry) => sum + entry.quantity);

  @override
  bool get isFull => totalItemCount >= GameRules.maxInventoryCapacity;

  @override
  bool hasItem(String itemId) => quantityOf(itemId) > 0;

  @override
  int quantityOf(String itemId) => findEntry(itemId)?.quantity ?? 0;

  @override
  InventoryEntry? findEntry(String itemId) {
    for (final entry in _entries) {
      if (entry.item.id == itemId) return entry;
    }
    return null;
  }

  @override
  Future<void> load() async {
    final rawList = _storage.readJsonList(StorageKeys.inventory);
    _entries.clear();

    if (rawList != null) {
      for (final raw in rawList) {
        final entry = InventoryEntry.fromJson(raw);
        if (entry.quantity > 0) {
          _entries.add(entry);
        }
      }
    } else {
      _resetToInitialState();
      await _persist();
    }

    notifyListeners();
  }

  @override
  Future<void> addItem(Item item, int quantity) async {
    if (quantity <= 0) return;

    if (item.id == Item.bola.id &&
        quantityOf(Item.bola.id) + quantity > GameRules.maxBolaOwned) {
      throw StateError('Bola melebihi batas maksimal (${GameRules.maxBolaOwned}).');
    }
    if (totalItemCount + quantity > GameRules.maxInventoryCapacity) {
      throw StateError(
        'Kapasitas tas melebihi batas maksimal (${GameRules.maxInventoryCapacity}).',
      );
    }

    final index = _entries.indexWhere((e) => e.item.id == item.id);
    if (index == -1) {
      _entries.add(InventoryEntry(item: item, quantity: quantity));
    } else {
      final current = _entries[index];
      _entries[index] = current.copyWith(quantity: current.quantity + quantity);
    }

    await _persist();
    notifyListeners();
  }

  @override
  Future<bool> consumeItem(String itemId, {int quantity = 1}) async {
    if (quantity <= 0) return false;

    final index = _entries.indexWhere((e) => e.item.id == itemId);
    if (index == -1) return false;

    final current = _entries[index];
    if (current.quantity < quantity) return false;

    final remaining = current.quantity - quantity;
    if (remaining == 0) {
      _entries.removeAt(index);
    } else {
      _entries[index] = current.copyWith(quantity: remaining);
    }

    await _persist();
    notifyListeners();
    return true;
  }

  void _resetToInitialState() {
    _entries
      ..clear()
      ..add(
        const InventoryEntry(
          item: Item.biskuit,
          quantity: GameRules.initialBiskuitCount,
        ),
      );
  }

  Future<void> _persist() async {
    await _storage.writeJsonList(
      StorageKeys.inventory,
      _entries.map((e) => e.toJson()).toList(),
    );
  }
}