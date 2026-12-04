import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/controllers/device_create_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeviceCreatePage extends GetView<DeviceCreateController> {
  const DeviceCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.current.addDevice)),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.all(AppSpacing.lg),
          children: [
            TextField(
              controller: controller.nameController,
              decoration: InputDecoration(labelText: AppCopy.current.name, prefixIcon: Icon(Icons.directions_car_outlined)),
            ),
            SizedBox(height: AppSpacing.md),
            _ScannableField(
              label: AppCopy.current.trackerImei,
              icon: Icons.memory,
              controller: controller.imeiController,
              onScan: () => controller.scanInto(controller.imeiController),
            ),
            SizedBox(height: AppSpacing.md),
            _ScannableField(
              label: AppCopy.current.simPhoneNumber,
              icon: Icons.sim_card_outlined,
              controller: controller.phoneController,
              onScan: () => controller.scanInto(controller.phoneController),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              AppCopy.current.afterAddingTheDeviceOpenItsDetailsToConfigureTheTrackerBySms,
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

class _ScannableField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final VoidCallback onScan;

  const _ScannableField({required this.label, required this.icon, required this.controller, required this.onScan});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: IconButton(tooltip: AppCopy.current.scan, icon: Icon(Icons.qr_code_scanner), onPressed: onScan),
      ),
    );
  }
}
