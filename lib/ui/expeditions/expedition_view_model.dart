import 'package:flutter/foundation.dart';

import '../../data/repositories/expedition_repository.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/pet_repository.dart';
import '../../domain/models/destination.dart';
import '../../domain/models/expedition.dart';
import '../../domain/models/pending_reward.dart';
import '../../domain/models/pet.dart';
import '../../domain/results/action_result.dart';
import '../../domain/rules/messages.dart';
import '../../domain/usecases/expedition/claim_reward_use_case.dart';
import '../../domain/usecases/expedition/start_expedition_use_case.dart';

class ExpeditionViewModel extends ChangeNotifier {
  ExpeditionViewModel({
    required this._expeditionRepository,
    required this._petRepository,
    required this._clockRepository,
    required this._startExpeditionUseCase,
    required this._claimRewardUseCase,
  }) {
    _expeditionRepository.addListener(_onSourceChanged);
    _petRepository.addListener(_onSourceChanged);
    _clockRepository.addListener(_onSourceChanged);
  }

  final ExpeditionRepository _expeditionRepository;
  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;
  final StartExpeditionUseCase _startExpeditionUseCase;
  final ClaimRewardUseCase _claimRewardUseCase;

  List<Destination> _destinations = const [];
  bool _isLoadingDestinations = false;
  String? _destinationsError;

  String? _selectedPetId;
  bool _isDeparting = false;
  String? _claimingRewardId;

  String? _feedbackMessage;
  bool _isFeedbackError = false;

  List<Destination> get destinations => _destinations;
  bool get isLoadingDestinations => _isLoadingDestinations;
  String? get destinationsError => _destinationsError;

  List<Pet> get pets => _petRepository.pets;
  int get currentHour => _clockRepository.currentHour;
  List<Expedition> get activeExpeditions =>
      _expeditionRepository.activeExpeditions;
  List<PendingReward> get pendingRewards =>
      _expeditionRepository.pendingRewards;

  bool get isDeparting => _isDeparting;
  bool get isClaiming => _claimingRewardId != null;
  bool isClaimingReward(String rewardId) => _claimingRewardId == rewardId;
  bool isPetOnExpedition(String petId) =>
      _expeditionRepository.isPetOnExpedition(petId);

  String? get feedbackMessage => _feedbackMessage;
  bool get isFeedbackError => _isFeedbackError;

  Pet? get selectedPet {
    final allPets = _petRepository.pets;
    if (allPets.isEmpty) return null;

    if (_selectedPetId != null) {
      final found = _petRepository.findById(_selectedPetId!);
      if (found != null) return found;
    }
    return _petRepository.activePet ?? allPets.first;
  }

  void selectPet(String petId) {
    if (_selectedPetId == petId) return;
    _selectedPetId = petId;
    notifyListeners();
  }

  void clearFeedback() {
    _feedbackMessage = null;
    _isFeedbackError = false;
  }

  Future<void> loadDestinations() async {
    if (_isLoadingDestinations) return;

    _isLoadingDestinations = true;
    _destinationsError = null;
    notifyListeners();

    try {
      _destinations = await _expeditionRepository.fetchDestinations();
    } catch (_) {
      _destinationsError = AppMessages.expeditionUnavailable;
    } finally {
      _isLoadingDestinations = false;
      notifyListeners();
    }
  }

  Future<void> depart(Destination destination) async {
    final pet = selectedPet;
    if (_isDeparting || pet == null) return;

    _isDeparting = true;
    notifyListeners();

    try {
      final result = await _startExpeditionUseCase(
        pet: pet,
        destination: destination,
      );
      switch (result) {
        case ActionSuccess():
          _feedbackMessage =
              '${pet.name} berangkat ke ${destination.name}!';
          _isFeedbackError = false;
        case ActionRejected(:final message):
          _feedbackMessage = message;
          _isFeedbackError = true;
      }
    } finally {
      _isDeparting = false;
      notifyListeners();
    }
  }

  Future<void> claimReward(PendingReward reward) async {
    if (_claimingRewardId != null) return;

    _claimingRewardId = reward.id;
    notifyListeners();

    try {
      final result = await _claimRewardUseCase(reward);
      switch (result) {
        case ActionSuccess(:final data):
          if (data != null) {
            final parts = <String>['+${data.coins} koin'];
            if (data.item != null) {
              if (data.convertedToCoins > 0) {
                parts.add('+${data.convertedToCoins} koin (tas penuh)');
              } else {
                parts.add('+1 ${data.item!.name}');
              }
            }
            _feedbackMessage = 'Hadiah diklaim: ${parts.join(', ')}';
          } else {
            _feedbackMessage = 'Hadiah berhasil diklaim';
          }
          _isFeedbackError = false;
        case ActionRejected(:final message):
          _feedbackMessage = message;
          _isFeedbackError = true;
      }
    } finally {
      _claimingRewardId = null;
      notifyListeners();
    }
  }

  void _onSourceChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _expeditionRepository.removeListener(_onSourceChanged);
    _petRepository.removeListener(_onSourceChanged);
    _clockRepository.removeListener(_onSourceChanged);
    super.dispose();
  }
}
