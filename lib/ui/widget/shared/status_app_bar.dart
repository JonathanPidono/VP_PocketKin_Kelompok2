import 'package:flutter/material.dart';

import '../../viewmodel/status_bar_view_model.dart';

class StatusAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StatusAppBar({
    super.key,
    required this.viewModel,
    this.title = 'PiaraKu',
    this.onWalletTap,
  });

  final StatusBarViewModel viewModel;
  final String title;
  final VoidCallback? onWalletTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final theme = Theme.of(context);
        return AppBar(
          title: Text(title),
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
              child: ActionChip(
                avatar: Icon(
                  Icons.monetization_on,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                label: Text(
                  '${viewModel.coins}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: onWalletTap,
                tooltip: 'Buka Dompet',
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        );
      },
    );
  }
}
