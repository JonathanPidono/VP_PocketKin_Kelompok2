import 'package:flutter/material.dart';
import '../../domain/models/wallet_transaction.dart';
import '../viewmodel/wallet_view_model.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({
    super.key,
    required this.viewModel,
  });

  final WalletViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final transactions = viewModel.recentTransactions;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dompet'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Chip(
                  avatar: const Icon(Icons.schedule, size: 16),
                  label: Text('Hour ${viewModel.currentHour}'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  avatar: const Icon(
                    Icons.monetization_on,
                    size: 16,
                    color: Colors.amber,
                  ),
                  label: Text('${viewModel.balance}'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BalanceCard(
                balance: viewModel.balance,
                shownCount: transactions.length,
                maxCount: viewModel.maxDisplayedTransactions,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  'Riwayat Transaksi Terbaru',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Expanded(
                child: transactions.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada transaksi.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: transactions.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) => _TransactionTile(
                          transaction: transactions[index],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.shownCount,
    required this.maxCount,
  });

  final int balance;
  final int shownCount;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.all(16),
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saldo Saat Ini',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.monetization_on,
                  size: 32,
                  color: Colors.amber,
                ),
                const SizedBox(width: 8),
                Text(
                  '$balance Koin',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Menampilkan $shownCount transaksi terbaru (maks. $maxCount)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isPositive = transaction.amount >= 0;
    final amountText = isPositive
        ? '+${transaction.amount}'
        : '${transaction.amount}';
    final amountColor = isPositive ? Colors.green.shade700 : Colors.red.shade700;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatar(
        backgroundColor: amountColor.withValues(alpha: 0.12),
        child: Icon(
          isPositive ? Icons.arrow_downward : Icons.arrow_upward,
          color: amountColor,
          size: 18,
        ),
      ),
      title: Text(transaction.description),
      subtitle: Text('Hour ${transaction.hour}'),
      trailing: Text(
        amountText,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: amountColor,
        ),
      ),
    );
  }
}