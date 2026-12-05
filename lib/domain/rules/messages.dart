abstract final class AppMessages {
  static const String onExpedition = 'Sedang berekspedisi';
  static const String petSick = 'Sedang sakit';
  static const String tooTired = 'Terlalu lelah';
  static const String notSleepy = 'Belum mengantuk';
  static const String itemOutOfStock = 'Barang habis';
  static const String sickNeedMedicine = 'Sedang sakit, beri Obat dulu';
  static const String notSick = 'Tidak sedang sakit';
  static const String stillFull = 'Masih kenyang';
  static const String vitaminAlreadyGiven = 'Sudah minum vitamin hari ini';
  static const String maxPetsReached = 'Maksimal 3 peliharaan';
  static const String needTeenPet = 'Butuh peliharaan Remaja';
  static const String insufficientCoins = 'Koin tidak cukup';

  static String petRanAway(String name) => '$name kabur karena tidak dirawat';

  static const String shopUnavailable = 'Toko tidak bisa dibuka, coba lagi';
  static const String shopBusy = 'Toko sedang sibuk, coba lagi';
  static const String maxOneBola = 'Bola maksimal 1';
  static const String inventoryFull = 'Tas penuh';

  static const String expeditionUnavailable =
      'Ekspedisi tidak bisa dibuka, coba lagi';
  static const String needTeenStage = 'Butuh tahap Remaja';
  static const String needAdultStage = 'Butuh tahap Dewasa';
  static const String petMustBeHealthy = 'Peliharaan harus sehat dulu';
  static const String insufficientEnergy = 'Energi kurang';
  static const String claimRewardFailed = 'Gagal mengambil hadiah, coba lagi';

  static const String txAllowance = 'Uang saku';
  static const String txPlay = 'Main';
  static const String txRewardFullBag = 'Hadiah (tas penuh)';

  static String txAdopt(String petName) => 'Adopsi $petName';
  static String txBuy(String itemName, int quantity) =>
      'Beli $itemName ×$quantity';
  static String txSell(String itemName) => 'Jual $itemName';
  static String txExpeditionReward(String destinationName) =>
      'Hadiah ekspedisi $destinationName';
  static String txAchievement(String achievementName) =>
      'Pencapaian: $achievementName';
}