import 'package:app_tracking/data/client_devices_exception.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/i18n/generated/app_localizations.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/ui/pages/clients/clients_page.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/client_state.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/controllers/clients_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'support.dart';

class ClientFixtures extends TraccarService {
  final linksRequested = Completer<void>();
  final links = Completer<List<Map<String, dynamic>>>();
  bool failClients = false;
  int clientRequests = 0;
  @override
  Future<List<Map<String, dynamic>>> getClients() async {
    clientRequests++;
    if (failClients) throw Exception('users unavailable');
    return [
      {'id': 1, 'name': 'Ana'},
      {'id': 2, 'name': 'Bruno'},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> getDevicesPerUser({required Iterable<int> userIds}) {
    if (!linksRequested.isCompleted) linksRequested.complete();
    return links.future;
  }
}

class DeviceQueryFixture extends ApiHelper {
  final calls = <Uri>[];
  bool fail = false;
  DeviceQueryFixture(UserSessionService session) : super(session: session);
  @override
  Future<dynamic> get(dynamic url) async {
    final uri = Uri.parse(url.toString());
    calls.add(uri);
    if (fail) return http.Response('', 403);
    final id = int.parse(uri.queryParameters['userId']!);
    return http.Response(
      jsonEncode([
        {'id': id * 10, 'name': 'Vehicle $id', 'status': 'online', 'attributes': {}},
      ]),
      200,
    );
  }
}

class BulkLinksApi extends ApiHelper {
  final calls = <Uri>[];
  int permissionStatus = 200;
  int deviceStatus = 200;
  Object? devicePayload;
  BulkLinksApi(UserSessionService session) : super(session: session);
  @override
  Future<dynamic> get(dynamic url) async {
    final uri = Uri.parse(url.toString());
    calls.add(uri);
    if (uri.path.endsWith('/permissions')) {
      return http.Response(
        jsonEncode([
          {'userId': '1', 'deviceId': '10'},
          {'userId': 2, 'deviceId': 10},
          {'userId': 99, 'deviceId': 10},
        ]),
        permissionStatus,
      );
    }
    return http.Response(
      jsonEncode(
        devicePayload ??
            [
              {'id': '10', 'name': 'Car', 'status': 'online', 'attributes': {}},
            ],
      ),
      deviceStatus,
    );
  }
}

void main() {
  setUpAll(initializeTestApp);
  setUp(() {
    final session = Get.put(UserSessionService());
    Get.put(ClientState());
    Get.put(
      VehicleState(
        vehicleServices: VehicleServices(geocodeService: ReverseGeocodeService(), session: session),
      ),
    );
  });
  tearDown(() => Get.reset());
  test('Clients become visible while device links are still pending', () async {
    final service = ClientFixtures();
    final controller = ClientsAdminController(service);
    final request = controller.loadClients();
    await service.linksRequested.future;
    expect(controller.clients.list.map((client) => client.name), ['Ana', 'Bruno']);
    expect(controller.isLoading.value, isFalse);
    expect(controller.isLoadingDevices.value, isTrue);
    expect(controller.error.value, isEmpty);
    service.links.completeError(Exception('links failed'));
    await request;
    expect(controller.clients.list.length, 2);
    expect(controller.error.value, isEmpty);
    expect(controller.devicesError.value, isNotEmpty);
    expect(controller.deviceCountsReady.value, isFalse);
    expect(controller.isLoadingDevices.value, isFalse);
  });
  test('Client API errors remain distinct from link failures', () async {
    final service = ClientFixtures()..failClients = true;
    final controller = ClientsAdminController(service);
    await controller.loadClients();
    expect(controller.error.value, isNotEmpty);
    expect(controller.devicesError.value, isEmpty);
    expect(controller.isLoading.value, isFalse);
    expect(service.linksRequested.isCompleted, isFalse);
  });
  test('Link retries replace and deduplicate devices, including devices absent from fleet cache', () async {
    final service = ClientFixtures();
    final controller = ClientsAdminController(service);
    final request = controller.loadClients();
    await service.linksRequested.future;
    final link = {
      'userId': 1,
      'deviceId': 10,
      'device': {'id': 10, 'name': 'Car', 'status': 'online', 'attributes': <String, dynamic>{}},
    };
    service.links.complete([link, link]);
    await request;
    expect(controller.clients.list.first.deviceCount, 1);
    expect(controller.clients.list.last.deviceCount, 0);
    await controller.loadDevicesPerUser();
    expect(controller.clients.list.first.deviceCount, 1);
    expect(controller.deviceCountsReady.value, isTrue);
  });
  test('Device links use filtered devices requests instead of unfiltered permissions', () async {
    final api = DeviceQueryFixture(Get.find<UserSessionService>());
    final service = TraccarService()..apiHelper = api;
    final links = await service.getDevicesPerUser(userIds: [1, 2, 1]);
    expect(api.calls.length, 2);
    expect(api.calls.every((uri) => uri.path.endsWith('/devices')), isTrue);
    expect(api.calls.map((uri) => uri.queryParameters['userId']), ['1', '2']);
    expect(links.map((link) => link['deviceId']), [10, 20]);
    api.fail = true;
    await expectLater(service.getDevicesPerUser(userIds: [1]), throwsException);
  });
  testWidgets('Opening clients repeatedly loads and renders real controller results', (tester) async {
    final service = ClientFixtures()..links.complete([]);
    Get.put<TraccarService>(service);
    await tester.pumpWidget(
      GetMaterialApp(
        locale: AppPreferences.instance.effectiveLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppPreferences.supportedLocales,
        getPages: [GetPage(name: '/clients', page: () => const ClientsAdminPage())],
        home: Scaffold(
          body: TextButton(onPressed: () => Get.toNamed('/clients'), child: const Text('Open clients')),
        ),
      ),
    );
    for (var attempt = 0; attempt < 3; attempt++) {
      await tester.tap(find.text('Open clients'));
      await tester.pumpAndSettle();
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text(AppCopy.current.noClientsFound), findsNothing);
      Get.back();
      await tester.pumpAndSettle();
    }
    expect(service.clientRequests, 3);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  test('Admin queries all links using both permission keys and normalizes IDs', () async {
    final session = Get.find<UserSessionService>()..setAdmin(true);
    final api = BulkLinksApi(session);
    final service = TraccarService()..apiHelper = api;
    final result = await service.getDevicesPerUser(userIds: [1, 2]);
    expect(api.calls.length, 2);
    expect(api.calls.first.queryParameters, {'userId': '0', 'deviceId': '0'});
    expect(api.calls.last.queryParameters['all'], 'true');
    expect(result.map((item) => item['userId']), [1, 2]);
    expect(result.first['deviceId'], 10);
    expect(result.first['device']['id'], 10);
  });
  test('Deployments without bulk permissions fall back to user-scoped devices', () async {
    final session = Get.find<UserSessionService>()..setAdmin(true);
    final api = BulkLinksApi(session)..permissionStatus = 404;
    final service = TraccarService()..apiHelper = api;
    final result = await service.getDevicesPerUser(userIds: [1]);
    expect(result.single['deviceId'], 10);
    expect(api.calls.last.queryParameters['userId'], '1');
  });
  test('Session and permission failures retain their HTTP status', () async {
    final session = Get.find<UserSessionService>()..setAdmin(true);
    final api = BulkLinksApi(session)..permissionStatus = 401;
    final service = TraccarService()..apiHelper = api;
    await expectLater(
      service.getDevicesPerUser(userIds: [1]),
      throwsA(isA<ClientDevicesException>().having((e) => e.statusCode, 'status', 401)),
    );
    expect(api.calls.length, 1);
    session.setAdmin(false);
    api.deviceStatus = 403;
    await expectLater(
      service.getDevicesPerUser(userIds: [1]),
      throwsA(isA<ClientDevicesException>().having((e) => e.statusCode, 'status', 403)),
    );
  });
  test('Unexpected JSON is an explicit failure, not an empty list', () async {
    final api = BulkLinksApi(Get.find<UserSessionService>())..devicePayload = {'error': 'unexpected'};
    final service = TraccarService()..apiHelper = api;
    await expectLater(
      service.getDevicesPerUser(userIds: [1]),
      throwsA(isA<ClientDevicesException>().having((e) => e.reason, 'reason', ClientDevicesFailure.invalidResponse)),
    );
  });
  test('Link failures show specific diagnostics without hiding clients', () async {
    for (final item in [
      (const ClientDevicesException(ClientDevicesFailure.request, statusCode: 401), AppCopy.current.clientLinksSessionExpired),
      (const ClientDevicesException(ClientDevicesFailure.request, statusCode: 403), AppCopy.current.clientLinksForbidden),
      (const ClientDevicesException(ClientDevicesFailure.timeout), AppCopy.current.clientLinksTimeout),
      (const ClientDevicesException(ClientDevicesFailure.invalidResponse), AppCopy.current.clientLinksInvalidResponse),
    ]) {
      final service = ClientFixtures();
      final controller = ClientsAdminController(service);
      final request = controller.loadClients();
      await service.linksRequested.future;
      service.links.completeError(item.$1);
      await request;
      expect(controller.clients.list.length, 2);
      expect(controller.error.value, isEmpty);
      expect(controller.devicesError.value, item.$2);
      expect(controller.deviceCountsReady.value, isFalse);
    }
  });
}
