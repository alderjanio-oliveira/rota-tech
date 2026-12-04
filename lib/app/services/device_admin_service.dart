import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'dart:convert';

import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class DeviceAdminService extends GetxService {
  static UserSessionService get session => Get.find<UserSessionService>();

  final String baseUrl = dotenv.env['BASEURL']!;
  final ApiHelper apiHelper;
  DeviceAdminService({ApiHelper? apiHelper}) : apiHelper = apiHelper ?? ApiHelper(session: Get.find<UserSessionService>());

  /// Cadastra um dispositivo novo no Traccar. [imei] vira o `uniqueId`
  /// (identificador que o rastreador usa pra se conectar) e [phone] é o
  /// número do chip — os dois já são campos nativos do Device, sem precisar
  /// de atributo customizado.
  Future<DeviceCreateResult> createDevice({
    required String name,
    required String imei,
    required String phone,
  }) async {
    final url = Uri.parse('$baseUrl/devices');

    final body = {
      'name': name.trim(),
      'uniqueId': imei.trim(),
      'phone': phone.trim(),
    };

    final response = await http.post(url, headers: _buildHeaders(), body: json.encode(body));

    if (response.statusCode == 200) {
      final created = json.decode(response.body);
      return DeviceCreateResult.success(id: created['id'], name: created['name'], phone: created['phone'] ?? '');
    }

    // Erro genérico do Traccar sempre vem como 400 com o stack trace no
    // corpo — se mencionar "unique" é o índice único de uniqueId (IMEI
    // duplicado), senão é outro problema de validação.
    if (response.statusCode == 400 && response.body.toLowerCase().contains('unique')) {
      return DeviceCreateResult.failure(AppCopy.current.aDeviceWithThisImeiAlreadyExists);
    }

    return DeviceCreateResult.failure(AppCopy.current.couldNotCreateTheDevice);
  }

  Future<DeviceUpdateResult> updateDevice({required int id, required String name, required String imei, required String phone}) async {
    final response = await apiHelper.get('$baseUrl/devices/$id').timeout(const Duration(seconds: 20));
    if (response is! http.Response || response.statusCode != 200) return DeviceUpdateResult.failure(AppCopy.current.couldNotUpdateVehicle);
    final raw = jsonDecode(response.body);
    if (raw is! Map || raw['id'] != id) return DeviceUpdateResult.failure(AppCopy.current.couldNotUpdateVehicle);
    // PUT replaces the entity: retain attributes, groups, calendars and other server fields.
    final body = Map<String, dynamic>.from(raw)..addAll({'name': name.trim(), 'uniqueId': imei.trim(), 'phone': phone.trim()});
    final saved = await apiHelper.putJson(body, '$baseUrl/devices/$id').timeout(const Duration(seconds: 20));
    if (saved.statusCode == 200 || saved.statusCode == 204) {
      final data = saved.body.trim().isEmpty ? body : jsonDecode(saved.body);
      if (data is Map && data['id'] == id) return DeviceUpdateResult.success(DeviceModel.fromJson(Map<String, dynamic>.from(data)));
    }
    if (saved.statusCode == 400 && saved.body.toLowerCase().contains('unique')) {
      return DeviceUpdateResult.failure(AppCopy.current.aDeviceWithThisImeiAlreadyExists);
    }
    return DeviceUpdateResult.failure('${AppCopy.current.couldNotUpdateVehicle} (HTTP ${saved.statusCode})');
  }

  Map<String, String> _buildHeaders() {
    final headers = {'Accept': 'application/json', 'Content-Type': 'application/json'};
    if (session.sessionId.value.isNotEmpty) {
      headers['Cookie'] = 'JSESSIONID=${session.sessionId.value}';
    }
    return headers;
  }
}

class DeviceCreateResult {
  final bool ok;
  final int? id;
  final String? name;
  final String? phone;
  final String? error;

  DeviceCreateResult._({required this.ok, this.id, this.name, this.phone, this.error});

  factory DeviceCreateResult.success({required int id, required String name, required String phone}) {
    return DeviceCreateResult._(ok: true, id: id, name: name, phone: phone);
  }

  factory DeviceCreateResult.failure(String error) => DeviceCreateResult._(ok: false, error: error);
}

class DeviceUpdateResult {
  final DeviceModel? device;
  final String? error;
  bool get ok => device != null;
  const DeviceUpdateResult.success(DeviceModel value) : device = value, error = null;
  const DeviceUpdateResult.failure(String message) : device = null, error = message;
}
