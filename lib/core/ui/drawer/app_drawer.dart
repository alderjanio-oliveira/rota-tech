import 'package:app_tracking/core/config/app_identity.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/ui/branding/brand_mark.dart';
import 'package:app_tracking/ui/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<UserSessionService>();
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  BrandMark(size: 48),
                  SizedBox(width: 12),
                  Text(AppIdentity.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Obx(
              () => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Text(session.name.value, style: Theme.of(context).textTheme.bodyMedium),
              ),
            ),
            _item(context, Icons.directions_car_outlined, AppCopy.current.devices, Routes.home),
            Obx(
              () => session.isAdmin.value
                  ? Column(
                      children: [
                        _item(context, Icons.people_outline, AppCopy.current.clientsAndBilling, Routes.clients),
                        _item(context, Icons.receipt_long_outlined, AppCopy.current.billingSettings, Routes.billingConfig),
                        _item(context, Icons.timer_outlined, AppCopy.current.gracePeriodMigration, Routes.legacyTolerance),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            _item(context, Icons.route_outlined, AppCopy.current.mileage, Routes.tripDetails),
            _item(context, Icons.notifications_outlined, AppCopy.current.notifications, Routes.notifications),
            const Divider(),
            _item(context, Icons.tune, AppCopy.current.preferences, Routes.preferences),
            _item(context, Icons.notifications_active_outlined, AppCopy.current.notificationPreferences, Routes.notificationConfig),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(AppCopy.current.signOut),
              onTap: () {
                Navigator.of(context).pop();
                Get.find<AuthController>().logout();
                Get.offAllNamed(Routes.login);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, String route) => ListTile(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    selected: Get.currentRoute == route,
    selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
    leading: Icon(icon),
    title: Text(title),
    onTap: () {
      Navigator.of(context).pop();
      if (Get.currentRoute == route) return;
      if (route == Routes.home) {
        Get.offAllNamed(route);
      } else {
        Get.toNamed(route);
      }
    },
  );
}
