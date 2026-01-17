import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const GreenHerdApp());
}

class GreenHerdApp extends StatelessWidget {
  const GreenHerdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GREENHERD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const AuthWrapper(),
    );
  }
}

/// Helper widget to handle initial auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading while checking auth
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.logoBackground,
            body: Center(
              child: Image.asset(
                'assets/images/greenherd.png',
                width: 300,
                height: 300,
              ),
            ),
          );
        }

        final user = snapshot.data;

        // If logged in AND verified, go to Home
        if (user != null && user.emailVerified) {
          return const HomeScreen();
        }

        // Otherwise (not logged in OR not verified), go to Welcome
        // Note: If they are logged in but not verified, they will be
        // prompted to verify when they try to log in again via LoginScreen.
        return const WelcomeScreen();
      },
    );
  }
}
