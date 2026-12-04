import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/controllers/vehicles/vehicles_detail_controller.dart';
import 'package:get/get.dart';

class VehicleDetailsBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VehicleDetailsController>(
      () => VehicleDetailsController(
        traccarService: Get.find<TraccarService>(),
        device: Get.arguments,
        vehicleState: Get.find<VehicleState>(),
      ),
    );
  }
}
