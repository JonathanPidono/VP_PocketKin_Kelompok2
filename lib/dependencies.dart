import 'dart:math';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'data/services/expedition_service.dart';
import 'data/services/shop_service.dart';
import 'data/services/storage_service.dart';

import 'data/repositories/achievement_repository.dart';
import 'data/repositories/app_expedition_repository.dart';
import 'data/repositories/expedition_repository.dart';
import 'data/repositories/game_clock_repository.dart';
import 'data/repositories/inventory_repository.dart';
import 'data/repositories/local_achievement_repository.dart';
import 'data/repositories/local_game_clock_repository.dart';
import 'data/repositories/local_inventory_repository.dart';
import 'data/repositories/local_pet_repository.dart';
import 'data/repositories/local_wallet_repository.dart';
import 'data/repositories/pet_repository.dart';
import 'data/repositories/remote_shop_repository.dart';
import 'data/repositories/shop_repository.dart';
import 'data/repositories/wallet_repository.dart';

import 'domain/usecases/expedition/achievement_tracker.dart';
import 'domain/usecases/expedition/claim_reward_use_case.dart';
import 'domain/usecases/expedition/start_expedition_use_case.dart';
import 'domain/usecases/pets/adopt_pet_use_case.dart';
import 'domain/usecases/pets/advance_time_use_case.dart';
import 'domain/usecases/pets/feed_pet_use_case.dart';
import 'domain/usecases/pets/play_pet_use_case.dart';
import 'domain/usecases/pets/sleep_pet_use_case.dart';
import 'domain/usecases/shop/buy_item_use_case.dart';
import 'domain/usecases/shop/sell_item_use_case.dart';

import 'ui/achievements/achievement_view_model.dart';
import 'ui/expeditions/expedition_view_model.dart';
import 'ui/pets/pet_view_model.dart';
import 'ui/shared/status_bar_view_model.dart';
import 'ui/shop/shop_view_model.dart';
import 'ui/wallet/wallet_view_model.dart';

class AppDependencies {
  AppDependencies._({
    required this.statusBarViewModel,
    required this.petViewModel,
    required this.shopViewModel,
    required this.walletViewModel,
    required this.expeditionViewModel,
    required this.achievementViewModel,
  });

  final StatusBarViewModel statusBarViewModel;
  final PetViewModel petViewModel;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;

