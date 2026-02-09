/// ثوابت التطبيق
/// Application Constants
class AppConstants {
  // مفاتيح SharedPreferences
  static const String isLoggedInKey = 'is_logged_in';
  static const String currentUserIdKey = 'current_user_id';
  static const String currentUsernameKey = 'current_username';
  static const String darkModeKey = 'dark_mode';
  static const String languageKey = 'language';

  // رسائل
  static const String appName = 'Digital Forensics Trainer';
  static const String appNameAr = 'مدرب التحقيق الجنائي الرقمي';
  
  // صعوبات القضايا
  static const String difficultyEasy = 'easy';
  static const String difficultyMedium = 'medium';
  static const String difficultyHard = 'hard';

  // أنواع الأدلة
  static const String evidenceTypeImage = 'image';
  static const String evidenceTypeText = 'text';
  static const String evidenceTypeLog = 'log';
  static const String evidenceTypeFile = 'file';

  // فئات القضايا
  static const String categoryHacking = 'hacking';
  static const String categoryFraud = 'fraud';
  static const String categoryDataTheft = 'data_theft';
  static const String categoryMalware = 'malware';
  static const String categoryNetwork = 'network';
}
