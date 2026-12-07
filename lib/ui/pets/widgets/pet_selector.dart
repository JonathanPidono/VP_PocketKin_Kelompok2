import 'package:flutter/material.dart';

import '../../../domain/models/pet.dart';
import '../../../domain/models/pet_status.dart';

class PetSelector extends StatelessWidget {
  const PetSelector({
    super.key,
    required this.pets,
    required this.activePetId,
    required this.onSelectPet,
    this.expeditionPetIds = const {},
  });

  final List<Pet> pets;
  final String? activePetId;
  final ValueChanged<String> onSelectPet;
  final Set<String> expeditionPetIds;

  Color _statusColor(PetStatus status) => switch (status) {
        PetStatus.sakit => Colors.red,
        PetStatus.lapar => Colors.orange,
        PetStatus.lelah => Colors.amber,
        PetStatus.sehat => Colors.green,
      };

  @override
  Widget build(BuildContext context) {
    if (pets.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: pets.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final pet = pets[index];
          final isSelected = pet.id == activePetId;
          final isOnExpedition = expeditionPetIds.contains(pet.id);
          final statusColor = _statusColor(pet.status);

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelectPet(pet.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            pet.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                          ),
                          if (isOnExpedition) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.explore,
                              size: 14,
                              color: colorScheme.primary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${pet.stage.label} • ${pet.status.label}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}