import 'dart:io';
import 'package:app_tracking/data/command_dispatch_exception.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:app_tracking/data/client_devices_exception.dart';
// lib/core/services/traccar/traccar_service.dart
import 'dart:convert';
import 'package:app_tracking/app/models/client_model.dart';
import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/core/services/local_billing_config_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/ui/models/daily_distance.dart';
import 'package:app_tracking/ui/models/daily_km_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TraccarService extends GetxService {
  static TraccarService get to => Get.find();
  static UserSessionService get session => Get.find<UserSessionService>();
  static BillingConfigService get billingConfig => Get.find<BillingConfigService>();

  final String baseUrl = dotenv.env['BASEURL']!;
  final String urlWs = dotenv.env['SOCKET_URL']!;

  TraccarService();
  ApiHelper apiHelper = ApiHelper(session: Get.find<UserSessionService>());

  Future<List<dynamic>> getDevices() async {
    final url = Uri.parse('$baseUrl/devices?userId=${session.userId.value}');
    final response = await http.get(url, headers: _buildHeaders());

    if (response.statusCode == 200) {
      try {
        json.decode(response.body);
      } catch (e) {
        throw Exception('Resposta inesperada ao buscar dispositivos: ${response.body}');
      }
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load devices: ${response.statusCode}');
    }
  }

  Future<Map?> getPositions(int deviceId) async {
    final url = Uri.parse('$baseUrl/positions?deviceId=$deviceId');
    final response = await http.get(url, headers: _buildHeaders());
    if (response.statusCode != 200) return null;
    final data = json.decode(response.body);
    if (data.isEmpty) return null;
    return data[0];
  }

  Future<Map<String, dynamic>?> getLastPosition(int deviceId) async {
    final url = Uri.parse("$baseUrl/reports/last?deviceId=$deviceId");

    final response = await http.get(url, headers: _buildHeaders());

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // data é SEMPRE uma lista
      if (data is List && data.isNotEmpty) {
        return data.first as Map<String, dynamic>;
      }

      return null; // Nenhum registro encontrado
    } else {
      throw Exception("Erro ao buscar última posição (${response.statusCode}): ${response.body}");
    }
  }

  Future<Map<int, Map<String, dynamic>>> getLastPositions() async {
    final response = await http.get(Uri.parse('$baseUrl/positions'), headers: _buildHeaders());

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar posições');
    }

    final List list = json.decode(response.body);

    return {for (var p in list) p['deviceId']: p};
  }

  Future<List<dynamic>> getAllPositions() async {
    final url = Uri.parse('$baseUrl/positions');
    final response = await http.get(url, headers: _buildHeaders());

    if (response.statusCode != 200) throw Exception('Positions HTTP ${response.statusCode}');
    return json.decode(response.body);
  }

  Future<bool> sendCommand(int deviceId, String command) async {
    try {
      // Dispatch the full command directly; do not require permission to create saved templates.
      final response = await apiHelper
          .postJson({
            'deviceId': deviceId,
            'type': command,
            'textChannel': false,
            'attributes': <String, dynamic>{},
          }, '$baseUrl/commands/send')
          .timeout(const Duration(seconds: 15));
      if (response is! http.Response) throw const CommandDispatchException(CommandFailure.rejected);
      if (kDebugMode) debugPrint('[traccar-command] HTTP ${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 202) return true;
      throw CommandDispatchException(switch (response.statusCode) {
        401 => CommandFailure.sessionExpired,
        403 => CommandFailure.forbidden,
        409 => CommandFailure.conflict,
        _ => CommandFailure.rejected,
      }, statusCode: response.statusCode);
    } on TimeoutException {
      throw const CommandDispatchException(CommandFailure.timeout);
    } on SocketException {
      throw const CommandDispatchException(CommandFailure.network);
    } on http.ClientException {
      throw const CommandDispatchException(CommandFailure.network);
    }
  }

  Map<String, String> _buildHeaders() {
    final headers = {'Accept': 'application/json', 'Content-Type': 'application/json'};
    if (session.sessionId.value.isNotEmpty) {
      headers['Cookie'] = 'JSESSIONID=${session.sessionId.value}';
    }
    return headers;
  }

  Future<double?> getDailyDistance({required int deviceId, required DateTime day}) async {
    final from = DateTime(day.year, day.month, day.day).toUtc().toIso8601String();

    final to = DateTime(day.year, day.month, day.day, 23, 59, 59).toUtc().toIso8601String();

    final url = Uri.parse(
      '$baseUrl/reports/summary'
      '?deviceId=$deviceId'
      '&from=$from'
      '&to=$to',
    );

    final response = await http.get(url, headers: _buildHeaders());

    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);

    if (data.isEmpty) return 0;

    final meters = data[0]['distance'] ?? 0;

    /// Converte para km com duas casas (caso deseje)
    return meters / 1000;
  }

  Future<List<DailyKm>> getDistanceByPeriod({required int deviceId, required DateTime from, required DateTime to}) async {
    final uri = Uri.parse(
      '$baseUrl/reports/summary'
      '?deviceId=$deviceId'
      '&from=${from.toUtc().toIso8601String()}'
      '&to=${to.toUtc().toIso8601String()}',
    );

    final response = await http.get(uri, headers: _buildHeaders());

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar relatório');
    }

    final List data = jsonDecode(response.body);

    return data.map((e) {
      return DailyKm(
        date: DateTime.parse(e['date']),
        km: (e['distance'] ?? 0) / 1000, // metros → km
      );
    }).toList();
  }

  Future<List<DailyDistance>> getDistanceByDay({required int deviceId, required DateTime from, required DateTime to}) async {
    final adjustedTo = DateTime(to.year, to.month, to.day, 23, 59, 59, 999);
    final uri = Uri.parse(
      '$baseUrl/reports/route'
      '?deviceId=$deviceId'
      '&from=${from.toUtc().toIso8601String()}'
      '&to=${adjustedTo.toUtc().toIso8601String()}',
    );

    final response = await http.get(uri, headers: _buildHeaders());
    if (response.statusCode != 200) return [];

    final List data = json.decode(response.body);

    final Map<String, List<double>> dailyOdometers = {};

    for (final item in data) {
      final date = DateTime.parse(item['deviceTime']).toLocal();
      final dayKey = DateFormat('yyyy-MM-dd').format(date);

      final odometer = (item['attributes']?['totalDistance'] ?? 0) / 1000.0;

      dailyOdometers.putIfAbsent(dayKey, () => []);
      dailyOdometers[dayKey]!.add(odometer);
    }

    return dailyOdometers.entries.map((e) {
      final values = e.value;
      final km = values.isNotEmpty ? values.last - values.first : 0.0;

      return DailyDistance(day: DateTime.parse(e.key), km: km);
    }).toList()..sort((a, b) => a.day.compareTo(b.day));
  }

  Future<List<Map<String, dynamic>>> getClients() async {
    final url = Uri.parse('$baseUrl/users');

    final response = await http.get(url, headers: _buildHeaders());

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar clientes: ${response.statusCode}');
    }

    final List data = json.decode(response.body);

    /// Retorna SOMENTE clientes (remove admin)
    return data.where((u) => u['administrator'] != true).map<Map<String, dynamic>>((u) {
      final attributes = u['attributes'] ?? {};

      return {
        'id': u['id'],
        'name': u['name'],
        'email': u['email'],
        'phone': u['phone'],
        'contractStart': attributes['contractStart'],
        'expiresAt': attributes['expiresAt'] ?? u['expirationTime'],
        'notified': attributes['notified'] ?? false,
        'legacyToleranceAppliedAt': attributes['legacyToleranceAppliedAt'],
      };
    }).toList();
  }

  /// Admins can fetch the complete user/device relation in one request.
  /// Both permission keys are mandatory, even when zero means all records.
  Future<List<Map<String, dynamic>>> getDevicesPerUser({required Iterable<int> userIds}) async {
    final ids = userIds.toSet();
    if (ids.isEmpty) return [];
    if (session.isAdmin.value) {
      try {
        final permissions = await _clientDevicesGet('$baseUrl/permissions?userId=0&deviceId=0');
        final devices = await _clientDevicesGet('$baseUrl/devices?all=true&excludeAttributes=true');
        final deviceMap = {
          for (final device in devices) _linkId(device['id']): {...device, 'id': _linkId(device['id'])},
        };
        final result = <Map<String, dynamic>>[];
        for (final permission in permissions) {
          final userId = _linkId(permission['userId']);
          final deviceId = _linkId(permission['deviceId']);
          if (userId == null || deviceId == null) throw const ClientDevicesException(ClientDevicesFailure.invalidResponse);
          if (!ids.contains(userId)) continue;
          final device = deviceMap[deviceId];
          if (device == null) throw const ClientDevicesException(ClientDevicesFailure.invalidResponse);
          result.add({'userId': userId, 'deviceId': deviceId, 'device': device});
        }
        return result;
      } on ClientDevicesException catch (error) {
        if (error.statusCode == 401) rethrow;
        // Some deployments do not expose the bulk permission resource.
        // The filtered devices resource also supports manager accounts.
      }
    }
    final list = ids.toList();
    final links = <Map<String, dynamic>>[];
    for (var offset = 0; offset < list.length; offset += 4) {
      final results = await Future.wait(
        list.skip(offset).take(4).map((userId) async {
          final devices = await _clientDevicesGet('$baseUrl/devices?userId=$userId&excludeAttributes=true');
          return devices.map((device) {
            final deviceId = _linkId(device['id']);
            if (deviceId == null) throw const ClientDevicesException(ClientDevicesFailure.invalidResponse);
            return <String, dynamic>{
              'userId': userId,
              'deviceId': deviceId,
              'device': {...device, 'id': deviceId},
            };
          }).toList();
        }),
      );
      links.addAll(results.expand((batch) => batch));
    }
    return links;
  }

  int? _linkId(dynamic value) => value is int ? value : int.tryParse(value?.toString() ?? '');

  Future<List<Map<String, dynamic>>> _clientDevicesGet(String url) async {
    try {
      final response = await apiHelper.get(url).timeout(const Duration(seconds: 20));
      if (kDebugMode && response is http.Response) {
        debugPrint('[client-devices] ${Uri.parse(url).path}: HTTP ${response.statusCode}');
      }
      if (response is! http.Response) throw const ClientDevicesException(ClientDevicesFailure.invalidResponse);
      if (response.statusCode != 200) throw ClientDevicesException(ClientDevicesFailure.request, statusCode: response.statusCode);
      final data = jsonDecode(response.body);
      if (data is! List || data.any((item) => item is! Map)) throw const ClientDevicesException(ClientDevicesFailure.invalidResponse);
      return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } on TimeoutException {
      throw const ClientDevicesException(ClientDevicesFailure.timeout);
    } on FormatException {
      throw const ClientDevicesException(ClientDevicesFailure.invalidResponse);
    }
  }

  Future<bool> renewClientContract(ClientModel client) async {
    final newExpireDate = DateTime(client.expiresAt!.year, client.expiresAt!.month + 1, client.expiresAt!.day);

    final url = Uri.parse('$baseUrl/users/${client.id}');
    final userResponse = await http.get(url, headers: _buildHeaders());
    if (userResponse.statusCode != 200) return false;

    final Map<String, dynamic> userData = json.decode(userResponse.body);
    final attributes = Map<String, dynamic>.from(userData['attributes'] ?? {});
    attributes['expiresAt'] = _formatDateOnly(newExpireDate);
    attributes['notified'] = false;

    // O vencimento (attributes.expiresAt, acima) não leva tolerância — só a
    // data que o Traccar usa pra bloquear de verdade o login.
    final toleranceDays = billingConfig.loadBillingConfig()?.toleranceDays ?? 10;
    final blockDate = DateTime.utc(
      newExpireDate.year,
      newExpireDate.month,
      newExpireDate.day,
      23,
      59,
      59,
    ).add(Duration(days: toleranceDays));
    userData['expirationTime'] = blockDate.toIso8601String();
    userData['attributes'] = attributes;

    final response = await http.put(url, headers: _buildHeaders(), body: json.encode(userData));

    return response.statusCode == 200;
  }

  // ===============================
  // DISTANCE REMINDERS ("Trip A")
  //
  // Esse fork do Traccar tem uma feature própria (tabela tc_distance_reminders
  // + endpoint /api/distancereminders) — NÃO usa mais attributes.trip no
  // device. O vínculo com o device é feito à parte via /api/permissions.
  // ===============================

  Future<List<Map<String, dynamic>>> getDistanceReminders(int deviceId) async {
    final url = Uri.parse('$baseUrl/distancereminders?deviceId=$deviceId');
    final response = await http.get(url, headers: _buildHeaders());
    if (response.statusCode != 200) return [];

    final List data = json.decode(response.body);
    return data.cast<Map<String, dynamic>>();
  }

  /// Cria um novo lembrete de quilometragem e já vincula ao device.
  Future<Map<String, dynamic>?> createDistanceReminder({
    required int deviceId,
    required String name,
    required double thresholdDistance,
    required double startValue,
  }) async {
    final createResponse = await http.post(
      Uri.parse('$baseUrl/distancereminders'),
      headers: _buildHeaders(),
      body: json.encode({
        'name': name,
        'thresholdDistance': thresholdDistance,
        'startValue': startValue,
        'status': 'pending',
        'traveledDistance': 0,
        'attributes': {},
      }),
    );
    if (createResponse.statusCode != 200) {
      throw Exception('Erro ao criar lembrete (${createResponse.statusCode}): ${_shortBody(createResponse.body)}');
    }

    final reminder = Map<String, dynamic>.from(json.decode(createResponse.body));

    final linkResponse = await http.post(
      Uri.parse('$baseUrl/permissions'),
      headers: _buildHeaders(),
      body: json.encode({'deviceId': deviceId, 'distanceReminderId': reminder['id']}),
    );
    // /api/permissions responde 204 (No Content) quando o vínculo é criado.
    if (linkResponse.statusCode != 200 && linkResponse.statusCode != 204) {
      throw Exception('Erro ao vincular lembrete ao veículo (${linkResponse.statusCode}): ${_shortBody(linkResponse.body)}');
    }

    return reminder;
  }

  /// Fecha o lembrete (marca "done", servidor calcula o km rodado final).
  Future<bool> confirmDistanceReminder(int id) async {
    final response = await http.post(Uri.parse('$baseUrl/distancereminders/$id/confirm'), headers: _buildHeaders());
    return response.statusCode == 200;
  }

  Future<bool> cancelDistanceReminder(int id) async {
    final response = await http.post(Uri.parse('$baseUrl/distancereminders/$id/cancel'), headers: _buildHeaders());
    return response.statusCode == 200;
  }

  /// Endpoint "escondido" (query param pouco óbvio) que devolve os usuários
  /// vinculados a um device numa chamada só — exige que o usuário logado
  /// seja manager/admin. Bem mais direto que cruzar /permissions com /users.
  Future<List<Map<String, dynamic>>> getUsersByDevice(int deviceId) async {
    final url = Uri.parse('$baseUrl/users?deviceId=$deviceId');
    final response = await http.get(url, headers: _buildHeaders());
    if (response.statusCode != 200) return [];

    final List data = json.decode(response.body);
    return data.cast<Map<String, dynamic>>();
  }

  String _formatDateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  /// Evita jogar página de erro HTML/JSON gigante direto numa snackbar.
  String _shortBody(String body) {
    final oneLine = body.replaceAll('\n', ' ').trim();
    return oneLine.length > 200 ? '${oneLine.substring(0, 200)}...' : oneLine;
  }
}
