import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/item.dart';
import '../../domain/rules/game_rules.dart';
import '../viewmodel/pet_view_model.dart';
import '../widget/pets/pet_selector.dart';
import '../widget/pets/pet_status_card.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({
    super.key,
    this.viewModel,
  });

  final PetViewModel? viewModel;

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  static const List<Item> _feedableItems = [
    Item.biskuit,
    Item.ikanBakar,
    Item.obat,
    Item.vitamin,
  ];

  PetViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final resolved = widget.viewModel ?? context.read<PetViewModel>();
    if (_viewModel != resolved) {
      _viewModel?.removeListener(_handleFeedback);
      _viewModel = resolved;
      _viewModel!.addListener(_handleFeedback);
    }
  }

  @override
  void dispose() {
    _viewModel?.removeListener(_handleFeedback);
    super.dispose();
  }

  void _handleFeedback() {
    if (!mounted) return;
    final messages = _viewModel?.consumeFeedbackMessages() ?? const [];
    if (messages.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    for (final message in messages) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _itemEffectLabel(Item item) => switch (item.id) {
        'biskuit' => 'Lapar ${GameRules.biskuitHungerDelta}',
        'ikan' => 'Lapar ${GameRules.ikanBakarHungerDelta}',
        'obat' =>
          'Lapar ${GameRules.obatHungerDelta}, Senang +${GameRules.obatHappinessDelta} (khusus Sakit)',
        'vitamin' => 'Energi +${GameRules.vitaminEnergyDelta} (1x/hari)',
        _ => '',
      };

  Future<void> _showFeedSheet(PetViewModel vm) async {
    final selectedItemId = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Item dari Tas',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                ..._feedableItems.map((item) {
                  final stock = vm.itemQuantity(item.id);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.name),
                    subtitle: Text(_itemEffectLabel(item)),
                    trailing: Chip(
                      label: Text('Stok: $stock'),
                    ),
                    onTap: () => Navigator.of(sheetContext).pop(item.id),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selectedItemId != null && mounted) {
      await vm.feedPet(selectedItemId);
    }
  }

  Future<void> _showAdoptDialog(
    PetViewModel vm, {
    required bool isFree,
  }) async {
    final enteredName = await showDialog<String>(
      context: context,
      builder: (_) => _AdoptPetDialog(isFree: isFree),
    );

    if (enteredName != null && mounted) {
      await vm.adoptPet(enteredName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = _viewModel!;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final activePet = vm.activePet;

        if (activePet == null) {
          return _EmptyPetsView(
            isBusy: vm.isBusy,
            onFreeAdopt: () => _showAdoptDialog(vm, isFree: true),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PetSelector(
                pets: vm.pets,
                activePetId: vm.activePetId,
                expeditionPetIds: vm.expeditionPetIds,
                onSelectPet: vm.selectPet,
              ),
              const SizedBox(height: 16),
              PetStatusCard(
                pet: activePet,
                activityLabel: vm.activePetActivityLabel,
                isOnExpedition: vm.isActivePetOnExpedition,
              ),
              const SizedBox(height: 20),
              Text(
                'Aksi Peliharaan',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: vm.isBusy ? null : () => _showFeedSheet(vm),
                    icon: const Icon(Icons.restaurant),
                    label: const Text('Beri Makan'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: vm.isBusy ? null : vm.playWithActivePet,
                    icon: const Icon(Icons.sports_esports),
                    label: const Text('Main'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: vm.isBusy ? null : vm.sleepActivePet,
                    icon: const Icon(Icons.bedtime),
                    label: const Text('Tidur (+3 Jam)'),
                  ),
                  OutlinedButton.icon(
                    onPressed: vm.isBusy ? null : vm.skipOneHour,
                    icon: const Icon(Icons.fast_forward),
                    label: const Text('Lewati 1 Jam'),
                  ),
                  OutlinedButton.icon(
                    onPressed: vm.isBusy
                        ? null
                        : () => _showAdoptDialog(vm, isFree: false),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Adopsi'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyPetsView extends StatelessWidget {
  const _EmptyPetsView({
    required this.isBusy,
    required this.onFreeAdopt,
  });

  final bool isBusy;
  final VoidCallback onFreeAdopt;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pets_outlined,
              size: 56,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Tidak ada peliharaan tersisa',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Kamu bisa mengadopsi satu peliharaan baru secara gratis. Koin dan isi tasmu tetap tersimpan.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: isBusy ? null : onFreeAdopt,
              icon: const Icon(Icons.favorite_outline),
              label: const Text('Adopsi Gratis'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdoptPetDialog extends StatefulWidget {
  const _AdoptPetDialog({required this.isFree});

  final bool isFree;

  @override
  State<_AdoptPetDialog> createState() => _AdoptPetDialogState();
}

class _AdoptPetDialogState extends State<_AdoptPetDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isFree ? 'Adopsi Gratis' : 'Adopsi Peliharaan Baru'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isFree
                ? 'Gratis tanpa syarat (FR-PET-08).'
                : 'Biaya ${GameRules.adoptCostCoins} koin dan butuh minimal 1 peliharaan Remaja.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: GameRules.maxPetNameLength,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Nama Peliharaan',
              hintText: '1-12 karakter, unik',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Adopsi'),
        ),
      ],
    );
  }
}