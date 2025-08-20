import 'package:animated_app/core/app_config.dart';
import 'package:animated_app/core/providers/app_providers.dart';
import 'package:animated_app/core/theme/app_theme.dart';
import 'package:animated_app/core/widgets/error_widget.dart';
import 'package:animated_app/core/widgets/loading_widget.dart';
import 'package:animated_app/screens/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Configure Crashlytics
  if (AppConfig.enableCrashlytics) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
  
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider);
    final appState = ref.watch(appStateProvider);
    
    return MaterialApp(
      title: AppConfig.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: AppConfig.environment == Environment.development,
      home: _buildHomeScreen(appState),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
    );
  }

  Widget _buildHomeScreen(AppState appState) {
    if (appState.isLoading) {
      return const Scaffold(
        body: Center(
          child: LoadingWidget(
            type: LoadingType.circular,
            message: 'Initializing app...',
          ),
        ),
      );
    }

    if (appState.error != null) {
      return Scaffold(
        body: AppErrorWidget(
          title: 'Initialization Error',
          message: appState.error!,
          onRetry: () {
            // Retry initialization
          },
        ),
      );
    }

    // Use AuthWrapper to handle authentication flow
    return const AuthWrapper();
  }
}

// Global error handler
class GlobalErrorHandler {
  static void handleError(dynamic error, StackTrace? stackTrace) {
    if (AppConfig.enableCrashlytics) {
      FirebaseCrashlytics.instance.recordError(error, stackTrace);
    }
    
    if (AppConfig.environment == Environment.development) {
      print('Error: $error');
      print('StackTrace: $stackTrace');
    }
  }
}