  static Future<AppDependencies> build({
    double shopFailureRate = 0.1,
    double expeditionFailureRate = 0.1,
    Random? random,
  }) async {
    final storage = await StorageService.create();
    final shopService = ShopService(
      failureRate: shopFailureRate,
      random: random,
    );
    final expeditionService = ExpeditionService(
      failureRate: expeditionFailureRate,
      random: random,
    );

    final PetRepository petRepository = LocalPetRepository(storage);
    final GameClockRepository gameClockRepository =
        LocalGameClockRepository(storage);
    final ShopRepository shopRepository = RemoteShopRepository(shopService);
    final InventoryRepository inventoryRepository =
        LocalInventoryRepository(storage);
    final WalletRepository walletRepository = LocalWalletRepository(storage);
    final ExpeditionRepository expeditionRepository = AppExpeditionRepository(
      service: expeditionService,
      storage: storage,
    );
    final AchievementRepository achievementRepository =
        LocalAchievementRepository(storage: storage);

    await achievementRepository.load();
    await Future.wait([
      petRepository.load(),
      gameClockRepository.load(),
      inventoryRepository.load(),
      walletRepository.load(),
      expeditionRepository.load(),
    ]);

    final achievementTracker = AchievementTracker(
      achievementRepository: achievementRepository,
      walletRepository: walletRepository,
      petRepository: petRepository,
      expeditionRepository: expeditionRepository,
      clockRepository: gameClockRepository,
    );

    final buyItemUseCase = BuyItemUseCase(
      shopRepository: shopRepository,
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
      gameClockRepository: gameClockRepository,
    );
    final sellItemUseCase = SellItemUseCase(
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
      gameClockRepository: gameClockRepository,
    );

    final advanceTimeUseCase = AdvanceTimeUseCase(
      petRepository: petRepository,
      clockRepository: gameClockRepository,
      walletRepository: walletRepository,
      expeditionRepository: expeditionRepository,
      onEvaluateAchievements: achievementTracker.onTimeAdvanced,
    );
    final feedPetUseCase = FeedPetUseCase(
      petRepository: petRepository,
      inventoryRepository: inventoryRepository,
      clockRepository: gameClockRepository,
      expeditionRepository: expeditionRepository,
      onFeedSucceeded: ({required bool curedSickPet}) =>
          achievementTracker.onFeedCompleted(curedSickPet: curedSickPet),
    );
    final playPetUseCase = PlayPetUseCase(
      petRepository: petRepository,
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
      clockRepository: gameClockRepository,
      expeditionRepository: expeditionRepository,
      onPlaySucceeded: achievementTracker.onPlaySuccess,
    );
    final sleepPetUseCase = SleepPetUseCase(
      petRepository: petRepository,
      expeditionRepository: expeditionRepository,
      advanceTimeUseCase: advanceTimeUseCase,
    );
    final adoptPetUseCase = AdoptPetUseCase(
      petRepository: petRepository,
      walletRepository: walletRepository,
      clockRepository: gameClockRepository,
      onAdoptSucceeded: achievementTracker.onPetAdopted,
    );

    final startExpeditionUseCase = StartExpeditionUseCase(
      petRepository: petRepository,
      expeditionRepository: expeditionRepository,
      clockRepository: gameClockRepository,
    );
    final claimRewardUseCase = ClaimRewardUseCase(
      expeditionRepository: expeditionRepository,
      walletRepository: walletRepository,
      inventoryRepository: inventoryRepository,
      clockRepository: gameClockRepository,
      achievementTracker: achievementTracker,
    );

    final statusBarViewModel = StatusBarViewModel(
      walletRepository: walletRepository,
      clockRepository: gameClockRepository,
      achievementRepository: achievementRepository,
    );
    final petViewModel = PetViewModel(
      petRepository: petRepository,
      inventoryRepository: inventoryRepository,
      expeditionRepository: expeditionRepository,
      advanceTimeUseCase: advanceTimeUseCase,
      feedPetUseCase: feedPetUseCase,
      playPetUseCase: playPetUseCase,
      sleepPetUseCase: sleepPetUseCase,
      adoptPetUseCase: adoptPetUseCase,
    );
    final shopViewModel = ShopViewModel(
      shopRepository: shopRepository,
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
      gameClockRepository: gameClockRepository,
      buyItemUseCase: buyItemUseCase,
      sellItemUseCase: sellItemUseCase,
    );
    final walletViewModel = WalletViewModel(
      walletRepository: walletRepository,
      gameClockRepository: gameClockRepository,
    );
    final expeditionViewModel = ExpeditionViewModel(
      expeditionRepository: expeditionRepository,
      petRepository: petRepository,
      clockRepository: gameClockRepository,
      startExpeditionUseCase: startExpeditionUseCase,
      claimRewardUseCase: claimRewardUseCase,
    );
    final achievementViewModel = AchievementViewModel(
      achievementRepository: achievementRepository,
    );

    return AppDependencies._(
      statusBarViewModel: statusBarViewModel,
      petViewModel: petViewModel,
      shopViewModel: shopViewModel,
      walletViewModel: walletViewModel,
      expeditionViewModel: expeditionViewModel,
      achievementViewModel: achievementViewModel,
    );
  }

  List<SingleChildWidget> toProviders() => [
        ChangeNotifierProvider<StatusBarViewModel>.value(
          value: statusBarViewModel,
        ),
        ChangeNotifierProvider<PetViewModel>.value(value: petViewModel),
        ChangeNotifierProvider<ShopViewModel>.value(value: shopViewModel),
        ChangeNotifierProvider<WalletViewModel>.value(value: walletViewModel),
        ChangeNotifierProvider<ExpeditionViewModel>.value(
          value: expeditionViewModel,
        ),
        ChangeNotifierProvider<AchievementViewModel>.value(
          value: achievementViewModel,
        ),
      ];
}
