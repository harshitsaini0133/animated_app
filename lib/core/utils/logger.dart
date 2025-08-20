import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import '../app_config.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

class Logger {
  static final Logger _instance = Logger._internal();
  factory Logger() => _instance;
  Logger._internal();

  void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.debug, message, error, stackTrace);
  }

  void info(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.info, message, error, stackTrace);
  }

  void warning(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.warning, message, error, stackTrace);
  }

  void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.error, message, error, stackTrace);
  }

  void fatal(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.fatal, message, error, stackTrace);
  }

  void _log(LogLevel level, String message, [dynamic error, StackTrace? stackTrace]) {
    final timestamp = DateTime.now().toIso8601String();
    final logMessage = '[$timestamp] [${level.name.toUpperCase()}] $message';

    // Console logging for development
    if (AppConfig.environment == Environment.development) {
      switch (level) {
        case LogLevel.debug:
          print('🔍 $logMessage');
          break;
        case LogLevel.info:
          print('ℹ️ $logMessage');
          break;
        case LogLevel.warning:
          print('⚠️ $logMessage');
          break;
        case LogLevel.error:
          print('❌ $logMessage');
          break;
        case LogLevel.fatal:
          print('💀 $logMessage');
          break;
      }
    }

    // Firebase Crashlytics logging for production
    if (AppConfig.enableCrashlytics) {
      switch (level) {
        case LogLevel.debug:
        case LogLevel.info:
          // Don't send debug/info logs to Crashlytics
          break;
        case LogLevel.warning:
          FirebaseCrashlytics.instance.log(logMessage);
          break;
        case LogLevel.error:
          FirebaseCrashlytics.instance.log(logMessage);
          if (error != null) {
            FirebaseCrashlytics.instance.recordError(error, stackTrace);
          }
          break;
        case LogLevel.fatal:
          FirebaseCrashlytics.instance.log(logMessage);
          if (error != null) {
            FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
          }
          break;
      }
    }
  }

  // Log user actions for analytics
  void logUserAction(String action, {Map<String, dynamic>? parameters}) {
    info('User Action: $action ${parameters != null ? 'with params: $parameters' : ''}');
    
    if (AppConfig.enableCrashlytics) {
      FirebaseCrashlytics.instance.log('User Action: $action');
      if (parameters != null) {
        FirebaseCrashlytics.instance.setCustomKey('last_user_action', action);
        parameters.forEach((key, value) {
          FirebaseCrashlytics.instance.setCustomKey('action_$key', value.toString());
        });
      }
    }
  }

  // Log API calls
  void logApiCall(String endpoint, {String? method, int? statusCode, String? errorMessage}) {
    final message = 'API Call: $method $endpoint ${statusCode != null ? '($statusCode)' : ''}';
    
    if (errorMessage != null) {
      error('$message - Error: $errorMessage');
    } else {
      info(message);
    }
  }

  // Log performance metrics
  void logPerformance(String operation, Duration duration) {
    info('Performance: $operation took ${duration.inMilliseconds}ms');
    
    if (AppConfig.enableCrashlytics) {
      FirebaseCrashlytics.instance.setCustomKey('${operation}_duration_ms', duration.inMilliseconds);
    }
  }
}

// Global logger instance
final logger = Logger(); 