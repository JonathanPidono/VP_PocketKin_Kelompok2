import '../rules/game_rules.dart';
enum AchievementId {
  sahabatPertama,
  dokterHewan,
  penjelajah,
  keluargaBesar,
  tumbuhDewasa,
  juragan,
}
class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.rewardCoins,
    this.unlockedAtHour,
  });
  final AchievementId id;
  final String name;
  final String description;
  final int rewardCoins;
  final int? unlockedAtHour;
  bool get isUnlocked => unlockedAtHour != null;
  static List<Achievement> initialList() => const [
    Achievement(
      id: AchievementId.sahabatPertama,
      name: 'Sahabat Pertama',
      description: 'Berhasil memberi makan peliharaan untuk pertama kali',
      rewardCoins: GameRules.rewardSahabatPertama,
    ),
    Achievement(
      id: AchievementId.dokterHewan,
      name: 'Dokter Hewan',
      description: 'Memberi Obat ke peliharaan Sakit hingga tidak Sakit lagi',
      rewardCoins: GameRules.rewardDokterHewan,
    ),
    Achievement(
      id: AchievementId.penjelajah,
      name: 'Penjelajah',
      description: 'Berhasil mengklaim total 3 hadiah ekspedisi',
      rewardCoins: GameRules.rewardPenjelajah,
    ),
    Achievement(
      id: AchievementId.keluargaBesar,
      name: 'Keluarga Besar',
      description: 'Memiliki 3 peliharaan sekaligus',
      rewardCoins: GameRules.rewardKeluargaBesar,
    ),
    Achievement(
      id: AchievementId.tumbuhDewasa,
      name: 'Tumbuh Dewasa',
      description: 'Peliharaan mencapai tahap Dewasa untuk pertama kali',
      rewardCoins: GameRules.rewardTumbuhDewasa,
    ),
    Achievement(
      id: AchievementId.juragan,
      name: 'Juragan',
      description: 'Saldo koin mencapai minimal 300',
      rewardCoins: GameRules.rewardJuragan,
    ),
  ];
  Achievement copyWith({
    AchievementId? id,
    String? name,
    String? description,
    int? rewardCoins,
    int? unlockedAtHour,
  }) {
    return Achievement(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      unlockedAtHour: unlockedAtHour ?? this.unlockedAtHour,
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id.name,
    'unlockedAtHour': unlockedAtHour,
  };
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Achievement &&
              id == other.id &&
              name == other.name &&
              description == other.description &&
              rewardCoins == other.rewardCoins &&
              unlockedAtHour == other.unlockedAtHour;
  @override
  int get hashCode =>
      Object.hash(id, name, description, rewardCoins, unlockedAtHour);
}