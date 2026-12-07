import 'package:flutter/foundation.dart';

import '../../data/repositories/achievement_repository.dart';
import '../../domain/models/achievement.dart';

class AchievementViewModel extends ChangeNotifier {
  AchievementViewModel({required this._achievementRepository}) {
    _achievementRepository.addListener(_onSourceChanged);
  }

  final AchievementRepository _achievementRepository;

  List<Achievement> get achievements => _achievementRepository.achievements;

  Achievement? get latestUnlocked => _achievementRepository.latestUnlocked;

  int get unlockedCount =>
      _achievementRepository.achievements.where((a) => a.isUnlocked).length;

  int get totalCount => _achievementRepository.achievements.length;

  void dismissBanner() {
    _achievementRepository.dismissBanner();
  }

  void _onSourceChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _achievementRepository.removeListener(_onSourceChanged);
    super.dispose();
  }
}
