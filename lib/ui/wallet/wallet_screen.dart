import 'package:flutter/material.dart';
import '../../domain/models/wallet_transaction.dart';
import 'wallet_view_model.dart';

/// UI-04: Layar Dompet (dibuka via push -> memakai Scaffold + AppBar sendiri).
/// Hanya mengenal 1 ViewModel (WalletViewModel) sesuai NFR-ARS-02.
class WalletScreen extends StatelessWidget {
  const WalletScreen({
    super.key,
    required this.viewModel,
  });

  final WalletViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final transactions = viewModel.recentTransactions;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dompet'),
            actions: [
              _AppBarPill(
                icon: Icons.schedule,
                iconColor: colorScheme.onSurfaceVariant,
                label: 'Hour ${viewModel.currentHour}',
                backgroundColor: colorScheme.surfaceContainerLow,
                borderColor: colorScheme.outlineVariant,
                textColor: colorScheme.onSurface,
              ),
              const SizedBox(width: 8),
              _AppBarPill(
                icon: Icons.monetization_on,
                iconColor: Colors.orange.shade700,
                label: '${viewModel.balance}',
                backgroundColor: Colors.orange.shade50,
                borderColor: Colors.orange.shade200,
                textColor: Colors.orange.shade900,
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _BalanceSummaryCard(
                balance: viewModel.balance,
                shownCount: transactions.length,
                maxCount: viewModel.maxDisplayedTransactions,
              ),
              const SizedBox(height: 16),
              Text(
                'Riwayat Transaksi Terbaru',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: transactions.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Belum ada transaksi.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < transactions.length; i++) ...[
                              _TransactionRow(transaction: transactions[i]),
                              if (i < transactions.length - 1)
                                const Divider(height: 16),
                            ],
                          ],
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

class _AppBarPill extends StatelessWidget {
  const _AppBarPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceSummaryCard extends StatelessWidget {
  const _BalanceSummaryCard({
    required this.balance,
    required this.shownCount,
    required this.maxCount,
  });

  final int balance;
  final int shownCount;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      elevation: 0,
      color: colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saldo Koin',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.monetization_on,
                  size: 32,
                  color: Colors.orange.shade800,
                ),
                const SizedBox(width: 10),
                Text(
                  '$balance Koin',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Menampilkan $shownCount transaksi terbaru (maks. $maxCount)',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isPositive = transaction.amount >= 0;
    final amountText = isPositive
        ? '+${transaction.amount}'
        : '${transaction.amount}';
    final pillBg = isPositive ? Colors.green.shade50 : Colors.red.shade50;
    final pillFg = isPositive ? Colors.green.shade900 : Colors.red.shade900;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPositive ? Icons.arrow_downward : Icons.arrow_upward,
              color: pillFg,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hour ${transaction.hour}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              amountText,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: pillFg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}