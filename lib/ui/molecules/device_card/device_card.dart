import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/ui/components/status_chip.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class DeviceCard extends StatelessWidget {
  final String deviceName;
  final String? address;
  final double? totalDistance;
  final bool? ignitionStatus;
  final bool? motion;
  final String? status;
  final DateTime? positionTime;
  final bool loading;
  final VoidCallback onTap;
  final List<Widget>? actions;
  final bool? charge;
  final bool reachedTarget;
  const DeviceCard({
    super.key,
    required this.deviceName,
    this.address,
    required this.totalDistance,
    this.ignitionStatus,
    this.motion,
    this.status,
    this.positionTime,
    required this.loading,
    required this.onTap,
    this.actions,
    this.charge,
    this.reachedTarget = false,
  });
  @override
  Widget build(BuildContext context) {
    final connection = DeviceStatus.communication(status);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(color: connection.tone.background(context), borderRadius: BorderRadius.circular(14)),
                    child: Icon(Icons.directions_car_outlined, color: connection.tone.foreground(context)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(deviceName, style: Theme.of(context).textTheme.titleMedium)),
                  ...?actions,
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  connection.chip(compact: true),
                  DeviceStatus.motion(motion).chip(compact: true),
                  DeviceStatus.ignition(ignitionStatus, lastKnown: status != 'online').chip(compact: true),
                  DeviceStatus.power(charge).chip(compact: true),
                  if (reachedTarget)
                    StatusChip(
                      label: AppCopy.current.mileageTargetReached,
                      icon: Icons.notifications_active_outlined,
                      tone: StatusTone.warning,
                    ),
                ],
              ),
              if (address?.isNotEmpty == true) ...[
                const SizedBox(height: AppSpacing.md),
                Text(address!, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  Text(
                    totalDistance == null ? '— km' : '${AppCopy.number(totalDistance! / 1000)} km',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    positionTime == null
                        ? AppCopy.current.noTimestampAvailable
                        : AppCopy.current.updatedAt(AppCopy.dateTime(positionTime!)),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
