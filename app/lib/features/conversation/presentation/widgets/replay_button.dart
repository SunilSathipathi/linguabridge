import 'package:flutter/material.dart';

import 'package:linguabridge/features/conversation/presentation/widgets/conversation_ui_models.dart';

class ReplayButton extends StatelessWidget {
  const ReplayButton({super.key, required this.state, this.onTap});

  final ReplayState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (state == ReplayState.off) {
      return const SizedBox.shrink();
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool enabled = state == ReplayState.active || state == ReplayState.playing;
    final bool isPlaying = state == ReplayState.playing;
    final double opacity = state == ReplayState.dim ? 0.38 : 1;

    return Opacity(
      opacity: opacity,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: isPlaying
            ? 'Playing translation'
            : enabled
            ? 'Replay translation, button'
            : 'Replay translation, dimmed',
        child: FilledButton.tonalIcon(
          onPressed: enabled ? onTap : null,
          icon: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: isPlaying ? 0.6 : 1,
            child: const Icon(Icons.volume_up_rounded),
          ),
          label: const Text('Replay'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}
