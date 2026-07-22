import 'package:flutter/material.dart';

class AmplitudeRing extends StatelessWidget {
  const AmplitudeRing({
    super.key,
    required this.amplitude,
    this.size = 88,
    this.isActive = false,
  });

  final double amplitude;
  final double size;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    if (!isActive) {
      return const SizedBox.shrink();
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final double clampedAmplitude = amplitude.clamp(0.0, 1.0);
    final double expansion = 20 * clampedAmplitude;

    return IgnorePointer(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: size + expansion,
        height: size + expansion,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.65),
            width: 3,
          ),
        ),
      ),
    );
  }
}
