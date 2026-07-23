import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linguabridge/core/network/app_error.dart';
import 'package:linguabridge/services/api/lingua_api.dart';

/// Translation orchestration boundary.
abstract interface class TranslationRepository {
  const TranslationRepository();

  Future<String> transcribe({
    required String sourceLanguageCode,
    required String audioFilePath,
  });

  Future<String> translate({
    required String sourceText,
    required String sourceLanguageCode,
    required String targetLanguageCode,
  });

  Future<String> synthesize({
    required String translatedText,
    required String targetLanguageCode,
  });
}

final translationRepositoryProvider = Provider<TranslationRepository>((
  Ref ref,
) {
  final LinguaApi api = ref.watch(linguaApiProvider);
  return WorkerTranslationRepository(api);
});

final class PipelineFailure implements Exception {
  const PipelineFailure(this.error, {this.transient = false});

  final AppError error;
  final bool transient;
}

final class WorkerTranslationRepository implements TranslationRepository {
  WorkerTranslationRepository(this._api);

  final LinguaApi _api;

  @override
  Future<String> transcribe({
    required String sourceLanguageCode,
    required String audioFilePath,
  }) async {
    try {
      final SttDto dto = await _api.transcribe(
        sourceLanguageCode: sourceLanguageCode,
        audioFilePath: audioFilePath,
      );
      return dto.transcript;
    } on DioException catch (error) {
      _throwMappedFailure(error);
    } on FormatException catch (error) {
      throw PipelineFailure(Unknown(error));
    }
  }

  @override
  Future<String> translate({
    required String sourceText,
    required String sourceLanguageCode,
    required String targetLanguageCode,
  }) async {
    if (sourceLanguageCode == targetLanguageCode) {
      throw const PipelineFailure(UnsupportedLanguage('duplicate-language'));
    }

    try {
      final TranslateDto dto = await _api.translate(
        sourceText: sourceText,
        sourceLanguageCode: sourceLanguageCode,
        targetLanguageCode: targetLanguageCode,
      );
      return dto.translation;
    } on DioException catch (error) {
      _throwMappedFailure(error);
    } on FormatException catch (error) {
      throw PipelineFailure(Unknown(error));
    }
  }

  @override
  Future<String> synthesize({
    required String translatedText,
    required String targetLanguageCode,
  }) async {
    try {
      final TtsDto dto = await _api.synthesize(
        translatedText: translatedText,
        targetLanguageCode: targetLanguageCode,
      );
      return dto.audioId;
    } on DioException catch (error) {
      _throwMappedFailure(error);
    } on FormatException catch (error) {
      throw PipelineFailure(Unknown(error));
    }
  }

  Never _throwMappedFailure(DioException error) {
    throw PipelineFailure(_toAppError(error), transient: _isTransient(error));
  }

  AppError _toAppError(DioException error) {
    final int? statusCode = error.response?.statusCode;
    if (statusCode == 429) {
      return const RateLimited();
    }

    if (error.type == DioExceptionType.connectionError) {
      return const Offline();
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const Timeout();
    }

    if (statusCode != null) {
      final String? message = _extractMessage(error.response?.data);
      return ServerError(statusCode, message);
    }

    return Unknown(error);
  }

  bool _isTransient(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return true;
    }

    final int? statusCode = error.response?.statusCode;
    return statusCode != null && statusCode >= 500 && statusCode < 600;
  }

  String? _extractMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final Object? message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
      final Object? error = data['error'];
      if (error is String && error.trim().isNotEmpty) {
        return error;
      }
    }
    return null;
  }
}
