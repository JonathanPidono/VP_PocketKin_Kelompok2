import '../../../data/repositories/expedition_repository.dart';
import '../../../data/repositories/pet_repository.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import 'advance_time_use_case.dart';

class SleepPetUseCase {
  SleepPetUseCase({
    required this.petRepository,
    required this.expeditionRepository,
    required this.advanceTimeUseCase,
  });

  final PetRepository petRepository;
  final ExpeditionRepository expeditionRepository;
  final AdvanceTimeUseCase advanceTimeUseCase;

  Future<ActionResult<List<String>>> execute() async {
    final pet = petRepository.activePet;
    if (pet == null) {
      return const ActionRejected('Belum ada peliharaan aktif');
    }

    if (expeditionRepository.isPetOnExpedition(pet.id)) {
      return const ActionRejected(AppMessages.onExpedition);
    }

    if (pet.energy >= GameRules.sleepMaxEnergyAllowed) {
      return const ActionRejected(AppMessages.notSleepy);
    }

    return advanceTimeUseCase.execute(
      hours: GameRules.sleepHours,
      sleepingPetId: pet.id,
    );
  }
}