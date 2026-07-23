import 'dart:math';

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio);

  final Dio _dio;
  static const Duration _minJitterDelay = Duration(milliseconds: 150);
  static const int _jitterRangeMs = 300;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.type == DioExceptionType.cancel) {
      handler.next(err);
      return;
    }

    final RequestOptions requestOptions = err.requestOptions;
    final bool hasRetried = requestOptions.extra['hasRetried'] == true;

    if (!hasRetried && _isRetryable(err)) {
      requestOptions.extra['hasRetried'] = true;
      try {
        final int jitterMs =
            _minJitterDelay.inMilliseconds +
            Random().nextInt(_jitterRangeMs + 1);
        await Future<void>.delayed(Duration(milliseconds: jitterMs));

        final Response<dynamic> response = await _dio.fetch<dynamic>(
          requestOptions,
        );
        handler.resolve(response);
        return;
      } on DioException catch (retryError) {
        handler.next(retryError);
        return;
      }
    }

    handler.next(err);
  }

  bool _isRetryable(DioException exception) {
    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.receiveTimeout ||
        exception.type == DioExceptionType.sendTimeout) {
      return true;
    }

    final int? statusCode = exception.response?.statusCode;
    return statusCode != null && statusCode >= 500 && statusCode < 600;
  }
}
