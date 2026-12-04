import 'package:app_tracking/data/command_dispatch_exception.dart';
import 'dart:convert';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/data/lock_command_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'support.dart';

class CommandApi extends ApiHelper {
  final requests = <(String, Map<String, dynamic>)>[];
  int createStatus = 200;
  int sendStatus = 202;
  CommandApi(UserSessionService session) : super(session: session);
  @override
  Future<dynamic> postJson(Map<String, dynamic> body, String url) async {
    requests.add((Uri.parse(url).path, body));
    return url.endsWith('/commands/send') ? http.Response('{}', sendStatus) : http.Response(jsonEncode({'id': 99, ...body}), createStatus);
  }
}

void main() {
  setUpAll(initializeTestApp);
  setUp(() => Get.put(UserSessionService()));
  tearDown(() => Get.reset());
  test('Unknown block state permits sending; HTTP 202 remains awaiting telemetry', () async {
    final session = Get.find<UserSessionService>();
    final api = CommandApi(session);
    final service = TraccarService()..apiHelper = api;
    final state = VehicleState(
      vehicleServices: VehicleServices(session: session, geocodeService: ReverseGeocodeService()),
    );
    state.list.add(DeviceModel.fromJson({'id': 42, 'name': 'Test', 'status': 'unknown', 'attributes': <String, dynamic>{}}));
    expect(await state.sendLockCommand(42, true, () => service.sendCommand(42, 'engineStop')), isTrue);
    expect(api.requests.single.$1, '/api/commands/send');
    expect(api.requests.single.$2['type'], 'engineStop');
    expect(api.requests.last.$2['deviceId'], 42);
    expect(state.list.single.attributes.lockState.value, isNull);
    expect(state.commandStates[42]!.phase, LockCommandPhase.awaitingTelemetry);
    state.clearSession();
  });
  test('Immediate and queued commands are accepted; HTTP failures are not', () async {
    final api = CommandApi(Get.find<UserSessionService>());
    final service = TraccarService()..apiHelper = api;
    for (final code in [200, 202, 400, 403, 409, 500]) {
      api.sendStatus = code;
      if (code == 200 || code == 202) {
        expect(await service.sendCommand(42, 'engineResume'), isTrue);
      } else {
        await expectLater(
          service.sendCommand(42, 'engineResume'),
          throwsA(isA<CommandDispatchException>().having((error) => error.statusCode, 'status', code)),
        );
      }
    }
  });
  test('Sending a device command does not require creating a saved command', () async {
    final api = CommandApi(Get.find<UserSessionService>())..createStatus = 403;
    final service = TraccarService()..apiHelper = api;
    expect(await service.sendCommand(42, 'engineStop'), isTrue);
    expect(api.requests.length, 1);
    expect(api.requests.single.$1, '/api/commands/send');
    expect(api.requests.single.$2, {'deviceId': 42, 'type': 'engineStop', 'textChannel': false, 'attributes': <String, dynamic>{}});
  });
}
