import 'package:flutter/foundation.dart';

import '../../domain/models/achievement.dart';
import '../services/strorage_service.dart';
import 'achievement_repository.dart';

class LocalAchievementRepository extends ChangeNotifier
    implements AchievementRepository {
  LocalAchievementRepository({required this._storage});

  final StorageService _storage;

  List<Achievement> _achievements = Achievement.initialList();
  Achievement? _latestUnlocked;

  @override
  List<Achievement> get achievements => List.unmodifiable(_achievements);

  @override
  Achievement? get latestUnlocked => _latestUnlocked;

  @override
  bool isUnlocked(AchievementId id) =>
      _achievements.any((a) => a.id == id && a.isUnlocked);

  @override
  Future<void> load() async {
    final rawList = _storage.readJsonList(StorageKeys.achievements);
    if (rawList == null) {
      _achievements = Achievement.initialList();
    } else {
      final unlockedById = <String, int?>{
        for (final item in rawList)
          item['id'] as String: (item['unlockedAtHour'] as num?)?.toInt(),
      };
      _achievements = Achievement.initialList().map((achievement) {
        final hour = unlockedById[achievement.id.name];
        return hour == null
            ? achievement
            : achievement.copyWith(unlockedAtHour: hour);
      }).toList();
    }
    _latestUnlocked = null;
    notifyListeners();
  }

  @override
  Future<Achievement?> unlock(AchievementId id, int hour) async {
    final index = _achievements.indexWhere((a) => a.id == id);
    if (index == -1 || _achievements[index].isUnlocked) {
      return null;
    }

    final unlocked = _achievements[index].copyWith(unlockedAtHour: hour);
    _achievements = [
      ..._achievements.sublist(0, index),
      unlocked,
      ..._achievements.sublist(index + 1),
    ];
    _latestUnlocked = unlocked;

    await _storage.writeJsonList(
      StorageKeys.achievements,
      _achievements.map((a) => a.toJson()).toList(),
    );
    notifyListeners();
    return unlocked;
  }

  @override
  void dismissBanner() {
    if (_latestUnlocked == null) return;
    _latestUnlocked = null;
    notifyListeners();
  }
}
