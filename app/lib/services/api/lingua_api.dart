import 'package:dio/dio.dart';
import 'package:linguabridge/core/network/dio_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lingua_api.g.dart';

class LinguaApi {
  LinguaApi(this._dio);

  final Dio _dio;

  Dio get dio => _dio;

  Future<SttDto> transcribe({
    required String sourceLanguageCode,
    required String audioFilePath,
    CancelToken? cancelToken,
  }) async {
    final MultipartFile audioFile = await MultipartFile.fromFile(audioFilePath);
    final Response<Map<String, dynamic>> response = await _dio
        .post<Map<String, dynamic>>(
          '/stt',
          data: FormData.fromMap(<String, dynamic>{
            'sourceLanguageCode': sourceLanguageCode,
            'audio': audioFile,
          }),
          cancelToken: cancelToken,
        );
    return SttDto.fromJson(response.data ?? const <String, dynamic>{});
  }

  Future<TranslateDto> translate({
    required String sourceText,
    required String sourceLanguageCode,
    required String targetLanguageCode,
    CancelToken? cancelToken,
  }) async {
    final Response<Map<String, dynamic>> response = await _dio
        .post<Map<String, dynamic>>(
          '/translate',
          data: <String, dynamic>{
            'text': sourceText,
            'sourceLanguageCode': sourceLanguageCode,
            'targetLanguageCode': targetLanguageCode,
          },
          cancelToken: cancelToken,
        );
    return TranslateDto.fromJson(response.data ?? const <String, dynamic>{});
  }

  Future<TtsDto> synthesize({
    required String translatedText,
    required String targetLanguageCode,
    CancelToken? cancelToken,
  }) async {
    final Response<Map<String, dynamic>> response = await _dio
        .post<Map<String, dynamic>>(
          '/tts',
          data: <String, dynamic>{
            'text': translatedText,
            'targetLanguageCode': targetLanguageCode,
          },
          cancelToken: cancelToken,
        );
    return TtsDto.fromJson(response.data ?? const <String, dynamic>{});
  }
}

class SttDto {
  const SttDto({required this.transcript});

  final String transcript;

  factory SttDto.fromJson(Map<String, dynamic> json) {
    return SttDto(
      transcript: _readString(json, <String>[
        'transcript',
        'text',
        'sourceText',
      ]),
    );
  }
}

class TranslateDto {
  const TranslateDto({required this.translation});

  final String translation;

  factory TranslateDto.fromJson(Map<String, dynamic> json) {
    return TranslateDto(
      translation: _readString(json, <String>[
        'translation',
        'translatedText',
        'targetText',
        'text',
      ]),
    );
  }
}

class TtsDto {
  const TtsDto({required this.audioId});

  final String audioId;

  factory TtsDto.fromJson(Map<String, dynamic> json) {
    return TtsDto(
      audioId: _readString(json, <String>['audioId', 'audioUrl', 'url', 'id']),
    );
  }
}

String _readString(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final Object? value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
  }
  throw const FormatException('Missing required response field');
}

@Riverpod(keepAlive: true)
LinguaApi linguaApi(Ref ref) {
  final Dio dio = ref.watch(dioClientProvider);
  return LinguaApi(dio);
}
