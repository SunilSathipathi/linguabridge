import 'package:linguabridge/core/network/app_error.dart';

enum ConversationPhase {
  idle,
  recording,
  transcribing,
  translating,
  synthesizing,
  speaking,
  permissionDenied,
  failure,
}

enum ReplayState { off, dim, active, playing }

class TurnCardData {
  const TurnCardData({
    required this.sourceLanguage,
    required this.targetLanguage,
    this.transcript,
    this.translation,
    this.error,
  });

  final String sourceLanguage;
  final String targetLanguage;
  final String? transcript;
  final String? translation;
  final AppError? error;
}
