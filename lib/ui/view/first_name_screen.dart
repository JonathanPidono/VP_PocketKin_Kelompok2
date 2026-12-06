import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/rules/game_rules.dart';
import '../viewmodel/pet_view_model.dart';

class FirstNameScreen extends StatefulWidget {
  const FirstNameScreen({
    super.key,
    this.viewModel,
    this.onPetCreated,
  });

  final PetViewModel? viewModel;
  final VoidCallback? onPetCreated;

  @override
  State<FirstNameScreen> createState() => _FirstNameScreenState();
}

class _FirstNameScreenState extends State<FirstNameScreen> {
  final _nameController = TextEditingController();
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
    _nameController.dispose();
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

  Future<void> _submit() async {
    final vm = _viewModel;
    if (vm == null) return;

    final success = await vm.adoptPet(_nameController.text);
    if (success && mounted) {
      widget.onPetCreated?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = _viewModel!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ListenableBuilder(
                listenable: vm,
                builder: (context, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.pets,
                        size: 64,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Selamat Datang di PiaraKu',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Beri nama peliharaan pertamamu untuk memulai.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _nameController,
                        maxLength: GameRules.maxPetNameLength,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          labelText: 'Nama Peliharaan',
                          hintText: '1-12 karakter',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: vm.isBusy ? null : _submit,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('Mulai Merawat'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}