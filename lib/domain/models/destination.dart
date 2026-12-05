import 'pet_stage.dart';

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.durationHours,
    required this.minEnergy,
    required this.energyCost,
    required this.minStage,
    required this.coinMin,
    required this.coinMax,
  });

  final String id;
  final String name;
  final int durationHours;
  final int minEnergy;
  final int energyCost;
  final PetStage minStage;
  final int coinMin;
  final int coinMax;

  Destination copyWith({
    String? id,
    String? name,
    int? durationHours,
    int? minEnergy,
    int? energyCost,
    PetStage? minStage,
    int? coinMin,
    int? coinMax,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      durationHours: durationHours ?? this.durationHours,
      minEnergy: minEnergy ?? this.minEnergy,
      energyCost: energyCost ?? this.energyCost,
      minStage: minStage ?? this.minStage,
      coinMin: coinMin ?? this.coinMin,
      coinMax: coinMax ?? this.coinMax,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'hours': durationHours,
    'minEnergy': minEnergy,
    'energyCost': energyCost,
    'minStage': minStage.name,
    'coinMin': coinMin,
    'coinMax': coinMax,
  };

  factory Destination.fromJson(Map<String, dynamic> json) {
    final stageStr = json['minStage'] as String;
    final parsedStage = PetStage.values.firstWhere(
          (s) => s.name == stageStr,
      orElse: () => PetStage.bayi,
    );
    return Destination(
      id: json['id'] as String,
      name: json['name'] as String,
      durationHours: (json['hours'] as num).toInt(),
      minEnergy: (json['minEnergy'] as num).toInt(),
      energyCost: (json['energyCost'] as num).toInt(),
      minStage: parsedStage,
      coinMin: (json['coinMin'] as num).toInt(),
      coinMax: (json['coinMax'] as num).toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Destination &&
              id == other.id &&
              name == other.name &&
              durationHours == other.durationHours &&
              minEnergy == other.minEnergy &&
              energyCost == other.energyCost &&
              minStage == other.minStage &&
              coinMin == other.coinMin &&
              coinMax == other.coinMax;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    durationHours,
    minEnergy,
    energyCost,
    minStage,
    coinMin,
    coinMax,
  );
}
