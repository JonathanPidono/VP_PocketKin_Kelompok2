class WalletTransaction {
  const WalletTransaction({
    required this.hour,
    required this.amount,
    required this.description,
  });

  final int hour;
  final int amount;
  final String description;

  WalletTransaction copyWith({
    int? hour,
    int? amount,
    String? description,
  }) {
    return WalletTransaction(
      hour: hour ?? this.hour,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
        'hour': hour,
        'amount': amount,
        'description': description,
      };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      hour: (json['hour'] as num).toInt(),
      amount: (json['amount'] as num).toInt(),
      description: json['description'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletTransaction &&
          hour == other.hour &&
          amount == other.amount &&
          description == other.description;

  @override
  int get hashCode => Object.hash(hour, amount, description);
}