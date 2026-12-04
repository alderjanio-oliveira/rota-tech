import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/ui/controllers/vehicles/vehicles_detail_controller.dart';
import 'package:app_tracking/ui/pages/vehicle/widgets/reminder_form_sheet.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/app/models/client_model.dart';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/ui/drawer/scaffold/app_scaffold.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/notification_state.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/model/app_notification_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_tracking/ui/components/whatsapp_composer.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _openingReminder = false;
  @override
  void initState() {
    super.initState();
    final state = Get.find<NotificationState>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await state.loadNotifications();
      await state.markAllRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = Get.find<NotificationState>();
    return AppScaffold(
      appBar: AppBar(
        title: Text(AppCopy.current.notifications),
        actions: [
          IconButton(
            tooltip: AppCopy.current.clear,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(AppCopy.current.confirmClear),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: Text(AppCopy.current.cancel)),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      state.clearNotifications();
                    },
                    child: Text(AppCopy.current.clear),
                  ),
                ],
              ),
            ),
            icon: Icon(Icons.delete_outline),
          ),
          IconButton(tooltip: AppCopy.current.refresh, onPressed: () => state.loadNotifications(), icon: Icon(Icons.refresh)),
        ],
      ),
      body: Obx(() {
        if (state.notifications.isEmpty) {
          return Center(
            child: Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text(AppCopy.current.noNotificationsYet)),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.all(AppSpacing.lg),
          itemCount: state.notifications.length,
          separatorBuilder: (_, __) => SizedBox(height: 10),
          itemBuilder: (_, index) {
            final notification = state.notifications[index];
            return _NotificationCard(
              notification: notification,
              state: state,
              onResetTrip: () => _confirmResetTrip(context, notification, state),
              onToggleMute: () => _toggleMute(notification, state),
              onSendOilMessage: () => _sendOilMessage(notification),
            );
          },
        );
      }),
    );
  }

  Future<void> _confirmResetTrip(BuildContext context, AppNotificationModel notification, NotificationState state) async {
    if (_openingReminder) return;
    _openingReminder = true;
    VehicleDetailsController? details;
    try {
      var device = _findDevice(notification.deviceId);
      if (device == null) {
        await Get.find<VehicleState>().load();
        device = _findDevice(notification.deviceId);
      }
      if (device == null) {
        Get.snackbar(AppCopy.current.vehicleNotFound, AppCopy.current.couldNotFindThisVehicleInTheApp);
        return;
      }
      details = VehicleDetailsController(
        traccarService: Get.find<TraccarService>(),
        device: device,
        vehicleState: Get.find<VehicleState>(),
      );
      await details.reloadReminders();
      if (!context.mounted) return;
      if (details.reminderError.value != null) {
        Get.snackbar(AppCopy.current.error, AppCopy.current.couldNotLoadData);
        return;
      }
      final saved = await showModalBottomSheet<bool>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (_) => ReminderFormSheet(controller: details!),
      );
      if (saved == true) {
        await state.removeActiveTripAlert(device.id);
        await state.removeNotification(notification.id);
      }
    } catch (_) {
      Get.snackbar(AppCopy.current.error, AppCopy.current.couldNotSaveTheReminder);
    } finally {
      details?.onClose();
      _openingReminder = false;
    }
  }

  Future<void> _toggleMute(AppNotificationModel notification, NotificationState state) async {
    final deviceId = notification.deviceId;
    if (deviceId == null) return;

    await state.toggleMutedDevice(deviceId);
    final muted = state.isDeviceMuted(deviceId);
    Get.snackbar(
      muted ? AppCopy.current.notificationsDisabled : AppCopy.current.notificationsEnabled,
      muted ? AppCopy.current.alertsForThisVehicleAreMutedForYou : AppCopy.current.alertsForThisVehicleAreEnabledForYou,
    );
  }

  Future<void> _sendOilMessage(AppNotificationModel notification) async {
    final deviceId = notification.deviceId;
    if (deviceId == null) {
      Get.snackbar(AppCopy.current.vehicleNotFound, AppCopy.current.thisNotificationHasNoAssociatedVehicle);
      return;
    }

    final traccarService = Get.find<TraccarService>();
    final users = await traccarService.getUsersByDevice(deviceId);
    final owner = users.firstWhereOrNull((u) => u['administrator'] != true);

    final ownerAttributes = owner?['attributes'] ?? {};
    final client = owner == null
        ? null
        : ClientModel.fromMap({
            'id': owner['id'],
            'name': owner['name'],
            'email': owner['email'],
            'phone': owner['phone'],
            'contractStart': ownerAttributes['contractStart'],
            'expiresAt': ownerAttributes['expiresAt'] ?? owner['expirationTime'],
            'notified': ownerAttributes['notified'] ?? false,
          });
    final km = notification.tripKm == null ? AppCopy.current.notAvailable : AppCopy.number(notification.tripKm!, 0);
    final message = AppCopy.current.oilReminder(client?.name ?? '', notification.deviceName ?? AppCopy.current.yourVehicle, km);
    final text = client == null ? message.replaceFirst(RegExp(r'^.*?\n'), '${AppCopy.current.genericWhatsappGreeting}\n') : message;
    await composeWhatsAppMessage(phone: client?.phone, message: text);
  }

  DeviceModel? _findDevice(int? deviceId) {
    if (deviceId == null) return null;

    for (final device in Get.find<VehicleState>().list) {
      if (device.id == deviceId) return device;
    }

    return null;
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotificationModel notification;
  final NotificationState state;
  final VoidCallback onResetTrip;
  final VoidCallback onToggleMute;
  final VoidCallback onSendOilMessage;

  const _NotificationCard({
    required this.notification,
    required this.state,
    required this.onResetTrip,
    required this.onToggleMute,
    required this.onSendOilMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
          child: Icon(_icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(_localizedTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(_subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _DetailRow(label: AppCopy.current.message, value: _localizedBody),
          if (notification.deviceName != null) _DetailRow(label: AppCopy.current.vehicle, value: notification.deviceName!),
          if (notification.totalKm != null)
            _DetailRow(label: AppCopy.current.totalMileage, value: '${AppCopy.number(notification.totalKm!, 2)} km'),
          if (notification.tripKm != null)
            _DetailRow(label: AppCopy.current.distanceTravelled, value: '${AppCopy.number(notification.tripKm!, 2)} km'),
          if (notification.targetKm != null)
            _DetailRow(label: AppCopy.current.target, value: '${AppCopy.number(notification.targetKm!, 2)} km'),
          if (notification.remainingKm != null)
            _DetailRow(label: AppCopy.current.remainingLabel, value: '${AppCopy.number(notification.remainingKm!, 2)} km'),
          _DetailRow(label: AppCopy.current.recordedOn, value: _formatDate(notification.createdAt)),
          if (_canManage)
            Padding(
              padding: EdgeInsets.only(top: 14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(onPressed: onResetTrip, icon: Icon(Icons.restart_alt), label: Text(AppCopy.current.resetAndSetTarget)),
                  OutlinedButton.icon(
                    onPressed: onSendOilMessage,
                    icon: Icon(Icons.message_outlined),
                    label: Text(AppCopy.current.oilChangeMessage),
                  ),
                  OutlinedButton.icon(
                    onPressed: onToggleMute,
                    icon: Icon(
                      state.isDeviceMuted(notification.deviceId) ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                    ),
                    label: Text(state.isDeviceMuted(notification.deviceId) ? AppCopy.current.enableAlerts : AppCopy.current.muteForMe),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String get _localizedTitle => switch (notification.type) {
    'trip' => AppCopy.current.mileageTargetReached,
    'charge' => AppCopy.current.powerDisconnected,
    _ => notification.title,
  };
  String get _localizedBody {
    final name = notification.deviceName;
    if (name == null) return notification.body;
    if (notification.type == 'charge') return AppCopy.current.powerDisconnectedBody(name);
    if (notification.type == 'trip' && notification.tripKm != null) {
      return AppCopy.current.mileageReachedBody(name, AppCopy.number(notification.tripKm!, 2));
    }
    return notification.body;
  }

  bool get _canManage {
    if (notification.type != 'trip') return false;
    if (!Get.isRegistered<UserSessionService>()) return false;
    return Get.find<UserSessionService>().isAdmin.value;
  }

  IconData get _icon {
    if (notification.type == 'charge') return Icons.power_off;
    return Icons.speed;
  }

  String get _subtitle {
    if (notification.deviceName == null) return _formatDate(notification.createdAt);
    return '${notification.deviceName} - ${_formatDate(notification.createdAt)}';
  }

  String _formatDate(DateTime date) => AppCopy.dateTime(date);
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
