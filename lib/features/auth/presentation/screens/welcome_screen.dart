import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/primary_button.dart';
import '../widgets/app_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 3),
              const AppLogo(height: 130),
              const SizedBox(height: 40),
              Text(
                'WELCOME TO',
                textAlign: TextAlign.center,
                style: AppTheme.almarai(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ).copyWith(letterSpacing: 3),
              ),
              const SizedBox(height: 6),
              Text(
                "Mojma'ak",
                textAlign: TextAlign.center,
                style: AppTheme.tajawal(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ).copyWith(height: 1.1, letterSpacing: -0.5),
              ),
              const SizedBox(height: 16),
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Manage your home's maintenance requests with ease",
                textAlign: TextAlign.center,
                style: AppTheme.almarai(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ).copyWith(height: 1.4),
              ),
              const Spacer(flex: 4),
              PrimaryButton(
                label: 'Log In',
                onPressed: () => context.go('/login'),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Create Account',
                isOutlined: true,
                onPressed: () => context.go('/register'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
