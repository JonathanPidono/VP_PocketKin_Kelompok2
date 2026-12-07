import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/pet_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../models/pet.dart';
import '../../models/pet_stage.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

class AdoptPetUseCase {
  AdoptPetUseCase({
    required this.petRepository,
    required this.walletRepository,
    required this.clockRepository,
    this.onAdoptSucceeded,
    this.idGenerator,
  });

  final PetRepository petRepository;
  final WalletRepository walletRepository;
  final GameClockRepository clockRepository;
  final Future<void> Function()? onAdoptSucceeded;
  final String Function()? idGenerator;

  Future<ActionResult<Pet>> execute(String rawName) async {
    final name = rawName.trim();

    if (name.length < GameRules.minPetNameLength ||
        name.length > GameRules.maxPetNameLength) {
      return const ActionRejected('Nama peliharaan harus 1-12 karakter');
    }

    if (petRepository.pets.isEmpty) {
      final firstPet = Pet.initial(id: _generatePetId(), name: name);
      await petRepository.addPet(firstPet);
      await onAdoptSucceeded?.call();
      return ActionSuccess(firstPet);
    }

    if (petRepository.pets.length >= GameRules.maxPets) {
      return const ActionRejected(AppMessages.maxPetsReached);
    }

    final hasTeenOrAdult = petRepository.pets.any(
      (pet) => pet.stage.isAtLeast(PetStage.remaja),
    );
    if (!hasTeenOrAdult) {
      return const ActionRejected(AppMessages.needTeenPet);
    }

    if (!walletRepository.canAfford(GameRules.adoptCostCoins)) {
      return const ActionRejected(AppMessages.insufficientCoins);
    }

    if (petRepository.isNameTaken(name)) {
      return const ActionRejected('Nama peliharaan sudah digunakan');
    }

    final paid = await walletRepository.addTransaction(
      hour: clockRepository.currentHour,
      amount: -GameRules.adoptCostCoins,
      description: AppMessages.txAdopt(name),
    );
    if (!paid) {
      return const ActionRejected(AppMessages.insufficientCoins);
    }

    final newPet = Pet.initial(id: _generatePetId(), name: name);
    await petRepository.addPet(newPet);

    await onAdoptSucceeded?.call();

    return ActionSuccess(newPet);
  }

  String _generatePetId() {
    if (idGenerator != null) return idGenerator!();

    var seq = petRepository.pets.length + 1;
    var candidate = 'pet_${DateTime.now().microsecondsSinceEpoch}_$seq';
    while (petRepository.findById(candidate) != null) {
      seq++;
      candidate = 'pet_${DateTime.now().microsecondsSinceEpoch}_$seq';
    }
    return candidate;
  }
}