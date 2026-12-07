import 'package:flutter/foundation.dart';

import '../../domain/models/destination.dart';
import '../../domain/models/expedition.dart';
import '../../domain/models/pending_reward.dart';
import '../services/expedition_service.dart';
import '../services/strorage_service.dart';
import 'expedition_repository.dart';

class AppExpeditionRepository extends ChangeNotifier implements ExpeditionRepository {
  AppExpeditionRepository({
    required this._service,
    required this._storage,
  });

  final ExpeditionService _service;
  final StorageService _storage;

  List<Expedition> _activeExpeditions = [];
  List<PendingReward> _pendingRewards = [];
  int _claimedCount = 0;

  @override
  List<Expedition> get activeExpeditions =>
      List.unmodifiable(_activeExpeditions);

  @override
  List<PendingReward> get pendingRewards => List.unmodifiable(_pendingRewards);

  @override
  int get claimedCount => _claimedCount;

  @override
  bool isPetOnExpedition(String petId) =>
      _activeExpeditions.any((e) => e.petId == petId);

  @override
  Expedition? activeExpeditionForPet(String petId) {
    for (final expedition in _activeExpeditions) {
      if (expedition.petId == petId) return expedition;
    }
    return null;
  }

  @override
  Future<void> load() async {
    final rawExpeditions = _storage.readJsonList(StorageKeys.activeExpeditions);
    _activeExpeditions = rawExpeditions == null
        ? []
        : rawExpeditions.map(Expedition.fromJson).toList();

    final rawRewards = _storage.readJsonList(StorageKeys.pendingRewards);
    _pendingRewards = rawRewards == null
        ? []
        : rawRewards.map(PendingReward.fromJson).toList();

    _claimedCount = _storage.readInt(StorageKeys.claimedExpeditionCount) ?? 0;

    notifyListeners();
  }

  @override
  Future<List<Destination>> fetchDestinations() async {
    final rawList = await _service.fetchDestinations();
    return List<Destination>.unmodifiable(rawList.map(Destination.fromJson));
  }

  @override
  Future<void> startExpedition(Expedition expedition) async {
    _activeExpeditions = [..._activeExpeditions, expedition];
    await _saveActiveExpeditions();
    notifyListeners();
  }

  @override
  Future<List<Expedition>> completeFinishedExpeditions(int currentHour) async {
    final finished = <Expedition>[];
    final remaining = <Expedition>[];

    for (final expedition in _activeExpeditions) {
      if (expedition.endHour <= currentHour) {
        finished.add(expedition);
      } else {
        remaining.add(expedition);
      }
    }

    if (finished.isEmpty) {
      return const [];
    }

    final newRewards = finished.map(
          (expedition) => PendingReward(
        id: 'reward_${expedition.id}',
        petId: expedition.petId,
        petName: expedition.petName,
        destinationId: expedition.destinationId,
        destinationName: expedition.destinationName,
        completedHour: currentHour,
      ),
    );

    _activeExpeditions = remaining;
    _pendingRewards = [..._pendingRewards, ...newRewards];

    await Future.wait([
      _saveActiveExpeditions(),
      _savePendingRewards(),
    ]);
    notifyListeners();

    return List<Expedition>.unmodifiable(finished);
  }

  @override
  Future<({int coins, String? itemId})> claimRewardFromServer(
      String destinationId,
      ) async {
    final raw = await _service.claimReward(destinationId);
    return (
    coins: (raw['coins'] as num).toInt(),
    itemId: raw['item'] as String?,
    );
  }

  @override
  Future<void> markRewardClaimed(String pendingRewardId) async {
    final index = _pendingRewards.indexWhere((r) => r.id == pendingRewardId);
    if (index == -1) return;

    _pendingRewards = [
      ..._pendingRewards.sublist(0, index),
      ..._pendingRewards.sublist(index + 1),
    ];
    _claimedCount += 1;

    await Future.wait([
      _savePendingRewards(),
      _storage.writeInt(StorageKeys.claimedExpeditionCount, _claimedCount),
    ]);
    notifyListeners();
  }

  Future<void> _saveActiveExpeditions() => _storage.writeJsonList(
    StorageKeys.activeExpeditions,
    _activeExpeditions.map((e) => e.toJson()).toList(),
  );

  Future<void> _savePendingRewards() => _storage.writeJsonList(
    StorageKeys.pendingRewards,
    _pendingRewards.map((r) => r.toJson()).toList(),
  );
}