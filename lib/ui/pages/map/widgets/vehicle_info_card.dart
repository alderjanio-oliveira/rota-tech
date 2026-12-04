import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/data/lock_command_state.dart';
import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/ui/components/status_chip.dart';
import 'package:app_tracking/ui/model/positiion_model.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class VehicleInfoCard extends StatelessWidget {
  final DevicePosition device;
  final LockCommandState? commandState;
  final bool isTracingRoute;
  final bool hasRoute;
  final VoidCallback onTraceRoute;
  final VoidCallback onClearRoute;
  const VehicleInfoCard({
    super.key,
    required this.device,
    this.commandState,
    required this.isTracingRoute,
    required this.hasRoute,
    required this.onTraceRoute,
    required this.onClearRoute,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(device.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              DeviceStatus.communication(device.status).chip(compact: true),
              DeviceStatus.motion(device.motion).chip(compact: true),
              DeviceStatus.ignition(device.ignition, lastKnown: device.status != 'online').chip(compact: true),
              DeviceStatus.power(device.charge).chip(compact: true),
              DeviceStatus.lock(device.blocked).chip(compact: true),
              DeviceStatus.gps(device.gpsValid).chip(compact: true),
              if (commandState != null && commandState!.phase != LockCommandPhase.confirmed)
                StatusChip(
                  label: commandState!.pending ? AppCopy.current.commandSentAwaitingTelemetry : AppCopy.current.commandNotConfirmed,
                  icon: Icons.schedule,
                  tone: StatusTone.warning,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            device.positionTime == null
                ? AppCopy.current.noTimestampAvailable
                : AppCopy.current.updatedAt(AppCopy.dateTime(device.positionTime!)),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('${AppCopy.number(device.totalDistance / 1000, 2)} km', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  final link = 'https://www.google.com/maps?q=${device.latitude},${device.longitude}';
                  SharePlus.instance.share(ShareParams(text: AppCopy.current.shareLocation(device.name, link)));
                },
                icon: const Icon(Icons.share_outlined, size: 18),
                label: Text(AppCopy.current.share),
              ),
              FilledButton.icon(
                onPressed: isTracingRoute
                    ? null
                    : hasRoute
                    ? onClearRoute
                    : onTraceRoute,
                icon: Icon(
                  isTracingRoute
                      ? Icons.hourglass_top
                      : hasRoute
                      ? Icons.close
                      : Icons.directions_outlined,
                  size: 18,
                ),
                label: Text(hasRoute ? AppCopy.current.clearRoute : AppCopy.current.getDirections),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
