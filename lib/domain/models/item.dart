import '../rules/game_rules.dart';

enum ItemType { food, medicine, supplement, toy }

class Item {
  const Item({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
    this.hungerRestore = 0,
  });

  final String id;
  final String name;
  final int price;
  final ItemType type;
  final int hungerRestore;

  static const Item biskuit = Item(
    id: 'biskuit',
    name: 'Biskuit',
    price: GameRules.biskuitPrice,
    type: ItemType.food,
    hungerRestore: -GameRules.biskuitHungerDelta,
  );

  static const Item ikanBakar = Item(
    id: 'ikan',
    name: 'Ikan Bakar',
    price: GameRules.ikanBakarPrice,
    type: ItemType.food,
    hungerRestore: -GameRules.ikanBakarHungerDelta,
  );

  static const Item obat = Item(
    id: 'obat',
    name: 'Obat',
    price: GameRules.obatPrice,
    type: ItemType.medicine,
  );

  static const Item vitamin = Item(
    id: 'vitamin',
    name: 'Vitamin',
    price: GameRules.vitaminPrice,
    type: ItemType.supplement,
  );

  static const Item bola = Item(
    id: 'bola',
    name: 'Bola',
    price: GameRules.bolaPrice,
    type: ItemType.toy,
  );

  static Item? defaultById(String id) => switch (id) {
        'biskuit' => biskuit,
        'ikan' => ikanBakar,
        'obat' => obat,
        'vitamin' => vitamin,
        'bola' => bola,
        _ => null,
      };

  Item copyWith({
    String? id,
    String? name,
    int? price,
    ItemType? type,
    int? hungerRestore,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      type: type ?? this.type,
      hungerRestore: hungerRestore ?? this.hungerRestore,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'type': type.name,
        'hunger': hungerRestore,
      };

  factory Item.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String;
    final parsedType = ItemType.values.firstWhere(
      (t) => t.name == typeStr,
      orElse: () => ItemType.food,
    );
    return Item(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toInt(),
      type: parsedType,
      hungerRestore: (json['hunger'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          id == other.id &&
          name == other.name &&
          price == other.price &&
          type == other.type &&
          hungerRestore == other.hungerRestore;

  @override
  int get hashCode => Object.hash(id, name, price, type, hungerRestore);
}