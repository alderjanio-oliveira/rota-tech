import 'package:app_tracking/app/services/device_admin_service.dart';
import 'package:app_tracking/ui/pages/vehicle/vehicle_edit_page.dart';
import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/app/services/km_report_pdf.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/i18n/tracker_command_copy.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/distance_reminder_model.dart';
import 'package:app_tracking/data/tracker_sms_command.dart';
import 'package:app_tracking/data/lock_command_state.dart';
import 'package:app_tracking/ui/controllers/vehicles/vehicles_detail_controller.dart';
import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/ui/components/status_chip.dart';
import 'package:app_tracking/ui/components/app_state_view.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/ui/molecules/modal/modal_generic_molecule.dart';
import 'package:app_tracking/ui/pages/vehicle/widgets/data_filter.dart';
import 'package:app_tracking/ui/pages/vehicle/widgets/km_day_item.dart';
import 'package:app_tracking/ui/pages/vehicle/widgets/reminder_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

part 'widgets/vehicle_summary.dart';
part 'widgets/vehicle_commands.dart';
part 'widgets/vehicle_target_history.dart';
part 'vehicle_mileage_page.dart';
part 'vehicle_targets_page.dart';

class VehicleDetailsPage extends GetView<VehicleDetailsController> {
  final DeviceModel device;
  const VehicleDetailsPage({super.key, required this.device});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Obx(() => Text(controller.liveDevice.name)),
      actions: [
        Obx(
          () => Get.find<UserSessionService>().isAdmin.value
              ? IconButton(
                  tooltip: AppCopy.current.editVehicle,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final saved = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => VehicleEditPage(
                          device: controller.liveDevice,
                          vehicles: controller.vehicleState,
                          service: DeviceAdminService(),
                        ),
                      ),
                    );
                    if (saved == true) Get.snackbar(AppCopy.current.success, AppCopy.current.vehicleUpdated);
                  },
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Obx(() {
          final current = controller.liveDevice;
          final command = controller.vehicleState.commandStates[current.id];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppCopy.current.overview, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DeviceStatus.communication(current.status).chip(),
                      DeviceStatus.motion(current.attributes.motion).chip(),
                      DeviceStatus.ignition(current.attributes.ignition, lastKnown: current.status != 'online').chip(),
                      DeviceStatus.power(current.attributes.charge).chip(),
                      DeviceStatus.lock(current.attributes.lockState.value).chip(),
                      DeviceStatus.gps(current.gpsValid).chip(),
                      if (command != null && command.phase != LockCommandPhase.confirmed)
                        StatusChip(
                          label: command.pending ? AppCopy.current.commandSentAwaitingTelemetry : AppCopy.current.commandNotConfirmed,
                          icon: Icons.schedule,
                          tone: StatusTone.warning,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(AppCopy.current.totalMileage, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    current.odometerKm == null ? '— km' : '${AppCopy.number(current.odometerKm!, 2)} km',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(AppCopy.current.lastCommunication, style: Theme.of(context).textTheme.bodySmall),
                  Text(current.lastUpdate == null ? AppCopy.current.noTimestampAvailable : AppCopy.dateTime(current.lastUpdate!)),
                  const SizedBox(height: AppSpacing.md),
                  Text(AppCopy.current.lastGpsPosition, style: Theme.of(context).textTheme.bodySmall),
                  Text(current.positionTime == null ? AppCopy.current.noTimestampAvailable : AppCopy.dateTime(current.positionTime!)),
                  if (current.status != 'online') ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(AppCopy.current.notConfirmedAsCurrent, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: AppSpacing.lg),
        _LinkedClientCard(controller: controller),
        const SizedBox(height: 20),
        _destination(context, AppCopy.current.mileageHistory, Icons.insights_outlined, () => _VehicleMileagePage(controller: controller)),
        _destination(context, AppCopy.current.targets, Icons.flag_outlined, () => _VehicleTargetsPage(controller: controller)),
        Obx(
          () => Get.find<UserSessionService>().isAdmin.value
              ? _destination(
                  context,
                  AppCopy.current.trackerSetupBySms,
                  Icons.settings_input_antenna,
                  () => _VehicleCommandsPage(controller: controller),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );
  Widget _destination(BuildContext context, String title, IconData icon, Widget Function() page) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page())),
      ),
    ),
  );
}

class _VehicleCommandsPage extends StatelessWidget {
  final VehicleDetailsController controller;
  const _VehicleCommandsPage({required this.controller});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppCopy.current.commands)),
    body: Obx(
      () => Get.find<UserSessionService>().isAdmin.value
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [_SmsCommandsSection(controller: controller)],
            )
          : const SizedBox.shrink(),
    ),
  );
}
