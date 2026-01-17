import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

/// Welcome screen with role selection greeting
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String? _selectedRole;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.logoBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Logo and branding section
            Expanded(
              flex: 3,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/greenherd.png',
                      width: 380,
                      height: 380,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ),

            // Bottom card
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.lightSage,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              padding: const EdgeInsets.all(32),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _selectedRole == null
                    ? _buildRoleSelection()
                    : _buildActionSelection(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSelection() {
    return Column(
      key: const ValueKey('role_selection'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Greetings!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Please let us know who you are to\ntailor your experience.',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.darkText.withOpacity(0.8),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          text: 'I am an Admin',
          onPressed: () => setState(() => _selectedRole = 'admin'),
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          text: 'I am a Staff',
          onPressed: () => setState(() => _selectedRole = 'staff'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildActionSelection() {
    return Column(
      key: const ValueKey('action_selection'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.arrow_back, color: AppColors.darkGreen),
              onPressed: () => setState(() => _selectedRole = null),
            ),
            const SizedBox(width: 8),
            Text(
              _selectedRole == 'admin' ? 'Admin Portal' : 'Staff Portal',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Sign in to your ${_selectedRole} account\nor create a new one.',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.darkText.withOpacity(0.8),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                text: 'Login',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          LoginScreen(initialRole: _selectedRole),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PrimaryButton(
                text: 'Sign Up',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          SignUpScreen(selectedRole: _selectedRole!),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
