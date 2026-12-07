import 'package:flutter/material.dart';

import '../../../domain/models/pending_reward.dart';

class PendingRewardTile extends StatelessWidget {
  const PendingRewardTile({
    super.key,
    required this.reward,
    required this.isClaimingThis,
    required this.isAnyClaiming,
    required this.onClaim,
  });

  final PendingReward reward;
  final bool isClaimingThis;
  final bool isAnyClaiming;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.card_giftcard),
        title: Text('${reward.petName} — ${reward.destinationName}'),
        subtitle: Text('Selesai pada Jam ${reward.completedHour}'),
        trailing: FilledButton(
          onPressed: isAnyClaiming ? null : onClaim,
          child: isClaimingThis
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Klaim'),
        ),
      ),
    );
  }
}
