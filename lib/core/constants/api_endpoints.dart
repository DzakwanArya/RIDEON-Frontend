class ApiEndpoints {
  ApiEndpoints._();

  // System
  static const String test = 'test';
  static const String health = 'health';

  // Authentication
  static const String register = 'auth/register';
  static const String login = 'auth/login';
  static const String logout = 'auth/logout';

  // Profile
  static const String profile = 'profile';
  static const String changePassword = 'profile/password';

  // Notification settings
  static const String notificationSettings =
      'settings/notifications';

  // Dashboard
  static const String dashboard = 'dashboard';

  // Income dan customer tip
  static const String incomes = 'incomes';

  static String incomeDetail(int id) =>
      '$incomes/${_validateId(id)}';

  // Expense
  static const String expenses = 'expenses';

  static const String expenseCategories =
      'expense-categories';

  static String expenseDetail(int id) =>
      '$expenses/${_validateId(id)}';

  // Vehicle
  static const String vehicles = 'vehicles';

  static String vehicleDetail(int id) =>
      '$vehicles/${_validateId(id)}';

  // Service reminder
  static const String serviceReminders =
      'service-reminders';

  static String serviceReminderDetail(int id) =>
      '$serviceReminders/${_validateId(id)}';

  static String completeService(int id) =>
      '${serviceReminderDetail(id)}/complete';

  static String serviceHistory(int id) =>
      '${serviceReminderDetail(id)}/history';

  // Financial report
  static const String reports = 'reports';

  // Endpoint tanpa autentikasi
  static const Set<String> publicEndpoints = {
    test,
    health,
    register,
    login,
  };

  // Endpoint yang sudah tersedia secara lokal
  static const Set<String> readyEndpoints = {
    test,
    health,
  };

  // Memeriksa kebutuhan autentikasi
  static bool requiresAuth(String path) {
    final normalizedPath = path
        .split('?')
        .first
        .replaceFirst(RegExp(r'^/+'), '')
        .replaceFirst(RegExp(r'/+$'), '');

    return !publicEndpoints.contains(normalizedPath);
  }

  // Memastikan ID sesuai kontrak backend
  static int _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError.value(
        id,
        'id',
        'ID wajib berupa integer positif.',
      );
    }

    return id;
  }
}
