import 'package:flutter/foundation.dart';
import '../../domain/models/wallet_transaction.dart';
import '../../domain/rules/game_rules.dart';
import '../services/storage_service.dart';
import 'wallet_repository.dart';

class LocalWalletRepository extends ChangeNotifier implements WalletRepository {
  LocalWalletRepository(this._storage);

  final StorageService _storage;
  final List<WalletTransaction> _transactions = [];

  @override
  int get balance => _transactions.fold<int>(
        GameRules.initialCoins,
        (sum, tx) => sum + tx.amount,
      );

  @override
  List<WalletTransaction> get allTransactions =>
      List.unmodifiable(_transactions);

  @override
  List<WalletTransaction> get recentTransactions => List.unmodifiable(
        _transactions.reversed.take(GameRules.walletHistoryLimit),
      );

  @override
  bool canAfford(int cost) => cost >= 0 && balance >= cost;

  @override
  Future<void> load() async {
    final rawList = _storage.readJsonList(StorageKeys.transactions);
    _transactions.clear();
    if (rawList != null) {
      _transactions.addAll(rawList.map(WalletTransaction.fromJson));
    }
    notifyListeners();
  }

  @override
  Future<bool> addTransaction({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (balance + amount < 0) {
      return false;
    }

    final tx = WalletTransaction(
      hour: hour,
      amount: amount,
      description: description,
    );
    _transactions.add(tx);

    await _storage.writeJsonList(
      StorageKeys.transactions,
      _transactions.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
    return true;
  }
}