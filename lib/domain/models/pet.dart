import '../rules/game_rules.dart';
import 'pet_stage.dart';
import 'pet_status.dart';

class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.hunger,
    required this.happiness,
    required this.energy,
    required this.ageHours,
    required this.carePoints,
    this.consecutiveSickHours = 0,
    this.lastVitaminDay,
  });
  factory Pet.initial({
    required String id,
    required String name,
  }) {
    return Pet(
      id: id,
      name: name,
      hunger: GameRules.initialHunger,
      happiness: GameRules.initialHappiness,
      energy: GameRules.initialEnergy,
      ageHours: GameRules.initialAge,
      carePoints: GameRules.initialCarePoints,
    );
  }
  final String id;
  final String name;
  final int hunger;
  final int happiness;
  final int energy;
  final int ageHours;
  final int carePoints;
  final int consecutiveSickHours;
  final int? lastVitaminDay;
  
  PetStatus get status {
    if (hunger >= GameRules.sickHungerThreshold ||
        happiness <= GameRules.sickHappinessThreshold) {
      return PetStatus.sakit;
    }
    if (hunger >= GameRules.hungryHungerThreshold) {
      return PetStatus.lapar;
    }
    if (energy <= GameRules.tiredEnergyThreshold) {
      return PetStatus.lelah;
    }
    return PetStatus.sehat;
  }
  
  PetStage get stage {
    if (ageHours >= GameRules.adultMinAgeHours &&
        carePoints >= GameRules.adultMinCarePoints) {
      return PetStage.dewasa;
    }
    if (ageHours >= GameRules.teenMinAgeHours) {
      return PetStage.remaja;
    }
    return PetStage.bayi;
  }
  static int _clampStat(int value) =>
      value.clamp(GameRules.minStat, GameRules.maxStat);
  Pet copyWith({
    String? id,
    String? name,
    int? hunger,
    int? happiness,
    int? energy,
    int? ageHours,
    int? carePoints,
    int? consecutiveSickHours,
    int? lastVitaminDay,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      hunger: _clampStat(hunger ?? this.hunger),
      happiness: _clampStat(happiness ?? this.happiness),
      energy: _clampStat(energy ?? this.energy),
      ageHours: ageHours ?? this.ageHours,
      carePoints: carePoints ?? this.carePoints,
      consecutiveSickHours: consecutiveSickHours ?? this.consecutiveSickHours,
      lastVitaminDay: lastVitaminDay ?? this.lastVitaminDay,
    );
  }
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'hunger': hunger,
        'happiness': happiness,
        'energy': energy,
        'ageHours': ageHours,
        'carePoints': carePoints,
        'consecutiveSickHours': consecutiveSickHours,
        'lastVitaminDay': lastVitaminDay,
      };
  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] as String,
      name: json['name'] as String,
      hunger: _clampStat((json['hunger'] as num).toInt()),
      happiness: _clampStat((json['happiness'] as num).toInt()),
      energy: _clampStat((json['energy'] as num).toInt()),
      ageHours: (json['ageHours'] as num).toInt(),
      carePoints: (json['carePoints'] as num).toInt(),
      consecutiveSickHours: (json['consecutiveSickHours'] as num?)?.toInt() ?? 0,
      lastVitaminDay: (json['lastVitaminDay'] as num?)?.toInt(),
    );
  }
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Pet &&
          id == other.id &&
          name == other.name &&
          hunger == other.hunger &&
          happiness == other.happiness &&
          energy == other.energy &&
          ageHours == other.ageHours &&
          carePoints == other.carePoints &&
          consecutiveSickHours == other.consecutiveSickHours &&
          lastVitaminDay == other.lastVitaminDay;
  @override
  int get hashCode => Object.hash(
        id,
        name,
        hunger,
        happiness,
        energy,
        ageHours,
        carePoints,
        consecutiveSickHours,
        lastVitaminDay,
      );
}
