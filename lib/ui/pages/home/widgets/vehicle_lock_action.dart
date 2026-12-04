import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/ui/controllers/home_controller.dart';
import 'package:app_tracking/ui/molecules/modal/modal_generic_molecule.dart';
import 'package:app_tracking/ui/pages/home/widgets/egine_action_modal.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VehicleLockAction extends StatelessWidget {
  final DeviceModel device;
  final HomeController controller;
  const VehicleLockAction({super.key, required this.device, required this.controller});
  @override
  Widget build(BuildContext context) => Obx(() {
    final pending = controller.vehicles.commandStates[device.id]?.pending == true;
    final status = DeviceStatus.lock(device.attributes.lockState.value);
    return IconButton(
      tooltip: pending ? AppCopy.current.commandSentAwaitingTelemetry : '${AppCopy.current.commands} · ${status.label}',
      onPressed: pending || device.loading.value
          ? null
          : () {
              final blocked = device.attributes.lockState.value;
              void send(bool block) {
                final index = controller.vehicles.list.indexWhere((item) => item.id == device.id);
                if (index >= 0) controller.sendCommand(index, block ? 'engineStop' : 'engineResume');
              }

              if (blocked == null) {
                EngineActionModal.show(context: context, onEngineOn: () => send(false), onEngineOff: () => send(true));
                return;
              }
              GenericModalMolecule.show(
                context: context,
                isDanger: !blocked,
                title: blocked ? AppCopy.current.unblockVehicle : AppCopy.current.blockVehicle,
                description: blocked
                    ? AppCopy.current.doYouWantToUnblockThisVehicle
                    : AppCopy.current.blockThisVehicleThisMayStopItRemotely,
                primaryMethod: () => send(!blocked),
                secondyMethod: () {},
              );
            },
      icon: pending ? const Icon(Icons.schedule) : Icon(device.attributes.lockState.value == null ? Icons.lock_outline : status.icon),
      color: status.tone.foreground(context),
    );
  });
}
