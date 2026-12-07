import '../../domain/models/item.dart';
import '../services/shop_service.dart';
import 'shop_repository.dart';

class RemoteShopRepository implements ShopRepository {
  RemoteShopRepository(this._service);

  final ShopService _service;
  
  @override
  Future<List<Item>> fetchCatalog() async {
    final rawCatalog = await _service.fetchCatalog();
    return List.unmodifiable(rawCatalog.map(Item.fromJson));
  }

  @override
  Future<void> purchaseItem(String itemId, int quantity) async {
    await _service.purchase(itemId, quantity);
  }
}