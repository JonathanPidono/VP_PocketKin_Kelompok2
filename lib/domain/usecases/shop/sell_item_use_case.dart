import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/inventory_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

class SellItemUseCase {
  SellItemUseCase({required InventoryRepository inventoryRepository, required WalletRepository walletRepository, required GameClockRepository gameClockRepository,}) 
  : _inventoryRepository = inventoryRepository, _walletRepository = walletRepository, _gameClockRepository = gameClockRepository;

  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final GameClockRepository _gameClockRepository;

  Future<ActionResult<int>> execute(String itemId) async {
    final entry = _inventoryRepository.findEntry(itemId);
    if (entry == null || entry.quantity < 1) {
      return const ActionRejected(AppMessages.itemOutOfStock);
    }

    final consumed = await _inventoryRepository.consumeItem(itemId, quantity: 1);
    if (!consumed) {
      return const ActionRejected(AppMessages.itemOutOfStock);
    }

    final sellPrice = GameRules.sellPriceOf(entry.item.price);
    await _walletRepository.addTransaction(
      hour: _gameClockRepository.currentHour,
      amount: sellPrice,
      description: AppMessages.txSell(entry.item.name),
    );

    return ActionSuccess(sellPrice);
  }
}