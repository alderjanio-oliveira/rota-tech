import 'package:app_tracking/data/notification_state.dart';
import 'package:get/get.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/notification_service.dart';
import 'package:app_tracking/data/device_model.dart';

class PositionEventHandler {
  final NotificationService notificationService;

  PositionEventHandler(this.notificationService);

  final Map<int, bool> _lastIgnition = {};
  final Map<int, bool> _lastPower = {};

  void handle(int deviceId, Map<String, dynamic> attributes, DeviceModel device) {
    _handleIgnition(deviceId, attributes, device);
    _handlePower(deviceId, attributes);
  }

  void _handleIgnition(int deviceId, Map<String, dynamic> attr, DeviceModel device) {
    final ignition = attr['ignition'];
    if (ignition is! bool) return;

    final last = _lastIgnition[deviceId];

    if (_allows(deviceId, ignition: true) && last != null && last != ignition) {
      notificationService.show(
        id: deviceId * 10,
        title: device.name,
        body: ignition ? AppCopy.current.ignitionOnAlt : AppCopy.current.ignitionOff,
      );
    }

    _lastIgnition[deviceId] = ignition;
  }

  bool _allows(int id, {bool ignition = false}) {
    if (!Get.isRegistered<NotificationState>()) return false;
    final state = Get.find<NotificationState>();
    return state.isEnabled.value && !state.isDeviceMuted(id) && (ignition ? state.ignitionAlert.value : state.chargeAlert.value);
  }

  void _handlePower(int deviceId, Map<String, dynamic> attr) {
    final power = attr['charge'];
    if (power is! bool) return;

    final last = _lastPower[deviceId];

    if (_allows(deviceId) && last != null && last != power) {
      notificationService.show(
        id: deviceId * 10 + 1,
        title: AppCopy.current.power,
        body: power ? AppCopy.current.powerRestored : AppCopy.current.powerDisconnectedAlt,
      );
    }

    _lastPower[deviceId] = power;
  }
}
