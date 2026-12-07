import '../../../data/repositories/expedition_repository.dart';
import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/pet_repository.dart';
import '../../models/destination.dart';
import '../../models/expedition.dart';
import '../../models/pet.dart';
import '../../models/pet_stage.dart';
import '../../models/pet_status.dart';
import '../../results/action_result.dart';
import '../../rules/messages.dart';

class StartExpeditionUseCase {
  StartExpeditionUseCase({
    required this._petRepository,
    required this._expeditionRepository,
    required this._clockRepository,
  });

  final PetRepository _petRepository;
  final ExpeditionRepository _expeditionRepository;
  final GameClockRepository _clockRepository;

  Future<ActionResult<Expedition>> call({
    required Pet pet,
    required Destination destination,
  }) async {
    if (_expeditionRepository.isPetOnExpedition(pet.id)) {
      return const ActionRejected(AppMessages.onExpedition);
    }

    if (!pet.stage.isAtLeast(destination.minStage)) {
      final message = switch (destination.minStage) {
        PetStage.dewasa => AppMessages.needAdultStage,
        PetStage.remaja || PetStage.bayi => AppMessages.needTeenStage,
      };
      return ActionRejected(message);
    }

    if (pet.status == PetStatus.sakit || pet.status == PetStatus.lapar) {
      return const ActionRejected(AppMessages.petMustBeHealthy);
    }

    if (pet.energy < destination.minEnergy) {
      return const ActionRejected(AppMessages.insufficientEnergy);
    }

    final startHour = _clockRepository.currentHour;
    final endHour = startHour + destination.durationHours;

    final updatedPet = pet.copyWith(
      energy: pet.energy - destination.energyCost,
    );

    final expedition = Expedition(
      id: 'exp_${pet.id}_${destination.id}_$startHour',
      petId: pet.id,
      petName: pet.name,
      destinationId: destination.id,
      destinationName: destination.name,
      startHour: startHour,
      endHour: endHour,
    );

    await _petRepository.updatePet(updatedPet);
    await _expeditionRepository.startExpedition(expedition);

    return ActionSuccess(expedition);
  }
}

