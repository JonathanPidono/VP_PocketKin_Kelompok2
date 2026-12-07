import 'package:flutter/material.dart';

import '../../../domain/models/achievement.dart';

class AchievementBanner extends StatelessWidget {
  const AchievementBanner({
    super.key,
    required this.achievement,
    required this.onDismiss,
  });

  final Achievement achievement;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 0,
      color: Colors.green.shade50,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.green.shade200),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.emoji_events,
              color: Colors.green.shade800,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Pencapaian Terbuka: ${achievement.name}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.green.shade900,
                    ),
                  ),
                  Text(
                    '+${achievement.rewardCoins} koin (Jam ${achievement.unlockedAtHour})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.green.shade800,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              icon: Icon(Icons.close, color: Colors.green.shade900),
              tooltip: 'Tutup',
            ),
          ],
        ),
      ),
    );
  }
}
