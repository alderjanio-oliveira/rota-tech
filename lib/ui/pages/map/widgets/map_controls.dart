import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:flutter/material.dart';

class MapControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const MapControlButton({super.key, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final label = icon == Icons.swap_horiz
        ? AppCopy.current.nextVehicle
        : icon == Icons.visibility
        ? AppCopy.current.vehicleDetails
        : icon == Icons.lock || icon == Icons.lock_open || icon == Icons.lock_outline
        ? AppCopy.current.commands
        : icon == Icons.my_location
        ? AppCopy.current.centerMap
        : AppCopy.current.followVehicle;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(tooltip: label, onPressed: onTap, icon: Icon(icon), color: Theme.of(context).colorScheme.primary),
    );
  }
}

class MapFilterBadge extends StatelessWidget {
  final String label;
  final VoidCallback onClear;
  const MapFilterBadge({super.key, required this.label, required this.onClear});
  @override
  Widget build(BuildContext context) => Material(
    borderRadius: BorderRadius.circular(16),
    elevation: 2,
    child: Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.filter_alt_outlined, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: Text(label)),
          IconButton(tooltip: AppCopy.current.clearMapFilter, onPressed: onClear, icon: const Icon(Icons.close)),
        ],
      ),
    ),
  );
}
