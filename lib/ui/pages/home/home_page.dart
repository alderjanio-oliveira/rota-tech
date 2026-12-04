import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/core/ui/drawer/app_drawer.dart';
import 'package:app_tracking/core/ui/drawer/scaffold/app_scaffold.dart';
import 'package:app_tracking/ui/components/app_state_view.dart';
import 'package:app_tracking/ui/components/status_legend.dart';
import 'package:app_tracking/ui/controllers/home_controller.dart';
import 'package:app_tracking/ui/molecules/device_card/device_card.dart';
import 'package:app_tracking/ui/molecules/notification_bell.dart';
import 'package:app_tracking/ui/pages/home/widgets/vehicle_lock_action.dart';
import 'package:app_tracking/ui/pages/map/map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = Get.find<HomeController>();
  bool _mapOpened = false;
  @override
  Widget build(BuildContext context) => AppScaffold(
    appBar: AppBar(
      title: Text(AppCopy.current.devices),
      actions: [
        const NotificationBell(),
        IconButton(tooltip: AppCopy.current.statusLegend, icon: const Icon(Icons.info_outline), onPressed: () => showStatusLegend(context)),
        IconButton(tooltip: AppCopy.current.refresh, icon: const Icon(Icons.refresh), onPressed: controller.loadDevices),
      ],
    ),
    drawer: const AppDrawer(),
    floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    floatingActionButton: Obx(
      () => !Get.find<UserSessionService>().isAdmin.value || controller.isMapView.value
          ? const SizedBox.shrink()
          : FloatingActionButton(
              tooltip: AppCopy.current.addDevice,
              onPressed: () => Get.toNamed(Routes.deviceCreate),
              child: const Icon(Icons.add),
            ),
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.searchController,
                  onChanged: (value) => controller.search.value = value,
                  decoration: InputDecoration(
                    hintText: AppCopy.current.searchDevices,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Obx(
                      () => controller.search.value.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(tooltip: AppCopy.current.close, icon: const Icon(Icons.close), onPressed: controller.clearSearch),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Obx(
                () => IconButton.filledTonal(
                  tooltip: controller.isMapView.value ? AppCopy.current.showList : AppCopy.current.showMap,
                  onPressed: controller.toggleMapView,
                  icon: Icon(controller.isMapView.value ? Icons.view_list_outlined : Icons.map_outlined),
                ),
              ),
            ],
          ),
        ),
        Obx(
          () => controller.socketService.connected.value
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    AppCopy.current.theAppConnectionWasInterruptedVehicleStatesAreTheLastReceived,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
        ),
        Obx(
          () => controller.errorMessage.value.isNotEmpty && controller.vehicles.list.isNotEmpty
              ? MaterialBanner(
                  content: Text(controller.errorMessage.value),
                  actions: [TextButton(onPressed: controller.loadDevices, child: Text(AppCopy.current.tryAgain))],
                )
              : const SizedBox.shrink(),
        ),
        Expanded(
          child: Obx(() {
            final isMap = controller.isMapView.value;
            if (isMap) _mapOpened = true;
            if (controller.isLoading.value && controller.vehicles.list.isEmpty) return const Center(child: CircularProgressIndicator());
            if (controller.errorMessage.value.isNotEmpty && controller.vehicles.list.isEmpty) {
              return AppStateView(
                icon: Icons.cloud_off_outlined,
                title: AppCopy.current.couldNotLoadData,
                actionLabel: AppCopy.current.tryAgain,
                onAction: controller.loadDevices,
              );
            }
            if (controller.vehicles.list.isEmpty) {
              return AppStateView(icon: Icons.directions_car_outlined, title: AppCopy.current.noDevicesFound);
            }
            final devices = controller.filteredVehicles;
            return IndexedStack(
              index: isMap ? 1 : 0,
              children: [
                devices.isEmpty
                    ? AppStateView(
                        icon: Icons.search_off,
                        title: AppCopy.current.noDevicesFound,
                        description: AppCopy.current.clearOrChangeYourSearchToSeeOtherVehicles,
                        actionLabel: AppCopy.current.showList,
                        onAction: controller.clearSearch,
                      )
                    : RefreshIndicator(
                        onRefresh: controller.loadDevices,
                        child: ListView.separated(
                          key: const PageStorageKey('fleet-list'),
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: devices.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final device = devices[index];
                            return DeviceCard(
                              deviceName: device.name,
                              address: device.attributes.address,
                              totalDistance: device.attributes.totalDistance,
                              ignitionStatus: device.attributes.ignition,
                              motion: device.attributes.motion,
                              status: device.status,
                              positionTime: device.positionTime,
                              loading: device.loading.value,
                              charge: device.attributes.charge,
                              onTap: () => Get.toNamed(Routes.vehicleDetails, arguments: device),
                              actions: [VehicleLockAction(device: device, controller: controller)],
                            );
                          },
                        ),
                      ),
                _mapOpened ? MapWidget(searchQuery: controller.search) : const SizedBox.shrink(),
              ],
            );
          }),
        ),
      ],
    ),
  );
}
