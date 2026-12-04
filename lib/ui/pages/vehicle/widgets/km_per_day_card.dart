import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:flutter/material.dart';

class KmPerDayCard extends StatelessWidget {
  final double km;

  const KmPerDayCard({super.key, required this.km});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppCopy.current.totalDistance, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text("${AppCopy.number(km, 2)} km", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
