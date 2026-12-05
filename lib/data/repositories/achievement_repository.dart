import 'package:flutter/foundation.dart';
import '../../domain/models/achievement.dart';

abstract interface class AchievementRepository implements Listenable {
  List<Achievement> get achievements;
  Achievement? get latestUnlocked;
  bool isUnlocked(AchievementId id);
  Future<void> load();
  Future<Achievement?> unlock(AchievementId id, int hour);
  void dismissBanner();
}
