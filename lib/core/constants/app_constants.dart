class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl = 'https://newsapi.org/v2';
  static const String apiKey = '7d63df671b7f45e4a41551b2193503d1'; // Replace with your key
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Pagination
  static const int pageSize = 20;

  // Cache
  static const String cachedArticlesKey = 'CACHED_ARTICLES';
  static const String cachedCategoryKey = 'CACHED_CATEGORY_';
  static const Duration cacheValidDuration = Duration(hours: 1);

  // SharedPreferences Keys
  static const String themeKey = 'APP_THEME';
  static const String onboardingKey = 'ONBOARDING_COMPLETE';
  static const String authTokenKey = 'AUTH_TOKEN';
  static const String rememberMeKey = 'REMEMBER_ME';
  static const String favoritesKey = 'FAVORITE_ARTICLES';
  static const String recentSearchesKey = 'RECENT_SEARCHES';
}