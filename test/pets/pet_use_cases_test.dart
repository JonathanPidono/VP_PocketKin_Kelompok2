import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketkin/data/repositories/expedition_repository.dart';
import 'package:pocketkin/data/repositories/inventory_repository.dart';
import 'package:pocketkin/data/repositories/wallet_repository.dart';
import 'package:pocketkin/domain/models/destination.dart';
import 'package:pocketkin/domain/models/expedition.dart';
import 'package:pocketkin/domain/models/inventory_entry.dart';
import 'package:pocketkin/domain/models/item.dart';
import 'package:pocketkin/domain/models/pending_reward.dart';
import 'package:pocketkin/domain/models/pet.dart';
import 'package:pocketkin/domain/models/pet_stage.dart';
import 'package:pocketkin/domain/models/pet_status.dart';
import 'package:pocketkin/domain/models/wallet_transaction.dart';
import 'package:pocketkin/domain/results/action_result.dart';
import 'package:pocketkin/domain/rules/game_rules.dart';
import 'package:pocketkin/domain/rules/messages.dart';
import 'package:pocketkin/domain/usecases/pets/adopt_pet_use_case.dart';
import 'package:pocketkin/domain/usecases/pets/advance_time_use_case.dart';
import 'package:pocketkin/domain/usecases/pets/feed_pet_use_case.dart';
import 'package:pocketkin/domain/usecases/pets/play_pet_use_case.dart';
import 'package:pocketkin/domain/usecases/pets/sleep_pet_use_case.dart';

import '../fakes/fake_game_clock_repository.dart';
import '../fakes/fake_pet_repository.dart';

