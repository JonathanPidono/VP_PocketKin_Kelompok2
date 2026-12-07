import 'package:flutter/foundation.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/wallet_transaction.dart';
import '../../domain/rules/game_rules.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel({
    required this._walletRepository,
    required this._gameClockRepository,
  }) {
    _walletRepository.addListener(_onDependencyChanged);
    _gameClockRepository.addListener(_onDependencyChanged);
  }

  final WalletRepository _walletRepository;
  final GameClockRepository _gameClockRepository;

  int get balance => _walletRepository.balance;
  int get currentHour => _gameClockRepository.currentHour;
  int get totalTransactionCount => _walletRepository.allTransactions.length;
  int get maxDisplayedTransactions => GameRules.walletHistoryLimit;

  List<WalletTransaction> get recentTransactions =>
      _walletRepository.recentTransactions;

  void _onDependencyChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _walletRepository.removeListener(_onDependencyChanged);
    _gameClockRepository.removeListener(_onDependencyChanged);
    super.dispose();
  }
}