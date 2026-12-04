import 'package:app_tracking/ui/pages/map/map_page.dart';
import 'package:app_tracking/ui/pages/map/widgets/vehicle_marker.dart';
import 'package:app_tracking/ui/theme/app_theme.dart';
import 'package:app_tracking/core/i18n/generated/app_localizations.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'dart:async';
import 'dart:convert';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/core/config/map_tracking_config.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/controllers/map_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'socket_fixtures.dart';
import 'support.dart';

class PositionFixture extends TraccarService {
  int reads = 0;
  bool fail = false;
  Completer<List<dynamic>>? pending;
  final positions = <dynamic>[
    {
      'deviceId': 1,
      'latitude': -3.1,
      'longitude': -60.1,
      'course': 0,
      'attributes': {'totalDistance': 1000},
    },
  ];
  @override
  Future<List<dynamic>> getAllPositions() async {
    reads++;
    if (fail) throw StateError('HTTP failed');
    return pending?.future ?? positions;
  }
}

class OfflineTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) => const AssetImage('assets/branding/symbol-light.png');
}

void main() {
  setUpAll(initializeTestApp);
  late UserSessionService session;
  late VehicleState fleet;
  late PositionFixture service;
  late TraccarWebSocketService socket;
  late TestSocketChannel channel;
  late MapCustomController map;
  setUp(() {
    session = Get.put(UserSessionService())..setSessionId('test-session');
    fleet = VehicleState(
      vehicleServices: VehicleServices(session: session, geocodeService: ReverseGeocodeService()),
    );
    fleet.list.add(DeviceModel.fromJson({'id': 1, 'name': 'Test', 'status': 'online', 'attributes': <String, dynamic>{}}));
    service = PositionFixture();
    channel = TestSocketChannel();
    socket = TraccarWebSocketService(session: session, factory: (_, _) => channel);
    map = MapCustomController(service, socket, MapTrackingConfig(mode: TrailMode.byPoints, value: 2000), fleet);
  });
  tearDown(() {
    map.onClose();
    socket.disconnect();
    fleet.clearSession();
    Get.reset();
  });
  test('Concurrent refreshes share a request, and errors keep the last map positions', () async {
    service.pending = Completer<List<dynamic>>();
    final first = map.loadDevices();
    final second = map.loadDevices();
    expect(service.reads, 1);
    service.pending!.complete(service.positions);
    await Future.wait([first, second]);
    expect(map.devices.length, 1);
    service.pending = null;
    service.fail = true;
    await map.loadDevices();
    expect(map.loadError.value, isNotNull);
    expect(map.devices.single.latitude, -3.1);
  });
  testWidgets('Refresh preserves trails and does not register duplicate motion subscriptions', (tester) async {
    map.init();
    await map.loadDevices();
    await tester.pump();
    channel.incoming.add(
      jsonEncode({
        'positions': [
          {
            'deviceId': 1,
            'latitude': -3.2,
            'longitude': -60.2,
            'speed': 0,
            'course': 0,
            'deviceTime': '2026-11-18T18:00:00Z',
            'attributes': {'ignition': 1, 'blocked': 0},
          },
        ],
      }),
    );
    await tester.pump();
    await tester.pump();
    final trail = map.trails[1];
    expect(trail!.last, isNotEmpty);
    await map.loadDevices();
    await map.loadDevices();
    expect(identical(map.trails[1], trail), isTrue);
    expect(map.devices.single.latitude, -3.2);
    expect(map.devices.single.ignition, isTrue);
    expect(map.devices.single.blocked, isFalse);
  });
  test('An incomplete GPS record cannot hide other valid vehicle positions', () async {
    fleet.list.add(DeviceModel.fromJson({'id': 2, 'name': 'Other', 'status': 'online', 'attributes': <String, dynamic>{}}));
    service.positions.add({'deviceId': 2, 'latitude': null, 'longitude': -60});
    await map.loadDevices();
    expect(map.devices.length, 1);
    expect(map.loadError.value, isNull);
  });
  test('A result received after map disposal is ignored', () async {
    service.pending = Completer<List<dynamic>>();
    final request = map.loadDevices();
    map.onClose();
    service.pending!.complete(service.positions);
    await request;
    expect(map.devices, isEmpty);
  });
  testWidgets('Pinch zoom keeps the same map and socket; refresh failures keep markers and camera', (tester) async {
    var connections = 0;
    final shared = TraccarWebSocketService(
      session: session,
      factory: (_, _) {
        connections++;
        return channel;
      },
    );
    Get.put<TraccarService>(service);
    Get.put(fleet);
    Get.put(shared);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light,
        locale: AppPreferences.instance.effectiveLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppPreferences.supportedLocales,
        home: Scaffold(body: MapWidget(tileProvider: OfflineTiles())),
      ),
    );
    await tester.pumpAndSettle();
    final dynamic state = tester.state(find.byType(MapWidget));
    final before = state.mapController.camera.zoom as double;
    final center = tester.getCenter(find.byType(FlutterMap));
    final left = await tester.startGesture(center - const Offset(35, 0), pointer: 1);
    final right = await tester.startGesture(center + const Offset(35, 0), pointer: 2);
    await tester.pump();
    await left.moveTo(center - const Offset(90, 0));
    await right.moveTo(center + const Offset(90, 0));
    await tester.pump(const Duration(milliseconds: 100));
    await left.up();
    await right.up();
    await tester.pumpAndSettle();
    expect(state.mapController.camera.zoom, greaterThan(before));
    expect(service.reads, 1);
    expect(connections, 1);
    final zoom = state.mapController.camera.zoom;
    service.fail = true;
    await state.controller.loadDevices();
    await tester.pumpAndSettle();
    expect(identical(tester.state(find.byType(MapWidget)), state), isTrue);
    expect(state.mapController.camera.zoom, zoom);
    expect(find.byType(VehicleMarker), findsOneWidget);
    expect(connections, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    shared.disconnect();
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('Typing a partial name filters multiple map markers without reloading', (tester) async {
    fleet.list.assignAll([
      for (final entry in [(1, 'Caminhão Azul'), (2, 'Moto Azul'), (3, 'Verde')])
        DeviceModel.fromJson({'id': entry.$1, 'name': entry.$2, 'status': 'online', 'attributes': <String, dynamic>{}}),
    ]);
    service.positions.addAll([
      for (final id in [2, 3]) {'deviceId': id, 'latitude': -3.1 - id / 100, 'longitude': -60.1, 'attributes': <String, dynamic>{}},
    ]);
    final query = ''.obs;
    Get.put<TraccarService>(service);
    Get.put(fleet);
    Get.put(socket);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light,
        locale: AppPreferences.instance.effectiveLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppPreferences.supportedLocales,
        home: Scaffold(
          body: MapWidget(searchQuery: query, tileProvider: OfflineTiles()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(VehicleMarker), findsNWidgets(3));
    query.value = 'a';
    await tester.pumpAndSettle();
    expect(find.byType(VehicleMarker), findsNWidgets(3));
    query.value = 'zu';
    await tester.pumpAndSettle();
    expect(find.byType(VehicleMarker), findsNWidgets(2));
    query.value = 'CAMINHAO';
    await tester.pumpAndSettle();
    expect(find.byType(VehicleMarker), findsOneWidget);
    query.value = '';
    await tester.pumpAndSettle();
    expect(find.byType(VehicleMarker), findsNWidgets(3));
    expect(service.reads, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
