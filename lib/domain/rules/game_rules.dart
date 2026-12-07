abstract final class GameRules {
  static const int initialHour = 0;
  static const int initialCoins = 100;
  static const int initialBiskuitCount = 2;
  static const int initialHunger = 20;
  static const int initialHappiness = 80;
  static const int initialEnergy = 80;
  static const int initialAge = 0;
  static const int initialCarePoints = 0;
  static const int minStat = 0;
  static const int maxStat = 100;

  static const int hoursPerDay = 24;
  static const int skipHours = 1;
  static const int sleepHours = 3;
  static const int dailyAllowanceCoins = 20;
  // static const int homeHungerPerHour = 10;
  static const int homeHungerPerHour = 12;
  static const int homeHappinessPerHour = -5;
  static const int homeEnergyPerHour = -5;
  static const int sleepEnergyPerHour = 20;
  static const int sleepHungerPerHour = 5;
  static const int expeditionHungerPerHour = 5;

  static const int sickHungerThreshold = 80;
  static const int sickHappinessThreshold = 10;
  static const int hungryHungerThreshold = 50;
  static const int tiredEnergyThreshold = 20;
  static const int teenMinAgeHours = 24;
  static const int adultMinAgeHours = 72;
  static const int adultMinCarePoints = 30;
  static const int playCoinsBaby = 3;
  static const int playCoinsTeen = 5;
  static const int playCoinsAdult = 8;

  static const int maxPets = 3;
  static const int minPetNameLength = 1;
  static const int maxPetNameLength = 12;
  static const int playHappinessGain = 15;
  static const int playHappinessGainWithBola = 25;
  static const int playEnergyCost = 10;
  static const int playHungerGain = 5;
  static const int playMinEnergy = 15;
  static const int sleepMaxEnergyAllowed = 90;
  static const int feedFoodMinHunger = 10;
  static const int carePointsPerAction = 1;
  static const int adoptCostCoins = 150;
  static const int runawaySickHours = 24;

  static const int maxInventoryCapacity = 10;
  static const int minBuyQuantity = 1;
  static const int maxBuyQuantity = 5;
  static const int maxBolaOwned = 1;
  static const double sellPriceRate = 0.5;
  static const int walletHistoryLimit = 20;

  static const int biskuitPrice = 10;
  static const int biskuitHungerDelta = -15;
  static const int ikanBakarPrice = 25;
  static const int ikanBakarHungerDelta = -35;
  static const int obatPrice = 40;
  static const int obatHungerDelta = -30;
  static const int obatHappinessDelta = 30;
  static const int vitaminPrice = 35;
  static const int vitaminEnergyDelta = 40;
  static const int bolaPrice = 30;

  static const int penjelajahTargetClaims = 3;
  static const int juraganMinBalance = 300;
  static const int rewardSahabatPertama = 10;
  static const int rewardDokterHewan = 15;
  static const int rewardPenjelajah = 30;
  static const int rewardKeluargaBesar = 50;
  static const int rewardTumbuhDewasa = 40;
  static const int rewardJuragan = 20;

  static int sellPriceOf(int purchasePrice) => (purchasePrice * sellPriceRate).floor();

  static const int marketDayStartHour = 48;
  static const int marketDayEndHour = 71;
  static const int marketDayDiscountPercent = 20;

  static bool isMarketDay(int hour) => hour >= marketDayStartHour && hour <= marketDayEndHour;

  static int discountedPrice(int basePrice, {required int hour}) {
    if (!isMarketDay(hour)) return basePrice;
    return (basePrice * (100 - marketDayDiscountPercent)) ~/ 100;
  }
}