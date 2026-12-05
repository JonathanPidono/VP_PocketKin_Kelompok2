import 'package:flutter/foundation.dart';
import '../../domain/models/wallet_transaction.dart';

abstract interface class WalletRepository implements Listenable {
  int get balance;

  List<WalletTransaction> get allTransactions;

  List<WalletTransaction> get recentTransactions;

  bool canAfford(int cost);

  Future<void> load();

  Future<bool> addTransaction({
    required int hour,
    required int amount,
    required String description,
  });
}