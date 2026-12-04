import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
// Feature TEMPORÁRIA: aplica a tolerância de bloqueio aos clientes que já
// existiam antes dela existir. Depois que todos os clientes ativos forem
// migrados, esta tela/controller/rota podem ser removidos.
import 'package:app_tracking/ui/controllers/legacy_tolerance_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LegacyTolerancePage extends GetView<LegacyToleranceController> {
  const LegacyTolerancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.current.gracePeriodMigration)),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.clients.isEmpty) {
          return Center(child: Text(AppCopy.current.noClientsFound));
        }

        return ListView(
          padding: EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              AppCopy.current.graceMigrationHint(controller.toleranceDays),
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.pending.isEmpty || controller.isApplyingAll.value ? null : controller.applyToAllPending,
                icon: controller.isApplyingAll.value
                    ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(Icons.playlist_add_check),
                label: Text(AppCopy.current.applyPending(controller.pending.length)),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            ...controller.clients.map((client) => _LegacyToleranceItem(client: client, controller: controller)),
          ],
        );
      }),
    );
  }
}

class _LegacyToleranceItem extends StatelessWidget {
  final dynamic client;
  final LegacyToleranceController controller;

  const _LegacyToleranceItem({required this.client, required this.controller});

  @override
  Widget build(BuildContext context) {
    final appliedAt = client.legacyToleranceAppliedAt;
    final applied = appliedAt != null;

    return Obx(() {
      final isApplying = controller.applyingIds.contains(client.id);

      return Container(
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: Theme.of(context).cardColor),
        child: Row(
          children: [
            Icon(
              applied ? Icons.check_circle : Icons.schedule,
              color: applied ? StatusTone.success.foreground(context) : StatusTone.warning.foreground(context),
              size: 22,
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client.name, style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 2),
                  Text(
                    applied ? AppCopy.current.appliedOn(_formatDate(appliedAt)) : AppCopy.current.pending,
                    style: TextStyle(
                      fontSize: 12,
                      color: applied ? StatusTone.success.foreground(context) : StatusTone.warning.foreground(context),
                    ),
                  ),
                ],
              ),
            ),
            if (!applied)
              isApplying
                  ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : TextButton(
                      onPressed: () => controller.applyToOne(client),
                      child: Text(AppCopy.current.apply),
                    ),
          ],
        ),
      );
    });
  }

  String _formatDate(DateTime date) {
    return AppCopy.date(date);
  }
}
