import '../../../data/repositories/achievement_repository.dart';
import '../../../data/repositories/expedition_repository.dart';
import '../../../data/repositories/game_clock_repository.dart';
import '../../../data/repositories/pet_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../models/achievement.dart';
import '../../models/pet.dart';
import '../../models/pet_stage.dart';
import '../../models/pet_status.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

class AchievementTracker {
  AchievementTracker({
    required this._achievementRepository,
    required this._petRepository,
    required this._expeditionRepository,
    required this._walletRepository,
    required this._clockRepository,
  }) {
    _walletRepository.addListener(_onWalletChanged);
  }

  final AchievementRepository _achievementRepository;
  final PetRepository _petRepository;
  final ExpeditionRepository _expeditionRepository;
  final WalletRepository _walletRepository;
  final GameClockRepository _clockRepository;

  bool _isEvaluatingJuragan = false;

  void _onWalletChanged() {
    if (_isEvaluatingJuragan) return;
    if (_achievementRepository.isUnlocked(AchievementId.juragan)) return;
    if (_walletRepository.balance >= GameRules.juraganMinBalance) {
      evaluateJuragan();
    }
  }

  Future<void> onFeedCompleted({required bool curedSickPet}) async {
    await _unlockAndReward(AchievementId.sahabatPertama);

    if (curedSickPet) {
      await _unlockAndReward(AchievementId.dokterHewan);
    }

    await _evaluateTumbuhDewasa();
  }

  Future<void> onFeedSuccess({
    required Pet petAfterFeed,
    required bool usedObatOnSickPet,
  }) async {
    await onFeedCompleted(
      curedSickPet: usedObatOnSickPet && petAfterFeed.status != PetStatus.sakit,
    );
  }

  Future<void> onPlaySuccess() async {
    await _evaluateTumbuhDewasa();
    await evaluateJuragan();
  }

  Future<void> onTimeAdvanced() async {
    await _evaluateTumbuhDewasa();
    await evaluateJuragan();
  }

  Future<void> onPetAdopted() async {
    if (_petRepository.pets.length >= GameRules.maxPets) {
      await _unlockAndReward(AchievementId.keluargaBesar);
    }
  }

  Future<void> onExpeditionRewardClaimed() async {
    if (_expeditionRepository.claimedCount >= GameRules.penjelajahTargetClaims) {
      await _unlockAndReward(AchievementId.penjelajah);
    }
    await evaluateJuragan();
  }

  Future<void> evaluateJuragan() async {
    if (_isEvaluatingJuragan) return;
    if (_achievementRepository.isUnlocked(AchievementId.juragan)) return;
    if (_walletRepository.balance < GameRules.juraganMinBalance) return;

    _isEvaluatingJuragan = true;
    try {
      await _unlockAndReward(AchievementId.juragan);
    } finally {
      _isEvaluatingJuragan = false;
    }
  }

  Future<void> _evaluateTumbuhDewasa() async {
    if (_achievementRepository.isUnlocked(AchievementId.tumbuhDewasa)) return;
    final hasAdult = _petRepository.pets.any((p) => p.stage == PetStage.dewasa);
    if (hasAdult) {
      await _unlockAndReward(AchievementId.tumbuhDewasa);
    }
  }

  Future<void> _unlockAndReward(AchievementId id) async {
    final hour = _clockRepository.currentHour;
    final unlocked = await _achievementRepository.unlock(id, hour);
    if (unlocked == null) return;

    await _walletRepository.addTransaction(
      hour: hour,
      amount: unlocked.rewardCoins,
      description: AppMessages.txAchievement(unlocked.name),
    );

    if (id != AchievementId.juragan) {
      await evaluateJuragan();
    }
  }

  void dispose() {
    _walletRepository.removeListener(_onWalletChanged);
  }
}
