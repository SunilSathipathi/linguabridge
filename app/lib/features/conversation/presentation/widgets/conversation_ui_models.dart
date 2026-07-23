import 'package:linguabridge/core/network/app_error.dart';

export 'package:linguabridge/features/conversation/application/conversation_phase.dart';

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
