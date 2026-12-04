import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:flutter/material.dart';

class TripCard extends StatelessWidget {
  final String label;
  final String? valueKm;
  final VoidCallback onReset;
  final TextEditingController target;

  const TripCard({
    super.key,
    required this.label,
    required this.valueKm,
    required this.onReset,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyle(fontSize: 16)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    "${valueKm ?? ' - '} km",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: onReset,
                  child: Text(AppCopy.current.reset),
                ),
              ],
            ),
            ListTile(
              contentPadding: EdgeInsets.all(0),
              horizontalTitleGap: 0,
              leading: Icon(Icons.warning_sharp, color: StatusTone.warning.foreground(context)),
              title: Text(AppCopy.current.willNotify(target.text)),
            ),
          ],
        ),
      ),
    );
  }
}
