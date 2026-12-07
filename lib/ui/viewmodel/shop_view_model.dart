import 'package:flutter/foundation.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../data/repositories/shop_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/inventory_entry.dart';
import '../../domain/models/item.dart';
import '../../domain/results/action_result.dart';
import '../../domain/rules/game_rules.dart';
import '../../domain/rules/messages.dart';
import '../../domain/usecases/shop/buy_item_use_case.dart';
import '../../domain/usecases/shop/sell_item_use_case.dart';

class ShopViewModel extends ChangeNotifier {
  ShopViewModel({
    required ShopRepository shopRepository,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    required GameClockRepository gameClockRepository,
    required BuyItemUseCase buyItemUseCase,
    required SellItemUseCase sellItemUseCase,
  })  : _shopRepository = shopRepository,
        _inventoryRepository = inventoryRepository,
        _walletRepository = walletRepository,
        _gameClockRepository = gameClockRepository,
        _buyItemUseCase = buyItemUseCase,
        _sellItemUseCase = sellItemUseCase {
    _inventoryRepository.addListener(_onDependencyChanged);
    _walletRepository.addListener(_onDependencyChanged);
    _gameClockRepository.addListener(_onDependencyChanged);
  }

  final ShopRepository _shopRepository;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final GameClockRepository _gameClockRepository;
  final BuyItemUseCase _buyItemUseCase;
  final SellItemUseCase _sellItemUseCase;

  List<Item> _catalog = const [];
  bool _isLoadingCatalog = false;
  bool _hasLoadedCatalog = false;
  String? _catalogError;

  bool _isPurchasing = false;
  String? _purchasingItemId;

  final Map<String, int> _selectedQuantities = {};

  List<Item> get catalog => _catalog;
  bool get isLoadingCatalog => _isLoadingCatalog;
  String? get catalogError => _catalogError;

  bool get isPurchasing => _isPurchasing;
  String? get purchasingItemId => _purchasingItemId;

  List<InventoryEntry> get inventoryEntries => _inventoryRepository.entries;
  int get inventoryCount => _inventoryRepository.totalItemCount;
  int get maxInventoryCapacity => GameRules.maxInventoryCapacity;
  int get currentBalance => _walletRepository.balance;

  int get minBuyQuantity => GameRules.minBuyQuantity;
  int get maxBuyQuantity => GameRules.maxBuyQuantity;

  int displayPriceOf(Item item) => _buyItemUseCase.effectiveUnitPrice(item);
  int sellPriceOf(Item item) => GameRules.sellPriceOf(item.price);

  int selectedQuantityFor(String itemId) =>
      _selectedQuantities[itemId] ?? GameRules.minBuyQuantity;

  void setQuantity(String itemId, int quantity) {
    final clamped = quantity.clamp(
      GameRules.minBuyQuantity,
      GameRules.maxBuyQuantity,
    );
    if (_selectedQuantities[itemId] == clamped) return;
    _selectedQuantities[itemId] = clamped;
    notifyListeners();
  }

  void incrementQuantity(String itemId) {
    setQuantity(itemId, selectedQuantityFor(itemId) + 1);
  }

  void decrementQuantity(String itemId) {
    setQuantity(itemId, selectedQuantityFor(itemId) - 1);
  }

  Future<void> loadCatalog({bool force = false}) async {
    if (_isLoadingCatalog) return;
    if (!force && _hasLoadedCatalog && _catalog.isNotEmpty) return;

    _isLoadingCatalog = true;
    _catalogError = null;
    notifyListeners();

    try {
      _catalog = await _shopRepository.fetchCatalog();
      _hasLoadedCatalog = true;
    } catch (_) {
      _catalogError = AppMessages.shopUnavailable;
    } finally {
      _isLoadingCatalog = false;
      notifyListeners();
    }
  }

  Future<ActionResult<void>?> buyItem(Item item) async {
    if (_isPurchasing) return null;

    final quantity = selectedQuantityFor(item.id);
    _isPurchasing = true;
    _purchasingItemId = item.id;
    notifyListeners();

    try {
      return await _buyItemUseCase.execute(
        item: item,
        quantity: quantity,
      );
    } finally {
      _isPurchasing = false;
      _purchasingItemId = null;
      notifyListeners();
    }
  }

  Future<ActionResult<int>> sellItem(String itemId) {
    return _sellItemUseCase.execute(itemId);
  }

  void _onDependencyChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _inventoryRepository.removeListener(_onDependencyChanged);
    _walletRepository.removeListener(_onDependencyChanged);
    _gameClockRepository.removeListener(_onDependencyChanged);
    super.dispose();
  }
}