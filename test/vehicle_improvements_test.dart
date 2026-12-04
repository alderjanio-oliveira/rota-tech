import 'dart:convert';
import 'package:app_tracking/app/services/device_admin_service.dart';
import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/core/services/mileage_target_message_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/core/services/whatsapp_service.dart';
import 'package:app_tracking/utils/vehicle_search.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'support.dart';

class DeviceApi extends ApiHelper {
  DeviceApi() : super(session: UserSessionService());
  int status = 200;
  Map<String, dynamic>? submitted;
  final original = {
    'id': 7,
    'name': 'Antigo',
    'uniqueId': '123',
    'phone': '92999999999',
    'groupId': 9,
    'disabled': false,
    'attributes': {'speedLimit': 80, 'custom': 'retain'},
  };
  @override
  Future<http.Response> get(url) async => http.Response(jsonEncode(original), 200);
  @override
  Future<http.Response> putJson(Map<String, dynamic> body, String url) async {
    submitted = body;
    return http.Response(status == 200 ? jsonEncode(body) : 'failure', status);
  }
}

void main() {
  setUpAll(initializeTestApp);
  test('Search starts at two characters, matches any part and ignores accents/case', () {
    expect(VehicleSearch.matches('Caminhão Azul', 'nh'), isTrue);
    expect(VehicleSearch.matches('Caminhão Azul', 'CAMINHAO'), isTrue);
    expect(VehicleSearch.matches('Caminhão Azul', 'AZ'), isTrue);
    expect(VehicleSearch.matches('Caminhão Azul', 'verde'), isFalse);
    expect(VehicleSearch.matches('Caminhão Azul', 'x'), isTrue);
    expect(VehicleSearch.matches('Caminhão Azul', ''), isTrue);
    expect(['Azul 1', 'Azul 2', 'Verde'].where((name) => VehicleSearch.matches(name, 'zu')), ['Azul 1', 'Azul 2']);
  });
  test('Vehicle PUT preserves server configuration and supports clearing SIM phone', () async {
    final api = DeviceApi();
    final result = await DeviceAdminService(apiHelper: api).updateDevice(id: 7, name: ' Novo ', imei: ' 456 ', phone: '');
    expect(result.ok, isTrue);
    expect(result.device!.name, 'Novo');
    expect(result.device!.uniqueId, '456');
    expect(result.device!.phone, '');
    expect(api.submitted!['attributes'], api.original['attributes']);
    expect(api.submitted!['groupId'], 9);
    expect(api.submitted!['disabled'], false);
    api.status = 403;
    final rejected = await DeviceAdminService(apiHelper: api).updateDevice(id: 7, name: 'Other', imei: '456', phone: '');
    expect(rejected.ok, isFalse);
    expect(rejected.device, isNull);
  });
  test('Target messages switch to alert exactly at target in all three languages', () async {
    for (final language in ['pt', 'en', 'es']) {
      await AppPreferences.instance.setLocale(Locale(language));
      String build(double traveled) => MileageTargetMessageService.build(
        client: 'Ana',
        vehicle: 'Moto',
        reminder: 'Óleo',
        traveledKm: traveled,
        targetKm: 100,
        totalKm: 1200,
      );
      final progress = build(80);
      expect(progress, contains('📊'));
      expect(progress, contains('*80 km*'));
      expect(progress, contains('*20 km*'));
      expect(build(100), contains('🚨'));
      expect(build(105), contains('*5 km*'));
      expect(build(105), contains('Óleo'));
    }
    await AppPreferences.instance.setLocale(const Locale('pt', 'BR'));
    expect(
      () => MileageTargetMessageService.build(client: '', vehicle: '', reminder: '', traveledKm: 0, targetKm: 0, totalKm: 0),
      throwsArgumentError,
    );
  });
  test('WhatsApp keeps international numbers and the exact formatted message', () async {
    Uri? launched;
    final service = WhatsAppService(
      launch: (uri) async {
        launched = uri;
        return true;
      },
    );
    const message = 'Olá 👋\nMeta: *100 km*';
    expect(await service.openMessage(phone: '(92) 99999-9999', message: message), isTrue);
    expect(launched!.path, '/5592999999999');
    expect(launched!.queryParameters['text'], message);
    expect(WhatsAppService.phoneNumber('+34 612 345 678'), '34612345678');
    expect(WhatsAppService.messageUri(phone: '123', message: message), isNull);
  });
}
