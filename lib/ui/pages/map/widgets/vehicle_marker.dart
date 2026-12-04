import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class VehicleMarker extends StatelessWidget {
  final DeviceStatus status;
  final bool isSelected;
  const VehicleMarker({super.key, required this.status, required this.isSelected});
  @override
  Widget build(BuildContext context) => Semantics(
    label: status.label,
    selected: isSelected,
    child: AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: isSelected ? Theme.of(context).colorScheme.primary : status.tone.border(context),
          width: isSelected ? 3 : 1,
        ),
        boxShadow: const [BoxShadow(blurRadius: 8, color: Color(0x33000000))],
      ),
      child: Icon(Icons.navigation_rounded, color: status.tone.foreground(context), size: 20),
    ),
  );
}
