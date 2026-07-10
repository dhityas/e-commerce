import 'dart:async';

import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(AppDurations.splash, () {
      if (!mounted) {
        return;
      }
      context.go('/home');
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.mahoganyRed,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.brassGold, width: 1.3),
                color: Colors.white.withValues(alpha: 0.04),
              ),
              child: Image.asset(
                'assets/images/logo tidiart.webp',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => SvgPicture.string(
                  AppSvg.tidiartLogo,
                  colorFilter: const ColorFilter.mode(
                    AppColors.brassGold,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.appName,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.brassGold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.appTagline,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.brassGold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
