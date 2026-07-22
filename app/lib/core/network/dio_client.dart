import 'package:dio/dio.dart';
import 'package:linguabridge/core/config/env.dart';
import 'package:linguabridge/core/network/retry_interceptor.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dio_client.g.dart';

@Riverpod(keepAlive: true)
Dio dioClient(Ref ref) {
  final Env env = ref.watch(envProvider);
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: env.workerBaseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  dio.interceptors.add(RetryInterceptor(dio));
  return dio;
}
