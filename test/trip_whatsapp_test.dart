import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/pages/infos/trip_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'support.dart';

class TripService extends TraccarService {
  List<Map<String, dynamic>> owners = [];
  @override
  Future<List<Map<String, dynamic>>> getUsersByDevice(int deviceId) async => owners;
  @override
  Future<List<Map<String, dynamic>>> getDistanceReminders(int deviceId) async => [
    {'id': 10, 'name': 'Óleo', 'thresholdDistance': 100000, 'startValue': 1000000, 'status': 'pending'},
  ];
}

void main() {
  setUpAll(initializeTestApp);
  tearDown(() => Get.reset());
  for (final hasClient in [false, true]) {
    testWidgets('Kms rodados requests confirmation without ${hasClient ? 'phone' : 'client'}', (tester) async {
      final session = Get.put(UserSessionService())..setAdmin(true);
      final fleet = Get.put(
        VehicleState(
          vehicleServices: VehicleServices(session: session, geocodeService: ReverseGeocodeService()),
        ),
      );
      fleet.list.add(
        DeviceModel.fromJson({
          'id': 1,
          'name': 'Moto',
          'attributes': {'totalDistance': 1080000},
        }),
      );
      final service = TripService();
      if (hasClient) {
        service.owners = [
          {'id': 2, 'name': 'Ana', 'email': 'ana@example.invalid', 'attributes': <String, dynamic>{}},
        ];
      }
      Get.put<TraccarService>(service);
      await tester.pumpWidget(const GetMaterialApp(home: TripDetailsPage()));
      await tester.pumpAndSettle();
      expect(find.text('Moto'), findsOneWidget);
      await tester.tap(find.byTooltip(AppCopy.current.sendTargetWhatsapp));
      await tester.pumpAndSettle();
      expect(find.text(AppCopy.current.confirmWhatsappWithoutRecipient), findsOneWidget);
      await tester.tap(find.text(AppCopy.current.cancel));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Moto'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      fleet.clearSession();
    });
  }
}
