import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'env.g.dart';

class Env {
  const Env({required this.workerBaseUrl});

  final String workerBaseUrl;

  factory Env.fromEnvironment() {
    return const Env(
      workerBaseUrl: String.fromEnvironment(
        'WORKER_BASE_URL',
        defaultValue: 'https://example-worker.workers.dev',
      ),
    );
  }
}

@Riverpod(keepAlive: true)
Env env(Ref ref) {
  return Env.fromEnvironment();
}