void main() {
  group('AdvanceTimeUseCase & SleepPetUseCase', () {
    test('TC-01: Skip 1 jam 3x dari S0 menurunkan stat dan status jadi Lapar',
        () async {
      final petRepo = FakePetRepository(
        initialPets: [Pet.initial(id: 'p1', name: 'Mochi')],
      );
      final clockRepo = FakeGameClockRepository();
      final walletRepo = _FakeWalletRepository();
      final expeditionRepo = _FakeExpeditionRepository();

      final useCase = AdvanceTimeUseCase(
        petRepository: petRepo,
        clockRepository: clockRepo,
        walletRepository: walletRepo,
        expeditionRepository: expeditionRepo,
      );

      for (var i = 0; i < 3; i++) {
        await useCase.execute();
      }

      final pet = petRepo.activePet!;
      expect(clockRepo.currentHour, 3);
      // expect(pet.hunger, 50);
      expect(pet.hunger, 56);
      expect(pet.happiness, 65);
      expect(pet.energy, 65);
      expect(pet.ageHours, 3);
      expect(pet.status, PetStatus.lapar);
      expect(pet.stage, PetStage.bayi);
    });

    test('TW-01 Greedy Cat: hanya pet di rumah +12 Hunger, tidur & ekspedisi tetap +5',
      () async {
    final petRepo = FakePetRepository(
      initialPets: [
        Pet.initial(id: 'p1', name: 'Mochi'), 
        Pet.initial(id: 'p2', name: 'Snowy'),
        Pet.initial(id: 'p3', name: 'Ciko'),  
      ],
    );
    final clockRepo = FakeGameClockRepository();
    final walletRepo = _FakeWalletRepository();
    final expeditionRepo = _FakeExpeditionRepository()
      ..petIdsOnExpedition.add('p3');

    final useCase = AdvanceTimeUseCase(
      petRepository: petRepo,
      clockRepository: clockRepo,
      walletRepository: walletRepo,
      expeditionRepository: expeditionRepo,
    );

    await useCase.execute(hours: 1, sleepingPetId: 'p2');

    expect(petRepo.findById('p1')!.hunger, 32); 
    expect(petRepo.findById('p2')!.hunger, 25); 
    expect(petRepo.findById('p3')!.hunger, 25); 
  });

    test('TC-08: Tidur di Jam 22 memajukan ke Jam 25 & catat Uang saku di Jam 24',
        () async {
      final petRepo = FakePetRepository(
        initialPets: [
          const Pet(
            id: 'p1',
            name: 'Mochi',
            hunger: 20,
            happiness: 80,
            energy: 40,
            ageHours: 22,
            carePoints: 0,
          ),
        ],
      );
      final clockRepo = FakeGameClockRepository(currentHour: 22);
      final walletRepo = _FakeWalletRepository();
      final expeditionRepo = _FakeExpeditionRepository();

      final advanceTime = AdvanceTimeUseCase(
        petRepository: petRepo,
        clockRepository: clockRepo,
        walletRepository: walletRepo,
        expeditionRepository: expeditionRepo,
      );
      final sleepUseCase = SleepPetUseCase(
        petRepository: petRepo,
        expeditionRepository: expeditionRepo,
        advanceTimeUseCase: advanceTime,
      );

      final result = await sleepUseCase.execute();

      expect(result.isSuccess, isTrue);
      expect(clockRepo.currentHour, 25);
      expect(petRepo.activePet!.energy, 100);
      expect(walletRepo.recordedTransactions, hasLength(1));
      expect(walletRepo.recordedTransactions.first.hour, 24);
      expect(walletRepo.recordedTransactions.first.amount, 20);
      expect(
        walletRepo.recordedTransactions.first.description,
        AppMessages.txAllowance,
      );
    });

    test('TC-06: Pet kabur di jam Sakit ke-24 & adopsi gratis tanpa syarat',
        () async {
      final petRepo = FakePetRepository(
        initialPets: [
          const Pet(
            id: 'p1',
            name: 'Mochi',
            hunger: 80,
            happiness: 50,
            energy: 50,
            ageHours: 23,
            carePoints: 0,
            consecutiveSickHours: 23,
          ),
        ],
      );
      final clockRepo = FakeGameClockRepository(currentHour: 23);
      final walletRepo = _FakeWalletRepository(balance: 100);
      final expeditionRepo = _FakeExpeditionRepository();

      final advanceTime = AdvanceTimeUseCase(
        petRepository: petRepo,
        clockRepository: clockRepo,
        walletRepository: walletRepo,
        expeditionRepository: expeditionRepo,
      );
      final adoptUseCase = AdoptPetUseCase(
        petRepository: petRepo,
        walletRepository: walletRepo,
        clockRepository: clockRepo,
      );

      final advanceResult = await advanceTime.execute();
      expect(advanceResult, isA<ActionSuccess<List<String>>>());
      final runawayMessages =
          (advanceResult as ActionSuccess<List<String>>).data ?? const [];
      expect(runawayMessages, [AppMessages.petRanAway('Mochi')]);
      expect(petRepo.pets, isEmpty);

      final freeAdoptResult = await adoptUseCase.execute('Boba');
      expect(freeAdoptResult.isSuccess, isTrue);
      expect(petRepo.pets, hasLength(1));
      expect(walletRepo.balance, 120); 
    });
  });

  group('FeedPetUseCase & PlayPetUseCase', () {
    test('TC-03 & TC-05: Makan Biskuit, tolak saat kenyang, dan sembuhkan Sakit dengan Obat',
        () async {
      final petRepo = FakePetRepository(
        initialPets: [Pet.initial(id: 'p1', name: 'Mochi')],
      );
      final inventoryRepo = _FakeInventoryRepository([
        const InventoryEntry(item: Item.biskuit, quantity: 2),
        const InventoryEntry(item: Item.obat, quantity: 1),
      ]);
      final clockRepo = FakeGameClockRepository();
      final expeditionRepo = _FakeExpeditionRepository();
      var curedFlag = false;

      final feedUseCase = FeedPetUseCase(
        petRepository: petRepo,
        inventoryRepository: inventoryRepo,
        clockRepository: clockRepo,
        expeditionRepository: expeditionRepo,
        onFeedSucceeded: ({required bool curedSickPet}) async {
          curedFlag = curedSickPet;
        },
      );

      final first = await feedUseCase.execute(Item.biskuit.id);
      expect(first.isSuccess, isTrue);
      expect(petRepo.activePet!.hunger, 5);
      expect(petRepo.activePet!.carePoints, 1);
      expect(inventoryRepo.quantityOf(Item.biskuit.id), 1);

      final second = await feedUseCase.execute(Item.biskuit.id);
      expect(second, isA<ActionRejected<Pet>>());
      expect((second as ActionRejected<Pet>).message, AppMessages.stillFull);
      expect(inventoryRepo.quantityOf(Item.biskuit.id), 1);

      await petRepo.updatePet(
        petRepo.activePet!.copyWith(hunger: 85, happiness: 45, energy: 45),
      );
      final rejectedFood = await feedUseCase.execute(Item.biskuit.id);
      expect(
        (rejectedFood as ActionRejected<Pet>).message,
        AppMessages.sickNeedMedicine,
      );

      final healed = await feedUseCase.execute(Item.obat.id);
      expect(healed.isSuccess, isTrue);
      expect(petRepo.activePet!.hunger, 55);
      expect(petRepo.activePet!.happiness, 75);
      expect(petRepo.activePet!.status, PetStatus.lapar);
      expect(curedFlag, isTrue);
    });

    test('TC-02: Main dari S0 menambah Happiness, CP, dan koin transaksi Main',
        () async {
      final petRepo = FakePetRepository(
        initialPets: [Pet.initial(id: 'p1', name: 'Mochi')],
      );
      final inventoryRepo = _FakeInventoryRepository();
      final walletRepo = _FakeWalletRepository();
      final clockRepo = FakeGameClockRepository();
      final expeditionRepo = _FakeExpeditionRepository();

      final playUseCase = PlayPetUseCase(
        petRepository: petRepo,
        inventoryRepository: inventoryRepo,
        walletRepository: walletRepo,
        clockRepository: clockRepo,
        expeditionRepository: expeditionRepo,
      );

      final result = await playUseCase.execute();

      expect(result.isSuccess, isTrue);
      expect(petRepo.activePet!.happiness, 95);
      expect(petRepo.activePet!.energy, 70);
      expect(petRepo.activePet!.hunger, 25);
      expect(petRepo.activePet!.carePoints, 1);
      expect(walletRepo.balance, 103);
      expect(clockRepo.currentHour, 0);
    });
  });

  group('AdoptPetUseCase', () {
    test('TC-10: Tolak jika belum punya Remaja, sukses adopsi 150 koin, tolak pet ke-4',
        () async {
      final petRepo = FakePetRepository(
        initialPets: [Pet.initial(id: 'p1', name: 'Mochi')],
      );
      final walletRepo = _FakeWalletRepository(balance: 200);
      final clockRepo = FakeGameClockRepository();

      final adoptUseCase = AdoptPetUseCase(
        petRepository: petRepo,
        walletRepository: walletRepo,
        clockRepository: clockRepo,
      );

      final needTeen = await adoptUseCase.execute('Snowy');
      expect(
        (needTeen as ActionRejected<Pet>).message,
        AppMessages.needTeenPet,
      );

      await petRepo.updatePet(petRepo.activePet!.copyWith(ageHours: 24));
      final secondPet = await adoptUseCase.execute('Snowy');
      expect(secondPet.isSuccess, isTrue);
      expect(walletRepo.balance, 50);
      expect(petRepo.pets, hasLength(2));

      await petRepo.addPet(Pet.initial(id: 'p3', name: 'Ciko'));
      walletRepo.balance = 300;
      final fourthPet = await adoptUseCase.execute('Lulu');
      expect(
        (fourthPet as ActionRejected<Pet>).message,
        AppMessages.maxPetsReached,
      );
    });
  });
}

