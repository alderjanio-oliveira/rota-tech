import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/pages/infos/trip_details_page.dart';
import 'package:flutter/material.dart';

class TripItemMolecule extends StatelessWidget {
  final DeviceReminder item;
  final VoidCallback onCancel;
  final VoidCallback? onMessage;

  const TripItemMolecule({super.key, required this.item, required this.onCancel, this.onMessage});

  @override
  Widget build(BuildContext context) {
    final traveledKm = item.reminder.traveledFor(item.totalDistance) / 1000;
    final targetKm = item.reminder.thresholdDistance / 1000;

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.device.name, style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(height: AppSpacing.xs),
                  Text(item.reminder.name, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  SizedBox(height: AppSpacing.sm),
                  Text('${AppCopy.number(traveledKm, 2)} / ${AppCopy.number(targetKm, 0)} km'),
                ],
              ),
            ),
            if (onMessage != null)
              IconButton(tooltip: AppCopy.current.sendTargetWhatsapp, onPressed: onMessage, icon: const Icon(Icons.message_outlined)),
            IconButton(tooltip: AppCopy.current.cancelReminder, onPressed: onCancel, icon: Icon(Icons.delete_outlined, size: 20)),
          ],
        ),
      ),
    );
  }
}
