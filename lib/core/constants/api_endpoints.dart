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
  static const String notificationSettings = 'settings/notifications';

  // Dashboard
  static const String dashboard = 'dashboard';

  // Income Tracker
  static const String incomes = 'incomes';

  static String incomeDetail(int id) => 'incomes/$id';

  // Expense Tracker
  static const String expenses = 'expenses';
  static const String expenseCategories = 'expense-categories';

  static String expenseDetail(int id) => 'expenses/$id';

  // Vehicle Management
  static const String vehicles = 'vehicles';

  static String vehicleDetail(int id) => 'vehicles/$id';

  // Service Reminder
  static const String serviceReminders = 'service-reminders';

  static String serviceReminderDetail(int id) => 'service-reminders/$id';

  static String completeService(int id) => 'service-reminders/$id/complete';

  static String serviceHistory(int id) => 'service-reminders/$id/history';

  // Financial Reports
  static const String reports = 'reports';
}
