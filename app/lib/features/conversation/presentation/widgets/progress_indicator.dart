import 'package:flutter/material.dart';

import 'package:linguabridge/features/conversation/presentation/widgets/conversation_ui_models.dart';

class PhaseProgressIndicator extends StatelessWidget {
  const PhaseProgressIndicator({super.key, required this.phase});

  final ConversationPhase phase;

  @override
  Widget build(BuildContext context) {
    final String announcement = switch (phase) {
      ConversationPhase.idle => '',
      ConversationPhase.recording => 'Recording',
      ConversationPhase.transcribing => 'Transcribing',
      ConversationPhase.translating => 'Translating',
      ConversationPhase.synthesizing => 'Generating audio',
      ConversationPhase.speaking => 'Translation ready',
      ConversationPhase.failure => 'Error',
      ConversationPhase.offline => 'You are offline',
      ConversationPhase.permissionDenied => 'Microphone access denied',
    };

    if (announcement.isEmpty) {
      return const SizedBox.shrink();
    }

    return ExcludeSemantics(
      excluding: false,
      child: Semantics(
        liveRegion: true,
        label: announcement,
        child: const SizedBox.shrink(),
      ),
    );
  }
}
