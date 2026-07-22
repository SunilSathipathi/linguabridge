import 'package:flutter/material.dart';

import 'package:linguabridge/features/conversation/presentation/widgets/amplitude_ring.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/conversation_ui_models.dart';

class MicButton extends StatelessWidget {
  const MicButton({
    super.key,
    required this.phase,
    required this.languageName,
    this.amplitude = 0,
    this.disabled = false,
    this.onTap,
    this.size = 88,
  });

  final ConversationPhase phase;
  final String languageName;
  final double amplitude;
  final bool disabled;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isRecording = phase == ConversationPhase.recording;
    final bool isPermissionDenied = phase == ConversationPhase.permissionDenied;
    final bool isDisabled = disabled || onTap == null;

    final IconData icon = isPermissionDenied
        ? Icons.mic_off_rounded
        : isRecording
        ? Icons.stop_rounded
        : Icons.mic_rounded;

    final Color background = isDisabled || isPermissionDenied
        ? colorScheme.primaryContainer
        : colorScheme.primary;

    final Color foreground = isDisabled || isPermissionDenied
        ? colorScheme.onPrimaryContainer
        : colorScheme.onPrimary;

    final String semanticsLabel = isPermissionDenied
        ? 'Microphone off, double-tap to enable'
        : isRecording
        ? 'Recording, double-tap to stop'
        : isDisabled
        ? 'Microphone disabled, other side is recording'
        : 'Microphone, $languageName, double-tap to record';

    return Opacity(
      opacity: isDisabled ? 0.38 : 1,
      child: Semantics(
        button: true,
        enabled: !isDisabled,
        label: semanticsLabel,
        child: SizedBox(
          width: size + 24,
          height: size + 24,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              AmplitudeRing(
                isActive: isRecording && !isDisabled,
                amplitude: amplitude,
                size: size,
              ),
              Material(
                color: Colors.transparent,
                child: InkResponse(
                  onTap: isDisabled ? null : onTap,
                  radius: size * 0.58,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: background,
                      shape: BoxShape.circle,
                      boxShadow: isDisabled
                          ? null
                          : <BoxShadow>[
                              BoxShadow(
                                color: colorScheme.shadow.withValues(
                                  alpha: isRecording ? 0.34 : 0.22,
                                ),
                                blurRadius: isRecording ? 28 : 16,
                                offset: Offset(0, isRecording ? 8 : 4),
                              ),
                            ],
                    ),
                    child: Icon(icon, size: 40, color: foreground),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
