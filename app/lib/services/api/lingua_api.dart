import 'package:dio/dio.dart';
import 'package:linguabridge/core/network/dio_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lingua_api.g.dart';

class LinguaApi {
  LinguaApi(this._dio);

  final Dio _dio;

  Dio get dio => _dio;

  // TODO(W2-M2): Implement /stt, /translate, and /tts endpoints via Worker.
}

@Riverpod(keepAlive: true)
LinguaApi linguaApi(Ref ref) {
  final Dio dio = ref.watch(dioClientProvider);
  return LinguaApi(dio);
}
