import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/config/app_identity.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/branding/brand_mark.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.dark,
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 120, inverse: true),
              const SizedBox(height: AppSpacing.xl),
              const Text(
                AppIdentity.name,
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppCopy.current.smartFleetTracking,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFB5D9E5), fontSize: 15),
              ),
              const SizedBox(height: 48),
              Semantics(
                label: AppCopy.current.loading,
                child: const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.secondary, strokeWidth: 2)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
