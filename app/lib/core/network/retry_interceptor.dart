import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio);

  final Dio _dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions requestOptions = err.requestOptions;
    final bool hasRetried = requestOptions.extra['hasRetried'] == true;

    if (!hasRetried && _isRetryable(err)) {
      requestOptions.extra['hasRetried'] = true;
      try {
        final Response<dynamic> response = await _dio.fetch<dynamic>(
          requestOptions,
        );
        handler.resolve(response);
        return;
      } on DioException {
        // TODO(W2-M2): Add jittered backoff based on product rules.
      }
    }

    handler.next(err);
  }

  bool _isRetryable(DioException exception) {
    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.receiveTimeout) {
      return true;
    }

    final int? statusCode = exception.response?.statusCode;
    return statusCode != null && statusCode >= 500 && statusCode < 600;
  }
}
