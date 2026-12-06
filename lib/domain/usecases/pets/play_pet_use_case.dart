import '../../../data/repositories/expedition_repository.dart';
import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/inventory_repository.dart';
import '../../../data/repositories/pet_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../models/item.dart';
import '../../models/pet.dart';
import '../../models/pet_status.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

class PlayPetUseCase {
  PlayPetUseCase({
    required this.petRepository,
    required this.inventoryRepository,
    required this.walletRepository,
    required this.clockRepository,
    required this.expeditionRepository,
    this.onPlaySucceeded,
  });

  final PetRepository petRepository;
  final InventoryRepository inventoryRepository;
  final WalletRepository walletRepository;
  final GameClockRepository clockRepository;
  final ExpeditionRepository expeditionRepository;
  final Future<void> Function()? onPlaySucceeded;

  Future<ActionResult<Pet>> execute() async {
    final pet = petRepository.activePet;
    if (pet == null) {
      return const ActionRejected('Belum ada peliharaan aktif');
    }

    if (expeditionRepository.isPetOnExpedition(pet.id)) {
      return const ActionRejected(AppMessages.onExpedition);
    }

    if (pet.status == PetStatus.sakit) {
      return const ActionRejected(AppMessages.petSick);
    }

    if (pet.energy < GameRules.playMinEnergy) {
      return const ActionRejected(AppMessages.tooTired);
    }

    final hasBola = inventoryRepository.hasItem(Item.bola.id);
    final happinessGain = hasBola
        ? GameRules.playHappinessGainWithBola
        : GameRules.playHappinessGain;
    final coinsEarned = pet.stage.playCoins;

    final updatedPet = pet.copyWith(
      happiness: pet.happiness + happinessGain,
      energy: pet.energy - GameRules.playEnergyCost,
      hunger: pet.hunger + GameRules.playHungerGain,
      carePoints: pet.carePoints + GameRules.carePointsPerAction,
    );

    await petRepository.updatePet(updatedPet);
    await walletRepository.addTransaction(
      hour: clockRepository.currentHour,
      amount: coinsEarned,
      description: AppMessages.txPlay,
    );

    await onPlaySucceeded?.call();

    return ActionSuccess(updatedPet);
  }
}