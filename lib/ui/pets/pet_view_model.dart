import 'package:flutter/foundation.dart';

import '../../data/repositories/expedition_repository.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../data/repositories/pet_repository.dart';
import '../../domain/models/expedition.dart';
import '../../domain/models/inventory_entry.dart';
import '../../domain/models/pet.dart';
import '../../domain/results/action_result.dart';
import '../../domain/rules/game_rules.dart';
import '../../domain/usecases/pets/adopt_pet_use_case.dart';
import '../../domain/usecases/pets/advance_time_use_case.dart';
import '../../domain/usecases/pets/feed_pet_use_case.dart';
import '../../domain/usecases/pets/play_pet_use_case.dart';
import '../../domain/usecases/pets/sleep_pet_use_case.dart';

class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required this.petRepository,
    required this.inventoryRepository,
    required this.expeditionRepository,
    required this.advanceTimeUseCase,
    required this.feedPetUseCase,
    required this.playPetUseCase,
    required this.sleepPetUseCase,
    required this.adoptPetUseCase,
  }) {
    petRepository.addListener(_onDependencyChanged);
    inventoryRepository.addListener(_onDependencyChanged);
    expeditionRepository.addListener(_onDependencyChanged);
  }

  final PetRepository petRepository;
  final InventoryRepository inventoryRepository;
  final ExpeditionRepository expeditionRepository;
  final AdvanceTimeUseCase advanceTimeUseCase;
  final FeedPetUseCase feedPetUseCase;
  final PlayPetUseCase playPetUseCase;
  final SleepPetUseCase sleepPetUseCase;
  final AdoptPetUseCase adoptPetUseCase;

  final List<String> _feedbackMessages = [];
  bool _isBusy = false;

  List<Pet> get pets => petRepository.pets;
  String? get activePetId => petRepository.activePetId;
  Pet? get activePet => petRepository.activePet;
  bool get hasInitializedFirstPet => petRepository.hasInitializedFirstPet;
  bool get needsFreeAdoption => hasInitializedFirstPet && pets.isEmpty;
  bool get canAdoptMore => pets.length < GameRules.maxPets;
  bool get isBusy => _isBusy;

  List<InventoryEntry> get inventoryEntries => inventoryRepository.entries;

  int itemQuantity(String itemId) => inventoryRepository.quantityOf(itemId);

  Set<String> get expeditionPetIds =>
      expeditionRepository.activeExpeditions.map((e) => e.petId).toSet();

  Expedition? get activePetExpedition {
    final pet = activePet;
    if (pet == null) return null;
    return expeditionRepository.activeExpeditionForPet(pet.id);
  }

  bool get isActivePetOnExpedition => activePetExpedition != null;

  String get activePetActivityLabel {
    final expedition = activePetExpedition;
    if (expedition != null) {
      return 'Sedang ekspedisi sampai Jam ${expedition.endHour}';
    }
    return 'Di rumah';
  }

  List<String> get feedbackMessages => List.unmodifiable(_feedbackMessages);

  List<String> consumeFeedbackMessages() {
    if (_feedbackMessages.isEmpty) return const [];
    final copy = List<String>.of(_feedbackMessages);
    _feedbackMessages.clear();
    return copy;
  }

  Future<void> selectPet(String petId) async {
    try {
      await petRepository.selectPet(petId);
    } catch (_) {
      _pushMessage('Gagal memilih peliharaan');
    }
  }

  Future<bool> adoptPet(String name) async {
    if (_isBusy) return false;
    _setBusy(true);
    try {
      final result = await adoptPetUseCase.execute(name);
      return switch (result) {
        ActionSuccess<Pet>() => true,
        ActionRejected<Pet>(:final message) => () {
            _pushMessage(message);
            return false;
          }(),
      };
    } catch (_) {
      _pushMessage('Gagal mengadopsi peliharaan');
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> feedPet(String itemId) async {
    if (_isBusy) return false;
    _setBusy(true);
    try {
      final result = await feedPetUseCase.execute(itemId);
      return switch (result) {
        ActionSuccess<Pet>() => true,
        ActionRejected<Pet>(:final message) => () {
            _pushMessage(message);
            return false;
          }(),
      };
    } catch (_) {
      _pushMessage('Gagal memberi item ke peliharaan');
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> playWithActivePet() async {
    if (_isBusy) return false;
    _setBusy(true);
    try {
      final result = await playPetUseCase.execute();
      return switch (result) {
        ActionSuccess<Pet>() => true,
        ActionRejected<Pet>(:final message) => () {
            _pushMessage(message);
            return false;
          }(),
      };
    } catch (_) {
      _pushMessage('Gagal bermain dengan peliharaan');
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> sleepActivePet() async {
    if (_isBusy) return false;
    _setBusy(true);
    try {
      final result = await sleepPetUseCase.execute();
      return switch (result) {
        ActionSuccess<List<String>>(:final data) => () {
            _pushAllMessages(data);
            return true;
          }(),
        ActionRejected<List<String>>(:final message) => () {
            _pushMessage(message);
            return false;
          }(),
      };
    } catch (_) {
      _pushMessage('Gagal menidurkan peliharaan');
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> skipOneHour() async {
    if (_isBusy) return;
    _setBusy(true);
    try {
      final result = await advanceTimeUseCase.execute();
      switch (result) {
        case ActionSuccess<List<String>>(:final data):
          _pushAllMessages(data);
        case ActionRejected<List<String>>(:final message):
          _pushMessage(message);
      }
    } catch (_) {
      _pushMessage('Gagal memajukan waktu');
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  void _pushMessage(String message) {
    _feedbackMessages.add(message);
    notifyListeners();
  }

  void _pushAllMessages(List<String>? messages) {
    if (messages == null || messages.isEmpty) return;
    _feedbackMessages.addAll(messages);
    notifyListeners();
  }

  void _onDependencyChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    petRepository.removeListener(_onDependencyChanged);
    inventoryRepository.removeListener(_onDependencyChanged);
    expeditionRepository.removeListener(_onDependencyChanged);
    super.dispose();
  }
}