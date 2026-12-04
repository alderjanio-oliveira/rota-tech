import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/controllers/client_create_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ClientCreatePage extends GetView<ClientCreateController> {
  const ClientCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.current.addClient)),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.all(AppSpacing.lg),
          children: [
            TextField(
              controller: controller.nameController,
              decoration: InputDecoration(labelText: AppCopy.current.name, prefixIcon: Icon(Icons.person_outline)),
            ),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: AppCopy.current.email, prefixIcon: Icon(Icons.alternate_email)),
            ),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller.phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: AppCopy.current.phone, prefixIcon: Icon(Icons.phone_outlined)),
            ),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller.passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: AppCopy.current.accessPassword, prefixIcon: Icon(Icons.lock_outline)),
            ),
            SizedBox(height: AppSpacing.md),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => controller.pickContractStart(context),
              child: InputDecorator(
                decoration: InputDecoration(labelText: AppCopy.current.clientSince, prefixIcon: Icon(Icons.event_available_outlined)),
                child: Text(controller.formatDate(controller.contractStart.value)),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => controller.pickExpiresAt(context),
              child: InputDecorator(
                decoration: InputDecoration(labelText: AppCopy.current.firstDueDate, prefixIcon: Icon(Icons.event_outlined)),
                child: Text(controller.formatDate(controller.expiresAt.value)),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              AppCopy.current.calculatedAsOneMonthAfterClientSinceAdjustIfNeeded,
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.isSaving.value ? null : controller.save,
                icon: controller.isSaving.value
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(Icons.save_outlined),
                label: Text(AppCopy.current.add),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
