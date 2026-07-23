import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linguabridge/core/network/app_error.dart';

/// Translation orchestration boundary.
///
/// W1-M2 uses a fake in-memory repository with deterministic delays.
abstract interface class TranslationRepository {
  const TranslationRepository();

  Future<String> transcribe({required String sourceLanguageCode});

  Future<String> translate({
    required String sourceText,
    required String sourceLanguageCode,
    required String targetLanguageCode,
  });

  Future<String> synthesize({
    required String translatedText,
    required String targetLanguageCode,
  });

  Future<void> simulateSpeakingPlayback();
}

final translationRepositoryProvider = Provider<TranslationRepository>((
  Ref ref,
) {
  return const FakeTranslationRepository();
});

final class PipelineFailure implements Exception {
  const PipelineFailure(this.error, {this.transient = false});

  final AppError error;
  final bool transient;
}

final class FakeTranslationRepository implements TranslationRepository {
  const FakeTranslationRepository();

  @override
  Future<String> transcribe({required String sourceLanguageCode}) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return switch (sourceLanguageCode) {
      'ta' => 'வணக்கம், நீங்கள் எப்படி இருக்கிறீர்கள்?',
      'te' => 'నమస్కారం, మీరు ఎలా ఉన్నారు?',
      'hi' => 'नमस्ते, आप कैसे हैं?',
      _ => 'Hello, how are you?',
    };
  }

  @override
  Future<String> translate({
    required String sourceText,
    required String sourceLanguageCode,
    required String targetLanguageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));

    if (sourceLanguageCode == targetLanguageCode) {
      throw const PipelineFailure(UnsupportedLanguage('duplicate-language'));
    }

    if (targetLanguageCode == 'te') {
      return 'నమస్కారం, మీరు ఎలా ఉన్నారు?';
    }
    if (targetLanguageCode == 'ta') {
      return 'வணக்கம், நீங்கள் எப்படி இருக்கிறீர்கள்?';
    }
    if (targetLanguageCode == 'hi') {
      return 'नमस्ते, आप कैसे हैं?';
    }

    return 'Hello, how are you?';
  }

  @override
  Future<String> synthesize({
    required String translatedText,
    required String targetLanguageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    return 'fake-audio://$targetLanguageCode/${translatedText.hashCode.abs()}';
  }

  @override
  Future<void> simulateSpeakingPlayback() {
    return Future<void>.delayed(const Duration(milliseconds: 1600));
  }
}
