import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/config/app_identity.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/core/services/notification_service.dart';
import 'package:app_tracking/ui/atoms/button/primary.dart';
import 'package:app_tracking/ui/atoms/inputs/text_input_field.dart';
import 'package:app_tracking/ui/branding/brand_mark.dart';
import 'package:app_tracking/ui/controllers/auth_controller.dart';
import 'package:app_tracking/ui/pages/settings/preferences_page.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPage extends StatelessWidget {
  final String? notificationPayload;
  final AuthController authController = Get.find();
  LoginPage({super.key, this.notificationPayload});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            final hero = Container(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(color: AppColors.dark, borderRadius: BorderRadius.circular(28)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(size: 92, inverse: true),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    AppIdentity.name,
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(AppCopy.current.smartFleetTracking, style: const TextStyle(color: Color(0xFFB5D9E5), fontSize: 16, height: 1.5)),
                ],
              ),
            );
            final form = AutofillGroup(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(AppCopy.current.signIn, style: theme.textTheme.headlineMedium)),
                        IconButton(
                          tooltip: AppCopy.current.preferences,
                          onPressed: () => Get.to(() => const PreferencesPage()),
                          icon: const Icon(Icons.tune),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppCopy.current.accessYourAccountToContinue,
                      style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 28),
                    Obx(
                      () => authController.errorMessage.value.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(authController.errorMessage.value, style: TextStyle(color: theme.colorScheme.error)),
                              ),
                            ),
                    ),
                    TextInputField(
                      label: AppCopy.current.email,
                      controller: authController.emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Obx(
                      () => TextInputField(
                        label: AppCopy.current.password,
                        controller: authController.passwordController,
                        obscureText: authController.obscurePassword.value,
                        onEditingComplete: _login,
                        suffixIcon: IconButton(
                          tooltip: AppCopy.current.password,
                          icon: Icon(authController.obscurePassword.value ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: authController.togglePasswordVisibility,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Obx(
                      () => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(AppCopy.current.rememberMe),
                        value: authController.rememberMe.value,
                        onChanged: (value) => authController.toggleRememberMe(value ?? false),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Obx(() => PrimaryButton(text: AppCopy.current.signIn, onPressed: _login, isLoading: authController.isLoading.value)),
                  ],
                ),
              ),
            );
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(wide ? 40 : 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1080 : 480),
                  child: wide
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: hero),
                              const SizedBox(width: AppSpacing.xxl),
                              Expanded(child: Center(child: form)),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            hero,
                            const SizedBox(height: AppSpacing.md),
                            form,
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _login() async {
    if (authController.isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final success = await authController.login(authController.emailController.text.trim(), authController.passwordController.text);
    if (success) {
      final pendingRoute = NotificationService.consumePendingNavigation();
      Get.offAllNamed(notificationPayload != null || pendingRoute != null ? Routes.notifications : Routes.home);
    }
  }
}
