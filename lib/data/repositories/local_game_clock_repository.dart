import 'package:flutter/foundation.dart';

import '../../domain/rules/game_rules.dart';
import '../services/storage_service.dart';
import 'game_clock_repository.dart';

class LocalGameClockRepository extends ChangeNotifier
    implements GameClockRepository {
  LocalGameClockRepository(this._storage);

  final StorageService _storage;

  int _currentHour = GameRules.initialHour;

  @override
  int get currentHour => _currentHour;

  @override
  int get currentDay => (_currentHour ~/ GameRules.hoursPerDay) + 1;

  @override
  Future<void> load() async {
    _currentHour =
        _storage.readInt(StorageKeys.currentHour) ?? GameRules.initialHour;
    notifyListeners();
  }

  @override
  Future<int> advanceOneHour() async {
    _currentHour += 1;
    await _storage.writeInt(StorageKeys.currentHour, _currentHour);
    notifyListeners();
    return _currentHour;
  }
}