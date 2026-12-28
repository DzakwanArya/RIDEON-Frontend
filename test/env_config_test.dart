import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/config/app_environment.dart';
import 'package:rideon/core/config/env_config.dart';

void main() {
  group('EnvConfig', () {
    // Menguji environment development
    test('Parses development environment', () {
      expect(
        EnvConfig.parseEnvironment('development'),
        AppEnvironment.development,
      );
    });

    // Menguji environment staging
    test('Parses staging environment', () {
      expect(EnvConfig.parseEnvironment('staging'), AppEnvironment.staging);
    });

    // Menguji environment production
    test('Parses production environment', () {
      expect(
        EnvConfig.parseEnvironment('production'),
        AppEnvironment.production,
      );
    });

    // Menguji environment yang tidak valid
    test('Rejects invalid environment', () {
      expect(() => EnvConfig.parseEnvironment('invalid'), throwsArgumentError);
    });

    // Menguji URL development bawaan
    test('Uses default development URL', () {
      expect(
        EnvConfig.resolveBaseUrl(
          environment: AppEnvironment.development,
          configuredUrl: '',
        ),
        'http://10.0.2.2:8000/api/v1/',
      );
    });

    // Menguji URL production yang kosong
    test('Rejects empty production URL', () {
      expect(
        () => EnvConfig.resolveBaseUrl(
          environment: AppEnvironment.production,
          configuredUrl: '',
        ),
        throwsStateError,
      );
    });

    // Menguji keamanan URL production
    test('Rejects HTTP in production', () {
      expect(
        () => EnvConfig.resolveBaseUrl(
          environment: AppEnvironment.production,
          configuredUrl: 'http://api.example.com/api/',
        ),
        throwsArgumentError,
      );
    });

    // Menguji URL HTTPS production
    test('Accepts HTTPS in production', () {
      expect(
        EnvConfig.resolveBaseUrl(
          environment: AppEnvironment.production,
          configuredUrl: 'https://api.example.com/api/',
        ),
        'https://api.example.com/api/',
      );
    });

    // Menguji penambahan trailing slash
    test('Normalizes API base URL', () {
      expect(
        EnvConfig.resolveBaseUrl(
          environment: AppEnvironment.development,
          configuredUrl: 'http://10.0.2.2:8000/api',
        ),
        'http://10.0.2.2:8000/api/',
      );
    });

    // Menguji format URL yang tidak valid
    test('Rejects invalid API URL', () {
      expect(
        () => EnvConfig.resolveBaseUrl(
          environment: AppEnvironment.development,
          configuredUrl: 'invalid-url',
        ),
        throwsArgumentError,
      );
    });
  });
}
