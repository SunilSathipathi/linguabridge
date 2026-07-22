import 'package:flutter/material.dart';

import 'package:linguabridge/features/conversation/presentation/widgets/conversation_ui_models.dart';

class CancelControl extends StatelessWidget {
  const CancelControl({
    super.key,
    required this.phase,
    required this.onCancel,
  });

  final ConversationPhase phase;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    if (!_isVisible(phase)) {
      return const SizedBox.shrink();
    }

    if (phase == ConversationPhase.recording) {
      return TextButton(onPressed: onCancel, child: const Text('Cancel'));
    }

    return FilledButton.tonalIcon(
      onPressed: onCancel,
      icon: const Icon(Icons.close_rounded),
      label: const Text('Cancel'),
      style: FilledButton.styleFrom(
        minimumSize: const Size(140, 56),
        shape: const StadiumBorder(),
      ),
    );
  }

  bool _isVisible(ConversationPhase currentPhase) {
    return currentPhase == ConversationPhase.recording ||
        currentPhase == ConversationPhase.transcribing ||
        currentPhase == ConversationPhase.translating ||
        currentPhase == ConversationPhase.synthesizing;
  }
}
