import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/core/config/env_config.dart';
import 'package:rideon/core/config/app_environment.dart';
import 'package:rideon/core/constants/api_endpoints.dart';

void main() {
  group('ApiEndpoints', () {
    // Menguji endpoint autentikasi
    test('Uses correct authentication endpoints', () {
      expect(ApiEndpoints.login, 'auth/login');
      expect(ApiEndpoints.register, 'auth/register');
      expect(ApiEndpoints.logout, 'auth/logout');
    });

    // Menguji endpoint detail pendapatan
    test('Builds income detail endpoint', () {
      expect(ApiEndpoints.incomeDetail(1), 'incomes/1');
    });

    // Menguji endpoint detail pengeluaran
    test('Builds expense detail endpoint', () {
      expect(ApiEndpoints.expenseDetail(2), 'expenses/2');
    });

    // Menguji endpoint detail kendaraan
    test('Builds vehicle detail endpoint', () {
      expect(ApiEndpoints.vehicleDetail(3), 'vehicles/3');
    });

    // Menguji endpoint pengingat servis
    test('Builds service reminder endpoints', () {
      expect(ApiEndpoints.serviceReminderDetail(1), 'service-reminders/1');

      expect(ApiEndpoints.completeService(1), 'service-reminders/1/complete');

      expect(ApiEndpoints.serviceHistory(1), 'service-reminders/1/history');
    });

    // Menguji endpoint laporan keuangan
    test('Uses unified reports endpoint', () {
      expect(ApiEndpoints.reports, 'reports');
    });

    // Menguji penggabungan base URL dan endpoint
    test('Builds versioned API URL', () {
      final baseUrl = EnvConfig.resolveBaseUrl(
        environment: AppEnvironment.development,
        configuredUrl: '',
      );

      final url = Uri.parse(baseUrl).resolve(ApiEndpoints.login);

      expect(url.toString(), 'http://10.0.2.2:8000/api/v1/auth/login');
    });
  });
}
