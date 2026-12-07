import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/inventory_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../models/item.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

class BuyItemUseCase {
  BuyItemUseCase({required ShopRepository shopRepository, required InventoryRepository inventoryRepository, required WalletRepository walletRepository, required GameClockRepository gameClockRepository,})  
  : _shopRepository = shopRepository, _inventoryRepository = inventoryRepository, _walletRepository = walletRepository, _gameClockRepository = gameClockRepository;

  final ShopRepository _shopRepository;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final GameClockRepository _gameClockRepository;

  bool _isPurchasing = false;

  bool get isPurchasing => _isPurchasing;

  int effectiveUnitPrice(Item item) => item.price;

  Future<ActionResult<void>> execute({
    required Item item,
    required int quantity,
  }) async {
    if (_isPurchasing) {
      return const ActionRejected(AppMessages.shopBusy);
    }

    if (quantity < GameRules.minBuyQuantity ||
        quantity > GameRules.maxBuyQuantity) {
      return const ActionRejected(AppMessages.shopBusy);
    }


    if (item.id == Item.bola.id &&
        (quantity > GameRules.maxBolaOwned ||
            _inventoryRepository.hasItem(Item.bola.id))) {
      return const ActionRejected(AppMessages.maxOneBola);
    }

    final unitPrice = effectiveUnitPrice(item);
    final totalCost = unitPrice * quantity;
    if (!_walletRepository.canAfford(totalCost)) {
      return const ActionRejected(AppMessages.insufficientCoins);
    }

    if (_inventoryRepository.totalItemCount + quantity >
        GameRules.maxInventoryCapacity) {
      return const ActionRejected(AppMessages.inventoryFull);
    }

    _isPurchasing = true;
    try {
      await _shopRepository.purchaseItem(item.id, quantity);
    } catch (_) {
      return const ActionRejected(AppMessages.shopBusy);
    } finally {
      _isPurchasing = false;
    }

    final paid = await _walletRepository.addTransaction(
      hour: _gameClockRepository.currentHour,
      amount: -totalCost,
      description: AppMessages.txBuy(item.name, quantity),
    );
    if (!paid) {
      return const ActionRejected(AppMessages.insufficientCoins);
    }

    await _inventoryRepository.addItem(item, quantity);
    return const ActionSuccess();
  }
}