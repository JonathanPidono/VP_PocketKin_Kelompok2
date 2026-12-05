import '../../domain/models/item.dart';

abstract interface class ShopRepository {
  Future<List<Item>> fetchCatalog();

  Future<void> purchaseItem(String itemId, int quantity);
}