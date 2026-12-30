import 'package:dio/dio.dart';

import 'api_exception.dart';

class RateLimitInterceptor extends Interceptor {
  final Map<String, int> _blockedUntil = {};

  final Stopwatch _clock = Stopwatch()..start();

  // Membentuk identitas request tanpa data sensitif.
  String _requestKey(RequestOptions options) {
    final method = options.method.toUpperCase();
    final path = options.uri.path;

    return '$method $path';
  }

  // Menghapus pembatasan yang sudah berakhir.
  void _removeExpiredLimits() {
    final now = _clock.elapsedMilliseconds;

    _blockedUntil.removeWhere((_, deadline) => deadline <= now);
  }

  // Menghitung sisa waktu tunggu.
  int _remainingSeconds(RequestOptions options) {
    _removeExpiredLimits();

    final deadline = _blockedUntil[_requestKey(options)];

    if (deadline == null) {
      return 0;
    }

    final remaining = deadline - _clock.elapsedMilliseconds;

    if (remaining <= 0) {
      return 0;
    }

    return (remaining + 999) ~/ 1000;
  }

  // Menyimpan batas waktu yang diterima dari server.
  void _applyRateLimit(RequestOptions options, int seconds) {
    final key = _requestKey(options);

    final deadline = _clock.elapsedMilliseconds + (seconds * 1000);

    final previousDeadline = _blockedUntil[key];

    // Mempertahankan batas waktu terpanjang.
    if (previousDeadline == null || deadline > previousDeadline) {
      _blockedUntil[key] = deadline;
    }
  }

  // Mencegah request selama cooldown berlangsung.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final remaining = _remainingSeconds(options);

    if (remaining > 0) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: ApiException.rateLimited(remaining),
        ),
      );

      return;
    }

    handler.next(options);
  }

  // Mencatat HTTP 429 tanpa mengirim ulang request.
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;

    if (response?.statusCode == 429) {
      final retryAfter = ApiException.readRetryAfter(response?.headers);

      final seconds =
          ApiException.parseRetryAfterSeconds(retryAfter) ??
          ApiException.defaultRetryAfterSeconds;

      _applyRateLimit(err.requestOptions, seconds);
    }

    handler.next(err);
  }
}
