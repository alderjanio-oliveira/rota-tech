import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/core/ui/drawer/scaffold/app_scaffold.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/ui/controllers/clients_details_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

part 'client_edit_page.dart';
part 'widgets/client_header.dart';
part 'widgets/client_sections.dart';

enum _ClientAction { edit, sendClientInfo, sendBilling, sendContractOk, viewOnMap }

class ClientsDatailsPage extends GetView<ClientsDetailsController> {
  const ClientsDatailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text(AppCopy.current.client)),
      body: Obx(() {
        final linkedDevices = controller.linkedDevices;

        return ListView(
          padding: EdgeInsets.all(AppSpacing.lg),
          children: [
            _Header(
              name: controller.clientName.value,
              daysToExpire: controller.daysToExpire,
              expiresAt: controller.formatDate(controller.expiresAt.value),
              onEdit: () => _openEditSheet(context),
              onSendClientInfo: controller.sendClientInfoMessage,
              onSendBilling: controller.sendBillingMessage,
              onSendContractOk: controller.sendContractOkMessage,
              onViewOnMap: () => _viewOnMap(linkedDevices, controller.clientName.value),
            ),
            SizedBox(height: AppSpacing.lg),
            _Section(
              title: AppCopy.current.linkedVehicles,
              trailing: '${linkedDevices.length}',
              child: controller.isLoadingLinks.value
                  ? Padding(
                      padding: EdgeInsets.all(18),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : linkedDevices.isEmpty
                  ? _EmptyState(text: AppCopy.current.noVehiclesLinkedToThisClient)
                  : Column(
                      children: linkedDevices.map((device) {
                        return _DeviceTile(
                          device: device,
                          icon: Icons.link_off,
                          actionLabel: AppCopy.current.unlink,
                          onTap: () => controller.confirmUnlink(device),
                        );
                      }).toList(),
                    ),
            ),
            SizedBox(height: AppSpacing.lg),
            Card(
              child: ListTile(
                leading: const Icon(Icons.add_link),
                title: Text(AppCopy.current.addVehicle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openVehiclePicker(context),
              ),
            ),
          ],
        );
      }),
    );
  }

  void _viewOnMap(List<DeviceModel> devices, String clientName) {
    if (devices.isEmpty) {
      Get.snackbar(AppCopy.current.noLinkedVehicles, AppCopy.current.linkAVehicleToThisClientToViewItOnTheMap);
      return;
    }

    Get.toNamed(Routes.map, arguments: {'deviceIds': devices.map((d) => d.id).toList(), 'label': clientName});
  }

  void _openEditSheet(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _ClientEditPage(controller: controller)));
  }

  void _openVehiclePicker(BuildContext context) {
    controller.vehicleSearchController.clear();
    controller.vehicleSearch.value = '';
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: SizedBox(
          height: (MediaQuery.sizeOf(context).height * .65 - MediaQuery.viewInsetsOf(context).bottom).clamp(120, 540),
          child: Obx(
            () => SingleChildScrollView(
              child: _Section(
                title: AppCopy.current.addVehicle,
                child: Column(
                  children: [
                    TextField(
                      controller: controller.vehicleSearchController,
                      autofocus: true,
                      onChanged: (value) => controller.vehicleSearch.value = value,
                      decoration: InputDecoration(hintText: AppCopy.current.searchByNameOrId, prefixIcon: const Icon(Icons.search)),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (controller.vehicleSearch.value.trim().isEmpty)
                      _EmptyState(text: AppCopy.current.searchForAnAvailableVehicle)
                    else if (controller.availableDevices.isEmpty)
                      _EmptyState(text: AppCopy.current.noVehiclesMatchYourSearch)
                    else
                      for (final device in controller.availableDevices)
                        _DeviceTile(
                          device: device,
                          icon: Icons.add_link,
                          actionLabel: AppCopy.current.linkVehicle,
                          onTap: () => controller.confirmLink(device),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
