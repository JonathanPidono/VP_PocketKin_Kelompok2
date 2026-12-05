import 'package:flutter/foundation.dart';

abstract interface class GameClockRepository implements Listenable {
  int get currentHour;
  int get currentDay;
  Future<void> load();
  Future<int> advanceOneHour();
}
