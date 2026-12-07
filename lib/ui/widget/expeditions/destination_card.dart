import 'package:flutter/material.dart';

import '../../../domain/models/destination.dart';

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    required this.canDepart,
    required this.onDepart,
  });

  final Destination destination;
  final bool canDepart;
  final VoidCallback onDepart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    destination.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text('${destination.durationHours} jam'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Syarat: ${destination.minStage.label} • Min Energi ${destination.minEnergy} (Biaya ${destination.energyCost})',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Hadiah: ${destination.coinMin}–${destination.coinMax} koin + peluang item',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: canDepart ? onDepart : null,
                icon: const Icon(Icons.explore),
                label: const Text('Berangkat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
