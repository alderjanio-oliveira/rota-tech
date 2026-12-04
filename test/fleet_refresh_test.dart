import 'dart:async';
import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/data/command_dispatch_exception.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/core/services/position_event_handler.dart';
import 'package:app_tracking/core/services/notification_service.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/controllers/home_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'support.dart';

class FailedAddress extends ReverseGeocodeService {
  @override
  Future<String?> getAddress(double lat, double lon) async => throw StateError('address network failed');
}

class FleetFixture extends VehicleServices {
  bool failDevices = false;
  bool failPositions = false;
  FleetFixture(UserSessionService session, {ReverseGeocodeService? geocode})
    : super(session: session, geocodeService: geocode ?? FailedAddress());
  @override
  Future<List<dynamic>> getDevices() async {
    if (failDevices) throw StateError('devices network failed');
    return [
      {'id': 1, 'name': 'Test', 'status': 'online', 'attributes': <String, dynamic>{}},
    ];
  }

  @override
  Future<Map<int, Map<String, dynamic>>> getLastPositions() async {
    if (failPositions) throw StateError('positions network failed');
    return {
      1: {
        'id': 10,
        'latitude': -3.1,
        'longitude': -60.1,
        'valid': true,
        'deviceTime': '2026-11-18T18:00:00Z',
        'attributes': {'ignition': true, 'totalDistance': 1000},
      },
    };
  }
}

class SlowAddress extends ReverseGeocodeService {
  final result = Completer<String?>();
  @override
  Future<String?> getAddress(double lat, double lon) => result.future;
}

class ConflictApi extends ApiHelper {
  ConflictApi(UserSessionService session) : super(session: session);
  @override
  Future<dynamic> postJson(Map<String, dynamic> body, String url) async => http.Response('', 409);
}

void main() {
  setUpAll(initializeTestApp);
  late UserSessionService session;
  late FleetFixture source;
  late VehicleState fleet;
  late HomeController home;
  setUp(() {
    session = Get.put(UserSessionService());
    source = FleetFixture(session);
    fleet = VehicleState(vehicleServices: source);
    home = HomeController(
      traccarService: TraccarService(),
      geocodeService: source.geocodeService,
      vehicles: fleet,
      socketService: TraccarWebSocketService(session: session),
      eventHandler: PositionEventHandler(NotificationService()),
      session: session,
    );
  });
  tearDown(() {
    home.onClose();
    fleet.clearSession();
    Get.reset();
  });
  test('An address lookup failure does not become a fleet load error', () async {
    await home.loadDevices();
    expect(home.errorMessage.value, isEmpty);
    expect(fleet.list.length, 1);
    expect(fleet.list.single.attributes.ignition, isTrue);
    expect(fleet.list.single.positionLoaded, isTrue);
  });
  test('A failed reload preserves the previous fleet and its latest telemetry', () async {
    await home.loadDevices();
    source.failDevices = true;
    await home.loadDevices();
    expect(home.errorMessage.value, isNotEmpty);
    expect(fleet.list.length, 1);
    expect(fleet.list.single.attributes.ignition, isTrue);
    source.failDevices = false;
    source.failPositions = true;
    await home.loadDevices();
    expect(home.errorMessage.value, isNotEmpty);
    expect(fleet.list.single.attributes.ignition, isTrue);
    expect(fleet.list.single.attributes.totalDistance, 1000);
  });
  test('A slow optional address cannot delay completion of a fleet refresh', () async {
    final addresses = SlowAddress();
    final source = FleetFixture(session, geocode: addresses);
    final localFleet = VehicleState(vehicleServices: source);
    final controller = HomeController(
      traccarService: TraccarService(),
      geocodeService: addresses,
      vehicles: localFleet,
      socketService: TraccarWebSocketService(session: session),
      eventHandler: PositionEventHandler(NotificationService()),
      session: session,
    );
    await controller.loadDevices().timeout(const Duration(seconds: 1));
    expect(localFleet.list.length, 1);
    expect(controller.errorMessage.value, isEmpty);
    addresses.result.complete(null);
    await Future<void>.delayed(Duration.zero);
    controller.onClose();
    localFleet.clearSession();
  });
  testWidgets('A refused command reports the command conflict without hiding fleet data', (tester) async {
    await home.loadDevices();
    home.traccarService.apiHelper = ConflictApi(session);
    await tester.pumpWidget(GetMaterialApp(home: const Scaffold(body: Text('Fleet'))));
    await home.sendCommand(0, 'engineStop');
    await tester.pumpAndSettle();
    expect(home.errorMessage.value, isEmpty);
    expect(fleet.list.length, 1);
    expect(fleet.commandErrors[1]!.reason, CommandFailure.conflict);
    expect(fleet.commandErrors[1]!.statusCode, 409);
    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
