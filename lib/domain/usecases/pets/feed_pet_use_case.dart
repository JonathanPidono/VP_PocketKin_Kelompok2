import '../../../data/repositories/expedition_repository.dart';
import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/inventory_repository.dart';
import '../../../data/repositories/pet_repository.dart';
import '../../models/item.dart';
import '../../models/pet.dart';
import '../../models/pet_status.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

class FeedPetUseCase {
  FeedPetUseCase({
    required this.petRepository,
    required this.inventoryRepository,
    required this.clockRepository,
    required this.expeditionRepository,
    this.onFeedSucceeded,
  });

  final PetRepository petRepository;
  final InventoryRepository inventoryRepository;
  final GameClockRepository clockRepository;
  final ExpeditionRepository expeditionRepository;
  final Future<void> Function({required bool curedSickPet})? onFeedSucceeded;

  Future<ActionResult<Pet>> execute(String itemId) async {
    final pet = petRepository.activePet;
    if (pet == null) {
      return const ActionRejected('Belum ada peliharaan aktif');
    }

    if (expeditionRepository.isPetOnExpedition(pet.id)) {
      return const ActionRejected(AppMessages.onExpedition);
    }

    final entry = inventoryRepository.findEntry(itemId);
    if (entry == null || entry.quantity <= 0) {
      return const ActionRejected(AppMessages.itemOutOfStock);
    }

    final item = entry.item;

    if (item.type == ItemType.toy) {
      return const ActionRejected('Bola tidak bisa dikonsumsi');
    }

    final isSick = pet.status == PetStatus.sakit;

    if (isSick && item.type != ItemType.medicine) {
      return const ActionRejected(AppMessages.sickNeedMedicine);
    }

    if (!isSick && item.type == ItemType.medicine) {
      return const ActionRejected(AppMessages.notSick);
    }

    if (item.type == ItemType.food &&
        pet.hunger < GameRules.feedFoodMinHunger) {
      return const ActionRejected(AppMessages.stillFull);
    }

    final currentDay = clockRepository.currentDay;
    if (item.type == ItemType.supplement && pet.lastVitaminDay == currentDay) {
      return const ActionRejected(AppMessages.vitaminAlreadyGiven);
    }

    final consumed = await inventoryRepository.consumeItem(itemId);
    if (!consumed) {
      return const ActionRejected(AppMessages.itemOutOfStock);
    }

    final updatedPet = switch (item.type) {
      ItemType.food => pet.copyWith(
          hunger: pet.hunger - item.hungerRestore,
          carePoints: pet.carePoints + GameRules.carePointsPerAction,
        ),
      ItemType.medicine => pet.copyWith(
          hunger: pet.hunger + GameRules.obatHungerDelta,
          happiness: pet.happiness + GameRules.obatHappinessDelta,
          carePoints: pet.carePoints + GameRules.carePointsPerAction,
        ),
      ItemType.supplement => pet.copyWith(
          energy: pet.energy + GameRules.vitaminEnergyDelta,
          carePoints: pet.carePoints + GameRules.carePointsPerAction,
          lastVitaminDay: currentDay,
        ),
      ItemType.toy => pet,
    };

    await petRepository.updatePet(updatedPet);

    final curedSickPet = isSick &&
        item.type == ItemType.medicine &&
        updatedPet.status != PetStatus.sakit;
    await onFeedSucceeded?.call(curedSickPet: curedSickPet);

    return ActionSuccess(updatedPet);
  }
}