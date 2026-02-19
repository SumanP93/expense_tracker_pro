// class AppConstants {
//   static const String appName = 'Expense Tracker';
//   static const String expense = 'expense';
//   static const String income = 'income';
//   static const String daily = 'daily';
//   static const String weekly = 'weekly';
//   static const String monthly = 'monthly';
//   static const String yearly = 'yearly';
//   static const String defaultCurrency = 'INR';
//   static const int transactionPageSize = 50;
// }

class AppConstants {
  // App Info
  static const String appName = 'Expense Tracker';
  static const String appVersion = '1.0.0';

  // Transaction Types
  static const String expense = 'expense';
  static const String income = 'income';

  // Periods
  static const String daily = 'daily';
  static const String weekly = 'weekly';
  static const String monthly = 'monthly';
  static const String yearly = 'yearly';

  // Default Categories
  static const List<String> defaultCategories = [
    'Food',
    'Transport',
    'Entertainment',
    'Bills',
    'Shopping',
    'Healthcare',
    'Education',
    'Salary',
    'Business',
    'Others',
  ];

  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'dd/MM/yyyy hh:mm a';

  // Currency
  static const String defaultCurrency = 'INR';
  static const String currencySymbol = '₹';

  // Limits
  static const int transactionPageSize = 50;
  static const double maxImageSize = 2.0; // MB
  static const int maxReceiptImages = 5;
}
