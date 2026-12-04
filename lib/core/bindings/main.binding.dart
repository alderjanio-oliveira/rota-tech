import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/core/services/auth_service.dart';
import 'package:app_tracking/core/services/local_billing_config_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/client_state.dart';
import 'package:app_tracking/data/notification_state.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/controllers/auth_controller.dart';
import 'package:get/get.dart';

class MainBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(UserSessionService(), permanent: true);
    Get.put(TraccarWebSocketService(session: Get.find<UserSessionService>()), permanent: true);
    Get.lazyPut<ReverseGeocodeService>(() => ReverseGeocodeService());
    Get.lazyPut<VehicleServices>(
      () => VehicleServices(geocodeService: Get.find<ReverseGeocodeService>(), session: Get.find<UserSessionService>()),
      fenix: true,
    );
    Get.put(
      VehicleState(
        vehicleServices: Get.find<VehicleServices>(),
      ),
      permanent: true,
    );
    Get.put(ClientState(), permanent: true);
    Get.put(NotificationState(), permanent: true);
    Get.put(
      ApiHelper(
        session: Get.find<UserSessionService>(),
      ),
      permanent: true,
    );
    Get.lazyPut(() => AuthService(session: Get.find<UserSessionService>(), apiHelper: Get.find<ApiHelper>()), fenix: true);

    Get.lazyPut<TraccarService>(() => TraccarService());
    // Precisa ficar disponível pro app inteiro (ClientAdminService/TraccarService
    // leem toleranceDays daqui), não só quando o usuário abre a tela de Config.
    Get.lazyPut(() => BillingConfigService());
    Get.lazyPut(() => AuthController(traccarService: Get.find<TraccarService>(), authService: Get.find<AuthService>()), fenix: true);
  }
}
