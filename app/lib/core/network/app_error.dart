sealed class AppError {
  const AppError();
}

final class Offline extends AppError {
  const Offline();
}

final class Timeout extends AppError {
  const Timeout();
}

final class RateLimited extends AppError {
  const RateLimited();
}

final class ServerError extends AppError {
  const ServerError(this.statusCode, this.message);

  final int statusCode;
  final String? message;
}

final class UnsupportedLanguage extends AppError {
  const UnsupportedLanguage(this.languageCode);

  final String languageCode;
}

final class Unknown extends AppError {
  const Unknown(this.error);

  final Object error;
}
