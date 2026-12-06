import '../../../data/repositories/expedition_repository.dart';
import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/pet_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../models/pet.dart';
import '../../models/pet_status.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

class AdvanceTimeUseCase {
  AdvanceTimeUseCase({
    required PetRepository petRepository,
    required GameClockRepository clockRepository,
    required WalletRepository walletRepository,
    required ExpeditionRepository expeditionRepository,
    Future<void> Function()? onEvaluateAchievements,
  })  : _petRepository = petRepository,
        _clockRepository = clockRepository,
        _walletRepository = walletRepository,
        _expeditionRepository = expeditionRepository,
        _onEvaluateAchievements = onEvaluateAchievements;

  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;
  final WalletRepository _walletRepository;
  final ExpeditionRepository _expeditionRepository;
  final Future<void> Function()? _onEvaluateAchievements;

  Future<ActionResult<List<String>>> execute({
    int hours = GameRules.skipHours,
    String? sleepingPetId,
  }) async {
    final runawayMessages = <String>[];

    for (var i = 0; i < hours; i++) {
      final newHour = await _clockRepository.advanceOneHour();

      final survivingPets = <Pet>[];

      for (final pet in _petRepository.pets) {
        final onExpedition = _expeditionRepository.isPetOnExpedition(pet.id);
        final isSleeping = pet.id == sleepingPetId;

        final statUpdatedPet = _applyHourlyStats(
          pet: pet,
          onExpedition: onExpedition,
          isSleeping: isSleeping,
        );

        final sickUpdatedPet = _updateSickCounter(
          pet: statUpdatedPet,
          onExpedition: onExpedition,
        );

        if (sickUpdatedPet.consecutiveSickHours >= GameRules.runawaySickHours) {
          runawayMessages.add(AppMessages.petRanAway(sickUpdatedPet.name));
        } else {
          survivingPets.add(sickUpdatedPet);
        }
      }

      await _petRepository.updateAllPets(survivingPets);

      if (newHour > 0 && newHour % GameRules.hoursPerDay == 0) {
        await _walletRepository.addTransaction(
          hour: newHour,
          amount: GameRules.dailyAllowanceCoins,
          description: AppMessages.txAllowance,
        );
      }

      await _expeditionRepository.completeFinishedExpeditions(newHour);
      await _onEvaluateAchievements?.call();
    }

    return ActionSuccess(runawayMessages);
  }

  Pet _applyHourlyStats({
    required Pet pet,
    required bool onExpedition,
    required bool isSleeping,
  }) {
    if (onExpedition) {
      return pet.copyWith(
        hunger: pet.hunger + GameRules.expeditionHungerPerHour,
        ageHours: pet.ageHours + 1,
      );
    }

    if (isSleeping) {
      return pet.copyWith(
        energy: pet.energy + GameRules.sleepEnergyPerHour,
        hunger: pet.hunger + GameRules.sleepHungerPerHour,
        ageHours: pet.ageHours + 1,
      );
    }

    return pet.copyWith(
      hunger: pet.hunger + GameRules.homeHungerPerHour,
      happiness: pet.happiness + GameRules.homeHappinessPerHour,
      energy: pet.energy + GameRules.homeEnergyPerHour,
      ageHours: pet.ageHours + 1,
    );
  }

  Pet _updateSickCounter({
    required Pet pet,
    required bool onExpedition,
  }) {
    if (onExpedition) return pet;

    final nextSickHours =
        pet.status == PetStatus.sakit ? pet.consecutiveSickHours + 1 : 0;

    return pet.copyWith(consecutiveSickHours: nextSickHours);
  }
}