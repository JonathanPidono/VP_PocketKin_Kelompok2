import 'package:flutter/material.dart';

import '../../../domain/models/pet_status.dart';
import '../viewmodel/expedition_view_model.dart';
import '../widget/expeditions/destination_card.dart';
import '../widget/expeditions/pending_reward_tile.dart';
import '../widget/shared/app_snack_bar.dart';

class ExpeditionScreen extends StatefulWidget {
  const ExpeditionScreen({super.key, required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  State<ExpeditionScreen> createState() => _ExpeditionScreenState();
}

class _ExpeditionScreenState extends State<ExpeditionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.viewModel.destinations.isEmpty &&
          !widget.viewModel.isLoadingDestinations) {
        widget.viewModel.loadDestinations();
      }
    });
  }

  void _showFeedbackIfNeeded() {
    final message = widget.viewModel.feedbackMessage;
    if (message == null) return;
    final isError = widget.viewModel.isFeedbackError;
    widget.viewModel.clearFeedback();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppSnackBar.show(context, message, isError: isError);
    });
  }

  Color _statusDotColor(PetStatus status) => switch (status) {
        PetStatus.sehat => Colors.green,
        PetStatus.lapar => Colors.orange,
        PetStatus.lelah => Colors.amber,
        PetStatus.sakit => Colors.red,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        _showFeedbackIfNeeded();
        final vm = widget.viewModel;
        final selectedPet = vm.selectedPet;
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pilih Peliharaan',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (vm.pets.isEmpty)
              _OutlinedEmptyCard(message: 'Belum ada peliharaan.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: vm.pets.map((pet) {
                  final isSelected = selectedPet?.id == pet.id;
                  final onExp = vm.isPetOnExpedition(pet.id);
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => vm.selectPet(pet.id),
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
                              color: _statusDotColor(pet.status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                pet.name,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${pet.stage.label} • Energi ${pet.energy}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          if (onExp) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.explore,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 20),
            Text(
              'Tujuan Ekspedisi',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (vm.isLoadingDestinations)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (vm.destinationsError != null)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        vm.destinationsError!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.red.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: vm.loadDestinations,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (vm.destinations.isEmpty)
              _OutlinedEmptyCard(message: 'Tidak ada tujuan tersedia.')
            else
              ...vm.destinations.map(
                (destination) => DestinationCard(
                  destination: destination,
                  canDepart: !vm.isDeparting && selectedPet != null,
                  onDepart: () => vm.depart(destination),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              'Ekspedisi Berjalan',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (vm.activeExpeditions.isEmpty)
              _OutlinedEmptyCard(message: 'Tidak ada ekspedisi berjalan.')
            else
              ...vm.activeExpeditions.map((expedition) {
                final remaining = expedition.remainingHours(vm.currentHour);
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.explore, color: colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${expedition.petName} → ${expedition.destinationName}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Berakhir di Jam ${expedition.endHour}',
                                style: theme.textTheme.bodySmall?.copyWith(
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
                            color: Colors.indigo.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$remaining jam lagi',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.indigo.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 20),
            Text(
              'Hadiah Menunggu Klaim',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (vm.pendingRewards.isEmpty)
              _OutlinedEmptyCard(
                message: 'Belum ada hadiah yang menunggu klaim.',
              )
            else
              ...vm.pendingRewards.map(
                (reward) => PendingRewardTile(
                  reward: reward,
                  isClaimingThis: vm.isClaimingReward(reward.id),
                  isAnyClaiming: vm.isClaiming,
                  onClaim: () => vm.claimReward(reward),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OutlinedEmptyCard extends StatelessWidget {
  const _OutlinedEmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
