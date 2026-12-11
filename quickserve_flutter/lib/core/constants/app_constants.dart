class AppConstants {
  AppConstants._();

  static const String appName = 'QuickServe';
  static const String tagline = 'Reliable Services, Right on Time.';
  static const String assignmentCode = 'MOB-015 Individual Assignment';
  static const String appVersion = '1.0.0';

  static const String databaseName = 'quickserve_app.db';
  static const int databaseVersion = 1;

  // SharedPreferences keys (lightweight preferences only)
  static const String prefThemeMode = 'qs_theme_mode';
  static const String prefBookingReminders = 'qs_booking_reminders';
  static const String prefLastOpened = 'qs_last_opened';

  // Booking status constants
  static const String statusUpcoming = 'Upcoming';
  static const String statusCompleted = 'Completed';
  static const String statusCancelled = 'Cancelled';

  static const List<String> serviceCategories = [
    'All',
    'Cleaning',
    'Appliances & HVAC',
    'Plumbing',
    'Electrical',
    'Painting',
  ];
}
