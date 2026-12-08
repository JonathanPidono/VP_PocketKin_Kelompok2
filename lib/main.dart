import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/app_shell.dart';
import 'dependencies.dart';
import 'ui/achievements/achievement_screen.dart';
import 'ui/expeditions/expedition_screen.dart';
import 'ui/pets/first_name_screen.dart';
import 'ui/pets/pet_screen.dart';
import 'ui/shop/shop_screen.dart';
import 'ui/wallet/wallet_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.build();

  runApp(
    MultiProvider(
      providers: dependencies.toProviders(),
      child: PocketkinApp(
        petListenable: dependencies.petViewModel,
        hasInitializedFirstPet: () =>
            dependencies.petViewModel.hasInitializedFirstPet,
        firstNameBuilder: (_) => FirstNameScreen(
          viewModel: dependencies.petViewModel,
        ),
        shellBuilder: (_) => AppShell(
          statusBarViewModel: dependencies.statusBarViewModel,
          petsTab: PetScreen(viewModel: dependencies.petViewModel),
          shopTab: ShopScreen(viewModel: dependencies.shopViewModel),
          expeditionsTab: ExpeditionScreen(
            viewModel: dependencies.expeditionViewModel,
          ),
          achievementsTab: AchievementScreen(
            viewModel: dependencies.achievementViewModel,
          ),
          walletScreenBuilder: (_) => WalletScreen(
            viewModel: dependencies.walletViewModel,
          ),
        ),
      ),
    ),
  );
}