class _FakeWalletRepository extends ChangeNotifier implements WalletRepository {
  _FakeWalletRepository({this.balance = GameRules.initialCoins});

  @override
  int balance;

  final List<({int hour, int amount, String description})>
      recordedTransactions = [];

  @override
  List<WalletTransaction> get allTransactions => const [];

  @override
  List<WalletTransaction> get recentTransactions => const [];

  @override
  bool canAfford(int cost) => balance >= cost;

  @override
  Future<void> load() async {}

  @override
  Future<bool> addTransaction({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (balance + amount < 0) return false;
    balance += amount;
    recordedTransactions.add(
      (hour: hour, amount: amount, description: description),
    );
    notifyListeners();
    return true;
  }
}

class _FakeInventoryRepository extends ChangeNotifier
    implements InventoryRepository {
  _FakeInventoryRepository([List<InventoryEntry> initialEntries = const []])
      : _items = {for (final entry in initialEntries) entry.item.id: entry};

  final Map<String, InventoryEntry> _items;

  @override
  List<InventoryEntry> get entries => _items.values.toList();

  @override
  int get totalItemCount =>
      _items.values.fold(0, (sum, entry) => sum + entry.quantity);

  @override
  bool get isFull => totalItemCount >= GameRules.maxInventoryCapacity;

  @override
  bool hasItem(String itemId) => quantityOf(itemId) > 0;

  @override
  int quantityOf(String itemId) => _items[itemId]?.quantity ?? 0;

  @override
  InventoryEntry? findEntry(String itemId) => _items[itemId];

  @override
  Future<void> load() async {}

  @override
  Future<void> addItem(Item item, int quantity) async {
    final existing = _items[item.id];
    _items[item.id] = InventoryEntry(
      item: item,
      quantity: (existing?.quantity ?? 0) + quantity,
    );
    notifyListeners();
  }

  @override
  Future<bool> consumeItem(String itemId, {int quantity = 1}) async {
    final existing = _items[itemId];
    if (existing == null || existing.quantity < quantity) return false;
    final remaining = existing.quantity - quantity;
    if (remaining == 0) {
      _items.remove(itemId);
    } else {
      _items[itemId] = existing.copyWith(quantity: remaining);
    }
    notifyListeners();
    return true;
  }
}

class _FakeExpeditionRepository extends ChangeNotifier
    implements ExpeditionRepository {
  final Set<String> petIdsOnExpedition = {};

  @override
  List<Expedition> get activeExpeditions => const [];

  @override
  List<PendingReward> get pendingRewards => const [];

  @override
  int get claimedCount => 0;

  @override
  bool isPetOnExpedition(String petId) => petIdsOnExpedition.contains(petId);

  @override
  Expedition? activeExpeditionForPet(String petId) => null;

  @override
  Future<void> load() async {}

  @override
  Future<List<Destination>> fetchDestinations() async => const [];

  @override
  Future<void> startExpedition(Expedition expedition) async {}

  @override
  Future<List<Expedition>> completeFinishedExpeditions(int currentHour) async =>
      const [];

  @override
  Future<({int coins, String? itemId})> claimRewardFromServer(
    String destinationId,
  ) async =>
      (coins: 0, itemId: null);

  @override
  Future<void> markRewardClaimed(String pendingRewardId) async {}
}