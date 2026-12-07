import 'package:flutter/material.dart';

import '../../../domain/models/pet.dart';
import '../../../domain/models/pet_status.dart';
import '../../../domain/rules/game_rules.dart';
import 'pet_avatar.dart';

class PetStatusCard extends StatelessWidget {
  const PetStatusCard({
    super.key,
    required this.pet,
    required this.activityLabel,
    this.isOnExpedition = false,
  });

  final Pet pet;
  final String activityLabel;
  final bool isOnExpedition;

  Color _statusForeground(PetStatus status) => switch (status) {
        PetStatus.sakit => Colors.red.shade800,
        PetStatus.lapar => Colors.orange.shade800,
        PetStatus.lelah => Colors.amber.shade900,
        PetStatus.sehat => Colors.green.shade800,
      };

  Color _statusBackground(PetStatus status) => switch (status) {
        PetStatus.sakit => Colors.red.shade50,
        PetStatus.lapar => Colors.orange.shade50,
        PetStatus.lelah => Colors.amber.shade50,
        PetStatus.sehat => Colors.green.shade50,
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${pet.stage.label} • Usia ${pet.ageHours} jam • CP ${pet.carePoints}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBackground(pet.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pet.status.label,
                    style: textTheme.labelMedium?.copyWith(
                      color: _statusForeground(pet.status),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
              PetAvatar(
                stage: pet.stage,
                status: pet.status,
                isOnExpedition: isOnExpedition,
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  isOnExpedition ? Icons.explore : Icons.home_outlined,
                  size: 18,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    activityLabel,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (pet.consecutiveSickHours > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Sakit berturut-turut: ${pet.consecutiveSickHours}/${GameRules.runawaySickHours} jam',
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Divider(height: 24),
            _StatBarRow(
              label: 'Lapar',
              value: pet.hunger,
              color: Colors.orange,
            ),
            const SizedBox(height: 10),
            _StatBarRow(
              label: 'Senang',
              value: pet.happiness,
              color: Colors.pink,
            ),
            const SizedBox(height: 10),
            _StatBarRow(
              label: 'Energi',
              value: pet.energy,
              color: Colors.teal,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBarRow extends StatelessWidget {
  const _StatBarRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = (value / GameRules.maxStat).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Text(
              '$value / ${GameRules.maxStat}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            color: color,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          ),
        ),
      ],
    );
  }
}