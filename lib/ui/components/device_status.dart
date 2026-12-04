import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/ui/components/status_chip.dart';
import 'package:flutter/material.dart';

/// Independent axes. No inference from ignition to motion or connection.
class DeviceStatus {
  final String label;
  final IconData icon;
  final StatusTone tone;
  const DeviceStatus(this.label, this.icon, this.tone);
  static DeviceStatus communication(String? value) => switch (value) {
    'online' => DeviceStatus(AppCopy.current.online, Icons.cloud_done_outlined, StatusTone.success),
    'offline' => DeviceStatus(AppCopy.current.offline, Icons.cloud_off_outlined, StatusTone.danger),
    _ => DeviceStatus(AppCopy.current.unknownState, Icons.cloud_queue, StatusTone.neutral),
  };
  static DeviceStatus ignition(bool? value, {bool lastKnown = false}) {
    final label = switch (value) {
      true => AppCopy.current.ignitionOnAlt,
      false => AppCopy.current.ignitionOff,
      null => AppCopy.current.unknownIgnition,
    };
    return DeviceStatus(
      lastKnown && value != null ? AppCopy.current.lastKnownValue(label) : label,
      Icons.key_outlined,
      value == true && !lastKnown ? StatusTone.success : StatusTone.neutral,
    );
  }

  static DeviceStatus motion(bool? value) => DeviceStatus(
    value == null
        ? AppCopy.current.unknownMovement
        : value
        ? AppCopy.current.moving
        : AppCopy.current.stopped,
    value == true ? Icons.navigation_outlined : Icons.local_parking,
    value == true ? StatusTone.info : StatusTone.neutral,
  );
  static DeviceStatus power(bool? value) => DeviceStatus(
    value == null
        ? AppCopy.current.unknownPower
        : value
        ? AppCopy.current.powerConnected
        : AppCopy.current.powerRemoved,
    value == null
        ? Icons.battery_unknown
        : value
        ? Icons.battery_charging_full
        : Icons.battery_alert_outlined,
    value == null
        ? StatusTone.neutral
        : value
        ? StatusTone.success
        : StatusTone.danger,
  );
  static DeviceStatus lock(bool? value) => DeviceStatus(
    value == null
        ? AppCopy.current.unknownBlockState
        : value
        ? AppCopy.current.reportedBlocked
        : AppCopy.current.reportedUnblocked,
    value == null
        ? Icons.help_outline
        : value
        ? Icons.lock_outline
        : Icons.lock_open_outlined,
    value == null ? StatusTone.neutral : StatusTone.info,
  );
  static DeviceStatus gps(bool? value) => DeviceStatus(
    value == null
        ? AppCopy.current.unknownGps
        : value
        ? AppCopy.current.validGps
        : AppCopy.current.noValidGpsFix,
    value == true ? Icons.gps_fixed : Icons.gps_not_fixed,
    value == null
        ? StatusTone.neutral
        : value
        ? StatusTone.success
        : StatusTone.warning,
  );
  Widget chip({bool compact = false}) => StatusChip(label: label, icon: icon, tone: tone, compact: compact);
}
