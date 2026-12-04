import 'package:flutter/material.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final StatusTone tone;
  final bool compact;
  const StatusChip({super.key, required this.label, required this.icon, required this.tone, this.compact = false});
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 5 : 7),
        decoration: BoxDecoration(
          color: tone.background(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: tone.border(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: tone.foreground(context)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(color: tone.foreground(context), fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
