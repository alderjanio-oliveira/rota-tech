import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:get/get.dart';

class MapBinding implements Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TraccarWebSocketService>()) Get.lazyPut(() => TraccarWebSocketService(), fenix: true);
  }
}
