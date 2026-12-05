import '../rules/game_rules.dart';

enum PetStage {
  bayi('Bayi'),
  remaja('Remaja'),
  dewasa('Dewasa');
  const PetStage(this.label);
  final String label;
  int get playCoins => switch (this) {
        PetStage.bayi => GameRules.playCoinsBaby,
        PetStage.remaja => GameRules.playCoinsTeen,
        PetStage.dewasa => GameRules.playCoinsAdult,
      };
  bool isAtLeast(PetStage requiredStage) => index >= requiredStage.index;
}
