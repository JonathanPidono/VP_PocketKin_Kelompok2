import 'package:flutter/foundation.dart';

import '../../data/repositories/achievement_repository.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/achievement.dart';

class StatusBarViewModel extends ChangeNotifier {
  StatusBarViewModel({
    required this._walletRepository,
    required this._clockRepository,
    required this._achievementRepository,
  }) {
    _walletRepository.addListener(_onSourceChanged);
    _clockRepository.addListener(_onSourceChanged);
    _achievementRepository.addListener(_onSourceChanged);
  }

  final WalletRepository _walletRepository;
  final GameClockRepository _clockRepository;
  final AchievementRepository _achievementRepository;

  int get coins => _walletRepository.balance;
  int get currentHour => _clockRepository.currentHour;
  int get currentDay => _clockRepository.currentDay;
  Achievement? get latestUnlocked => _achievementRepository.latestUnlocked;

  void dismissAchievementBanner() {
    _achievementRepository.dismissBanner();
  }

  void _onSourceChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _walletRepository.removeListener(_onSourceChanged);
    _clockRepository.removeListener(_onSourceChanged);
    _achievementRepository.removeListener(_onSourceChanged);
    super.dispose();
  }
}
