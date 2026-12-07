import 'package:flutter/material.dart';

import '../viewmodel/expedition_view_model.dart';
import '../widget/expeditions/destination_card.dart';
import '../widget/expeditions/pending_reward_tile.dart';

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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor:
                isError ? Theme.of(context).colorScheme.error : null,
          ),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        _showFeedbackIfNeeded();
        final vm = widget.viewModel;
        final selectedPet = vm.selectedPet;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pilih Peliharaan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (vm.pets.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Belum ada peliharaan.'),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: vm.pets.map((pet) {
                  final isSelected = selectedPet?.id == pet.id;
                  final onExp = vm.isPetOnExpedition(pet.id);
                  return ChoiceChip(
                    label: Text(
                      '${pet.name} (${pet.stage.label}, E:${pet.energy}${onExp ? ', Ekspedisi' : ''})',
                    ),
                    selected: isSelected,
                    onSelected: (_) => vm.selectPet(pet.id),
                  );
                }).toList(),
              ),
            const SizedBox(height: 20),
            Text(
              'Tujuan Ekspedisi',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (vm.isLoadingDestinations)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (vm.destinationsError != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        vm.destinationsError!,
                        textAlign: TextAlign.center,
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
              const Text('Tidak ada tujuan tersedia.')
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
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (vm.activeExpeditions.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Tidak ada ekspedisi berjalan.'),
                ),
              )
            else
              ...vm.activeExpeditions.map((expedition) {
                final remaining = expedition.remainingHours(vm.currentHour);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.directions_walk),
                    title: Text(
                      '${expedition.petName} → ${expedition.destinationName}',
                    ),
                    subtitle: Text(
                      'Berakhir di Jam ${expedition.endHour}',
                    ),
                    trailing: Chip(
                      label: Text('$remaining jam lagi'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                );
              }),
            const SizedBox(height: 20),
            Text(
              'Hadiah Menunggu Klaim',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (vm.pendingRewards.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Belum ada hadiah yang menunggu klaim.'),
                ),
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
