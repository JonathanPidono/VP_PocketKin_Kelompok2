import '../../../data/repositories/expedition_repository.dart';
import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/inventory_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../models/item.dart';
import '../../models/pending_reward.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import 'achievement_tracker.dart';

class ClaimRewardOutcome {
  const ClaimRewardOutcome({
    required this.coins,
    this.item,
    this.convertedToCoins = 0,
  });

  final int coins;
  final Item? item;
  final int convertedToCoins;
}

class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required this._expeditionRepository,
    required this._walletRepository,
    required this._inventoryRepository,
    required this._clockRepository,
    required this._achievementTracker,
  });

  final ExpeditionRepository _expeditionRepository;
  final WalletRepository _walletRepository;
  final InventoryRepository _inventoryRepository;
  final GameClockRepository _clockRepository;
  final AchievementTracker _achievementTracker;
  final Set<String> _claimingIds = {};

  Future<ActionResult<ClaimRewardOutcome>> call(
    PendingReward pendingReward,
  ) async {
    if (_claimingIds.contains(pendingReward.id)) {
      return const ActionRejected(AppMessages.claimRewardFailed);
    }

    final stillPending = _expeditionRepository.pendingRewards.any(
      (r) => r.id == pendingReward.id,
    );
    if (!stillPending) {
      return const ActionRejected(AppMessages.claimRewardFailed);
    }

    _claimingIds.add(pendingReward.id);
    try {
      final ({int coins, String? itemId}) serverReward;
      try {
        serverReward = await _expeditionRepository.claimRewardFromServer(
          pendingReward.destinationId,
        );
      } catch (_) {
        return const ActionRejected(AppMessages.claimRewardFailed);
      }

      final currentHour = _clockRepository.currentHour;

      await _walletRepository.addTransaction(
        hour: currentHour,
        amount: serverReward.coins,
        description: AppMessages.txExpeditionReward(
          pendingReward.destinationName,
        ),
      );

      Item? receivedItem;
      int convertedCoins = 0;

      if (serverReward.itemId != null) {
        receivedItem = Item.defaultById(serverReward.itemId!);
        if (receivedItem != null) {
          if (_inventoryRepository.isFull) {
            convertedCoins = GameRules.sellPriceOf(receivedItem.price);
            await _walletRepository.addTransaction(
              hour: currentHour,
              amount: convertedCoins,
              description: AppMessages.txRewardFullBag,
            );
          } else {
            await _inventoryRepository.addItem(receivedItem, 1);
          }
        }
      }

      await _expeditionRepository.markRewardClaimed(pendingReward.id);
      await _achievementTracker.onExpeditionRewardClaimed();

      return ActionSuccess(
        ClaimRewardOutcome(
          coins: serverReward.coins,
          item: receivedItem,
          convertedToCoins: convertedCoins,
        ),
      );
    } finally {
      _claimingIds.remove(pendingReward.id);
    }
  }
}

