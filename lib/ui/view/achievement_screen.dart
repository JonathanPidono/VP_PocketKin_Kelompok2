import 'package:flutter/material.dart';

import '../viewmodel/achievement_view_model.dart';

class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key, required this.viewModel});

  final AchievementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final achievements = viewModel.achievements;
        final theme = Theme.of(context);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pencapaian',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(
                    '${viewModel.unlockedCount}/${viewModel.totalCount} Terbuka',
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...achievements.map((achievement) {
              final unlocked = achievement.isUnlocked;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      unlocked ? Icons.emoji_events : Icons.lock_outline,
                      color: unlocked
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    achievement.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(achievement.description),
                      const SizedBox(height: 4),
                      Text(
                        unlocked
                            ? 'Terbuka pada Jam ${achievement.unlockedAtHour}'
                            : 'Terkunci',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: unlocked
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight:
                              unlocked ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  trailing: Chip(
                    label: Text('+${achievement.rewardCoins}'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
