import 'package:app_tracking/ui/pages/settings/preferences_page.dart';
import 'package:app_tracking/core/bindings/auth_bindings.dart';
import 'package:app_tracking/core/bindings/billing_config_binding.dart';
import 'package:app_tracking/core/bindings/clients/client_create.dart';
import 'package:app_tracking/core/bindings/clients/clients_details.dart';
import 'package:app_tracking/core/bindings/clients/legacy_tolerance.dart';
import 'package:app_tracking/core/bindings/device_create_binding.dart';
import 'package:app_tracking/core/bindings/home_binding.dart';
import 'package:app_tracking/core/bindings/map_bindings.dart';
import 'package:app_tracking/core/bindings/notification_bindings.dart';
import 'package:app_tracking/core/bindings/vehicle/vehicle_details_bindings.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/ui/pages/billing/billing_config_page.dart';
import 'package:app_tracking/ui/pages/clients/client_create_page.dart';
import 'package:app_tracking/ui/pages/clients/clients_datails_page.dart';
import 'package:app_tracking/ui/pages/clients/clients_page.dart';
import 'package:app_tracking/ui/pages/clients/legacy_tolerance_page.dart';
import 'package:app_tracking/ui/pages/devices/device_create_page.dart';
import 'package:app_tracking/ui/pages/home/home_page.dart';
import 'package:app_tracking/ui/pages/infos/trip_details_page.dart';
import 'package:app_tracking/ui/pages/login/login_page.dart';
import 'package:app_tracking/ui/pages/map/client_map_page.dart';
import 'package:app_tracking/ui/pages/notification/notifications_page.dart';
import 'package:app_tracking/ui/pages/notification/notificatio_config.dart';
import 'package:app_tracking/ui/pages/vehicle/vehicle_details_page.dart';
import 'package:get/get.dart';

List<GetPage<dynamic>> mainRouters = <GetPage<dynamic>>[
  GetPage(name: Routes.preferences, page: () => const PreferencesPage()),
  GetPage(name: Routes.login, page: () => LoginPage(), binding: AuthBindings()),
  GetPage(name: Routes.home, page: () => HomePage(), binding: HomeBinding()),
  GetPage(name: Routes.map, page: () => const ClientMapPage(), binding: MapBinding()),
  GetPage(
    name: Routes.vehicleDetails,
    page: () => VehicleDetailsPage(device: Get.arguments ?? ''),
    binding: VehicleDetailsBindings(),
  ),
  GetPage(name: Routes.clients, page: () => const ClientsAdminPage()),
  GetPage(name: Routes.billingConfig, page: () => const BillingConfigPage(), binding: BillingConfigBinding()),
  GetPage(name: Routes.tripDetails, page: () => TripDetailsPage()),
  GetPage(name: Routes.notifications, page: () => const NotificationsPage()),
  GetPage(name: Routes.notificationConfig, page: () => NotificationConfigPage(), binding: NotificationConfigBindings()),
  GetPage(name: Routes.clientsDetails, page: () => const ClientsDatailsPage(), binding: ClientsDetailsBinding()),
  GetPage(name: Routes.legacyTolerance, page: () => const LegacyTolerancePage(), binding: LegacyToleranceBinding()),
  GetPage(name: Routes.clientsCreate, page: () => const ClientCreatePage(), binding: ClientCreateBinding()),
  GetPage(name: Routes.deviceCreate, page: () => const DeviceCreatePage(), binding: DeviceCreateBinding()),
];
