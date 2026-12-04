import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/controllers/vehicles/vehicles_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DateFilterCard extends StatelessWidget {
  final VehicleDetailsController controller;

  const DateFilterCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Obx(
                () => TextButton(
                  onPressed: controller.pickStartDate,
                  child: Text(
                    controller.startDate.value == null ? AppCopy.current.startDate : AppCopy.date(controller.startDate.value!),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => TextButton(
                  onPressed: controller.pickEndDate,
                  child: Text(
                    controller.endDate.value == null ? AppCopy.current.endDate : AppCopy.date(controller.endDate.value!),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.search),
              onPressed: controller.searchKmByPeriod,
            ),
          ],
        ),
      ),
    );
  }
}
