import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/ui/drawer/scaffold/app_scaffold.dart';
import 'package:app_tracking/ui/atoms/button/primary.dart';
import 'package:app_tracking/ui/controllers/notification/notification_config_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationConfigPage extends GetView<NotificationConfigController> {
  const NotificationConfigPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text(AppCopy.current.notificationSettings)),
      body: Obx(() {
        final enabled = controller.isEnabled.value;

        return ListView(
          padding: EdgeInsets.all(AppSpacing.lg),
          children: [
            _MasterSwitchCard(value: enabled, onChanged: controller.setEnabled),
            SizedBox(height: AppSpacing.xl),
            Text(AppCopy.current.alertTypes, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            SizedBox(height: AppSpacing.xs),
            Text(
              AppCopy.current.chooseWhichEventsTriggerNotifications,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            SizedBox(height: AppSpacing.md),
            _AlertTile(
              icon: Icons.battery_alert_outlined,
              title: AppCopy.current.powerDisconnected,
              description: AppCopy.current.notifyWhenTheTrackerLosesVehiclePower,
              value: controller.chargeAlert.value,
              enabled: enabled,
              onChanged: controller.setChargeAlert,
            ),
            SizedBox(height: 10),
            _AlertTile(
              icon: Icons.route_outlined,
              title: AppCopy.current.mileageTarget,
              description: AppCopy.current.notifyWhenAVehicleReachesItsTripATarget,
              value: controller.tripAlert.value,
              enabled: enabled,
              onChanged: controller.setTripAlert,
            ),
            SizedBox(height: AppSpacing.sm),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                AppCopy.current.theVehicleBadgeAndDetailNoticeRemainVisibleWhenTheTargetIsReachedEvenWithNotificationsDisa,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
            SizedBox(height: 28),
            PrimaryButton(text: AppCopy.current.save, onPressed: controller.saveConfig),
          ],
        );
      }),
    );
  }
}

class _MasterSwitchCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _MasterSwitchCard({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final color = value ? StatusTone.success.foreground(context) : Colors.grey;

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black.withValues(alpha: 0.05))],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.12)),
            alignment: Alignment.center,
            child: Icon(Icons.notifications_active_outlined, color: color),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppCopy.current.notifications, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(height: 2),
                Text(
                  AppCopy.current.enableToReceiveTheAlertsBelow,
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _AlertTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
      opacity: enabled ? 1 : 0.45,
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black.withValues(alpha: 0.04))],
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  SizedBox(height: 2),
                  Text(description, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Switch(value: value, onChanged: enabled ? onChanged : null),
          ],
        ),
      ),
    );
  }
}
