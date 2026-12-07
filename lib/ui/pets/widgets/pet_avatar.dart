import 'package:flutter/material.dart';

import '../../../domain/models/pet_stage.dart';
import '../../../domain/models/pet_status.dart';

class PetAvatar extends StatelessWidget {
  const PetAvatar({
    super.key,
    required this.stage,
    required this.status,
    this.isOnExpedition = false,
  });

  final PetStage stage;
  final PetStatus status;
  final bool isOnExpedition;

  double get _bodyWidth => switch (stage) {
        PetStage.bayi => 76,
        PetStage.remaja => 92,
        PetStage.dewasa => 108,
      };

  double get _bodyHeight => switch (stage) {
        PetStage.bayi => 64,
        PetStage.remaja => 76,
        PetStage.dewasa => 88,
      };

  Color get _roomColor {
    if (isOnExpedition) return Colors.blueGrey.shade50;
    return switch (status) {
      PetStatus.sakit => Colors.red.shade50,
      PetStatus.lapar => Colors.orange.shade50,
      PetStatus.lelah => Colors.indigo.shade50,
      PetStatus.sehat => Colors.green.shade50,
    };
  }

  Color get _bodyColor =>
      status == PetStatus.sakit ? const Color(0xFFD7CCC8) : const Color(0xFFFFCC80);

  Color get _earInnerColor =>
      status == PetStatus.sakit ? const Color(0xFFBCAAA4) : const Color(0xFFFFAB91);

  Widget _buildStatusBadge() {
    if (isOnExpedition) {
      return const _MoodBadge(icon: Icons.explore, label: 'Berpetualang');
    }
    return switch (status) {
      PetStatus.sehat => const _MoodBadge(icon: Icons.favorite, label: 'Ceria'),
      PetStatus.lapar => const _MoodBadge(icon: Icons.restaurant, label: 'Lapar!'),
      PetStatus.lelah => const _MoodBadge(icon: Icons.bedtime, label: 'Zzz'),
      PetStatus.sakit => const _MoodBadge(icon: Icons.healing, label: 'Sakit'),
    };
  }

  Widget _buildFace() {
    final eyeStyle = TextStyle(
      fontSize: stage == PetStage.bayi ? 14 : 16,
      fontWeight: FontWeight.w800,
      color: const Color(0xFF3E2723),
      height: 1,
    );

    final (eyes, mouth) = switch (status) {
      PetStatus.sehat => ('●   ●', '◡'),
      PetStatus.lapar => ('●   ●', 'o'),
      PetStatus.lelah => ('—   —', '︶'),
      PetStatus.sakit => ('x   x', '~'),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(eyes, style: eyeStyle),
        const SizedBox(height: 4),
        Text(mouth, style: eyeStyle.copyWith(fontSize: 15)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 152,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _roomColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 22,
            child: Container(
              width: _bodyWidth * 0.85,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Opacity(
            opacity: isOnExpedition ? 0.45 : 1.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (stage == PetStage.dewasa)
                  const Icon(
                    Icons.workspace_premium,
                    size: 22,
                    color: Colors.amber,
                  ),
                SizedBox(
                  width: _bodyWidth + 16,
                  height: _bodyHeight + 14,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Positioned(
                        top: 2,
                        left: 14,
                        child: _CatEar(
                          outerColor: _bodyColor,
                          innerColor: _earInnerColor,
                          angle: -0.3,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 14,
                        child: _CatEar(
                          outerColor: _bodyColor,
                          innerColor: _earInnerColor,
                          angle: 0.3,
                        ),
                      ),
                      Container(
                        width: _bodyWidth,
                        height: _bodyHeight,
                        decoration: BoxDecoration(
                          color: _bodyColor,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(_bodyWidth * 0.5),
                            bottom: Radius.circular(_bodyWidth * 0.36),
                          ),
                          border: Border.all(
                            color: const Color(0xFF5D4037),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: _buildFace(),
                      ),
                      if (stage != PetStage.bayi)
                        Positioned(
                          bottom: 6,
                          child: Container(
                            width: _bodyWidth * 0.42,
                            height: 6,
                            decoration: BoxDecoration(
                              color: stage == PetStage.dewasa
                                  ? Colors.amber.shade700
                                  : Colors.teal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: _buildStatusBadge(),
          ),
        ],
      ),
    );
  }
}

class _CatEar extends StatelessWidget {
  const _CatEar({
    required this.outerColor,
    required this.innerColor,
    required this.angle,
  });

  final Color outerColor;
  final Color innerColor;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: outerColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF5D4037), width: 2),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: innerColor,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class _MoodBadge extends StatelessWidget {
  const _MoodBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF5D4037)),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}