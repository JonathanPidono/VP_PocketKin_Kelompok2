import 'package:flutter/foundation.dart';
import '../../domain/models/destination.dart';
import '../../domain/models/expedition.dart';
import '../../domain/models/pending_reward.dart';

abstract interface class ExpeditionRepository implements Listenable {
  List<Expedition> get activeExpeditions;
  List<PendingReward> get pendingRewards;
  int get claimedCount;
  bool isPetOnExpedition(String petId);
  Expedition? activeExpeditionForPet(String petId);
  Future<void> load();
  Future<List<Destination>> fetchDestinations();
  Future<void> startExpedition(Expedition expedition);
  Future<List<Expedition>> completeFinishedExpeditions(int currentHour);
  Future<({int coins, String? itemId})> claimRewardFromServer(
      String destinationId,
      );
  Future<void> markRewardClaimed(String pendingRewardId);
}