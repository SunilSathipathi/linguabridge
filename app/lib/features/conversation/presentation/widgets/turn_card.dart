import 'package:flutter/material.dart';

import 'package:linguabridge/core/network/app_error.dart';
import 'package:linguabridge/core/theme/spacing.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/conversation_ui_models.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/error_strip.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/replay_button.dart';

class TurnCard extends StatelessWidget {
  const TurnCard({
    super.key,
    required this.turn,
    required this.phase,
    this.onRetry,
    this.onReplay,
  });

  final TurnCardData turn;
  final ConversationPhase phase;
  final VoidCallback? onRetry;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool showSourceShimmer = phase == ConversationPhase.transcribing;
    final bool showTargetShimmer = phase == ConversationPhase.translating;
    final bool showError =
        turn.error != null || phase == ConversationPhase.failure;
    final ReplayState replayState = _replayStateFromPhase(phase);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Card(
        elevation: phase == ConversationPhase.speaking ? 2 : 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(kSpaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _LabelRow(
                icon: Icons.mic_rounded,
                label: turn.sourceLanguage,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 6),
              if (showSourceShimmer)
                const _ShimmerLine(widthFactor: 0.82)
              else
                Text(
                  turn.transcript ?? 'Listening...',
                  style: theme.textTheme.displaySmall,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: kSpaceLg),
              Divider(height: 1, color: colorScheme.outlineVariant),
              const SizedBox(height: kSpaceLg),
              _LabelRow(
                icon: Icons.arrow_forward_rounded,
                label: turn.targetLanguage,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 6),
              if (showError)
                ErrorStrip(
                  error: turn.error ?? const Timeout(),
                  onRetry: onRetry,
                )
              else if (showTargetShimmer)
                const _ShimmerLine(widthFactor: 0.66)
              else
                Text(
                  turn.translation ?? 'Translation pending...',
                  style: theme.textTheme.displaySmall,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: kSpaceMd),
              ReplayButton(state: replayState, onTap: onReplay),
            ],
          ),
        ),
      ),
    );
  }

  ReplayState _replayStateFromPhase(ConversationPhase current) {
    if (current == ConversationPhase.transcribing ||
        current == ConversationPhase.translating) {
      return ReplayState.off;
    }
    if (current == ConversationPhase.synthesizing) {
      return ReplayState.dim;
    }
    if (current == ConversationPhase.failure ||
        current == ConversationPhase.offline) {
      return ReplayState.off;
    }
    if (current == ConversationPhase.speaking) {
      return ReplayState.playing;
    }
    return ReplayState.active;
  }
}

class _LabelRow extends StatelessWidget {
  const _LabelRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: color),
        const SizedBox(width: kSpaceSm),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 34,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
