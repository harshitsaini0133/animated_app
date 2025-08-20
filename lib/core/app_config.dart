enum Environment { development, staging, production }

class AppConfig {
  static Environment environment = Environment.development;
  
  // API Configuration
  static String get apiBaseUrl {
    switch (environment) {
      case Environment.development:
        return 'https://api-dev.yourapp.com';
      case Environment.staging:
        return 'https://api-staging.yourapp.com';
      case Environment.production:
        return 'https://api.yourapp.com';
    }
  }
  
  // App Configuration
  static String get appName {
    switch (environment) {
      case Environment.development:
        return 'Animated App (Dev)';
      case Environment.staging:
        return 'Animated App (Staging)';
      case Environment.production:
        return 'Animated App';
    }
  }
  
  // Feature Flags
  static bool get enableAnalytics => environment != Environment.development;
  static bool get enableCrashlytics => environment != Environment.development;
  static bool get enablePerformanceMonitoring => environment != Environment.development;
  
  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  
  // Cache Configuration
  static const int maxCacheAge = 7 * 24 * 60 * 60 * 1000; // 7 days in milliseconds
  static const int maxCacheSize = 50 * 1024 * 1024; // 50 MB
} 