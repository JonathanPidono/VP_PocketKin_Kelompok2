import 'package:flutter/foundation.dart';
import 'package:pocketkin/data/repositories/game_clock_repository.dart';
import 'package:pocketkin/domain/rules/game_rules.dart';

class FakeGameClockRepository extends ChangeNotifier
    implements GameClockRepository {
  FakeGameClockRepository({this.currentHour = GameRules.initialHour});

  @override
  int currentHour;

  @override
  int get currentDay => (currentHour ~/ GameRules.hoursPerDay) + 1;

  @override
  Future<void> load() async {}

  @override
  Future<int> advanceOneHour() async {
    currentHour += 1;
    notifyListeners();
    return currentHour;
  }
}