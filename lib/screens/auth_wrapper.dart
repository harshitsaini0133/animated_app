import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'onboding/onboding_screen.dart';
import 'entryPoint/entry_point.dart';
import '../core/widgets/loading_widget.dart';
import '../core/widgets/error_widget.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: LoadingWidget(
                type: LoadingType.circular,
                message: 'Checking authentication...',
              ),
            ),
          );
        }
        
        if (snapshot.hasError) {
          return Scaffold(
            body: AppErrorWidget(
              title: 'Authentication Error',
              message: 'Failed to check authentication status: ${snapshot.error}',
              onRetry: () {
                // Retry authentication check
              },
            ),
          );
        }
        
        final user = snapshot.data;
        
        // If user is authenticated, show main app
        if (user != null) {
          return const EntryPoint();
        }
        
        // If user is not authenticated, show onboarding
        return const OnbodingScreen();
      },
    );
  }
} 