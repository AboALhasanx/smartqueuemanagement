import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/services/firebase_service.dart';
import 'core/services/api_service.dart';

import 'features/auth/services/auth_service.dart';
import 'features/auth/screens/login_screen.dart';

import 'features/organizations/services/organization_service.dart';
import 'features/organizations/screens/organizations_screen.dart';

import 'features/queue/services/queue_service.dart';
import 'features/queue/screens/queue_screen.dart';

import 'features/dashboard/services/dashboard_service.dart';
import 'features/dashboard/screens/dashboard_screen.dart';

import 'features/notifications/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase.
  // Note: This requires google-services.json (Android) and/or
  // GoogleService-Info.plist (iOS) to be present in the project.
  // Run `flutterfire configure` to generate firebase_options.dart,
  // then uncomment the import and use DefaultFirebaseOptions.currentPlatform.
  try {
    await Firebase.initializeApp();
    // await Firebase.initializeApp(
    //   options: DefaultFirebaseOptions.currentPlatform,
    // );
  } catch (e) {
    // If Firebase config files are missing, log the error but don't crash.
    // ignore: avoid_print
    print('Firebase initialization failed: $e');
  }

  runApp(const SmartQueueApp());
}

class SmartQueueApp extends StatelessWidget {
  const SmartQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ------------------------------------------------------------------
        // Core services
        // ------------------------------------------------------------------
        Provider<ApiService>(create: (_) => ApiService()),

        // ------------------------------------------------------------------
        // Auth
        // ------------------------------------------------------------------
        ChangeNotifierProvider<AuthService>(
          create: (_) => AuthService(),
        ),

        // ------------------------------------------------------------------
        // Feature services
        // ------------------------------------------------------------------
        Provider<OrganizationService>(
          create: (_) => OrganizationService(),
        ),
        Provider<QueueService>(create: (_) => QueueService()),
        Provider<DashboardService>(
          create: (_) => DashboardService(),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Queue',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}

/// Watches authentication state and redirects to the appropriate screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // While checking auth state, show a loading indicator.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          // Not signed in → show login screen.
          return const LoginScreen();
        }

        // Signed in → show dashboard (which provides navigation).
        return const DashboardScreen();
      },
    );
  }
}
