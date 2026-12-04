import 'package:app_tracking/data/telemetry_values.dart';
import 'package:app_tracking/data/command_dispatch_exception.dart';
import 'package:app_tracking/core/config/command_config.dart';
import 'dart:async';
import 'package:app_tracking/data/lock_command_state.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/ui/model/positiion_model.dart';
import 'package:get/get.dart';

class VehicleState {
  final VehicleServices vehicleServices;
  final RxList<DeviceModel> list = <DeviceModel>[].obs;
  final RxList<DevicePosition> positions = <DevicePosition>[].obs;

  int _sessionVersion = 0;
  final Map<int, Timer> _commandTimers = {};
  final commandErrors = <int, CommandDispatchException>{}.obs;
  final commandStates = <int, LockCommandState>{}.obs;
  Future<bool> sendLockCommand(int id, bool block, Future<bool> Function() send) async {
    if (commandStates[id]?.pending == true) return false;
    commandErrors.remove(id);
    commandStates[id] = LockCommandState(block: block, requestedAt: DateTime.now().toUtc(), phase: LockCommandPhase.sending);
    final requestedAt = commandStates[id]!.requestedAt;
    _commandTimers.remove(id)?.cancel();
    _commandTimers[id] = Timer(CommandConfig.confirmationWindow, () {
      final current = commandStates[id];
      if (current != null && current.requestedAt == requestedAt && current.pending) commandStates[id] = current.accepted(false);
      _commandTimers.remove(id);
    });
    try {
      final accepted = await send();
      final current = commandStates[id];
      if (current != null && current.requestedAt == requestedAt) {
        commandStates[id] = current.accepted(accepted);
        if (!accepted) _commandTimers.remove(id)?.cancel();
      }
      return accepted;
    } catch (error) {
      if (commandStates[id]?.requestedAt == requestedAt) {
        commandErrors[id] = error is CommandDispatchException ? error : const CommandDispatchException(CommandFailure.network);
      }
      final current = commandStates[id];
      if (current != null && current.requestedAt == requestedAt) {
        commandStates[id] = current.accepted(false);
        _commandTimers.remove(id)?.cancel();
      }
      return false;
    }
  }

  void clearSession() {
    ++_sessionVersion;
    for (final timer in _commandTimers.values) {
      timer.cancel();
    }
    _commandTimers.clear();
    commandStates.clear();
    commandErrors.clear();
    list.clear();
    positions.clear();
  }

  VehicleState({
    required this.vehicleServices,
  });

  /// Carrega devices, posição e endereço em sequência. Para telas que
  /// queiram exibir os cards antes (skeleton) chame [loadDevices] e
  /// [loadPositionsAndAddresses] separadamente, como o HomeController faz.
  Future<void> load() async {
    await loadDevices();
    await loadPositionsAndAddresses();
  }

  /// Busca só a lista de devices, para a tela poder exibir os cards
  /// (em skeleton) o quanto antes, sem esperar posição/endereço.
  Future<void> loadDevices() async {
    final version = _sessionVersion;
    final getDevices = await vehicleServices.getDevices();
    if (version != _sessionVersion) return;
    final previous = {for (final device in list) device.id: device};
    final incoming = getDevices.map<DeviceModel>((e) {
      final device = DeviceModel.fromJson(e as Map<String, dynamic>);
      final old = previous[device.id];
      if (old == null) return device;
      return device.copyWith(
        attributes: old.attributes,
        positionLoaded: old.positionLoaded,
        lastPositionId: old.lastPositionId,
        positionTime: old.positionTime,
        telemetryTime: old.telemetryTime,
        gpsValid: old.gpsValid,
      );
    }).toList();
    list.assignAll(incoming);
  }

  /// Preenche posição e endereço depois que os devices já estão na tela.
  /// O endereço é resolvido card a card, atualizando a lista a cada um
  /// pronto, em vez de travar tudo até o último terminar.
  Future<void> loadPositionsAndAddresses({bool waitForAddresses = true}) async {
    final version = _sessionVersion;
    final getPositions = await vehicleServices.getLastPositions();
    if (version != _sessionVersion) return;
    positionsInfo(getPositions);
    final addresses = _loadAddressesProgressively(getPositions);
    if (waitForAddresses) {
      await addresses;
    } else {
      unawaited(addresses.catchError((Object _) {}));
    }
  }

  Future<void> _loadAddressesProgressively(Map<int, dynamic> positions) async {
    final version = _sessionVersion;
    for (final device in List<DeviceModel>.from(list)) {
      final position = positions[device.id];
      if (position == null) continue;
      if (device.attributes.address != null && device.attributes.address!.isNotEmpty) continue;

      final lat = position['latitude'];
      final lon = position['longitude'];
      if (lat == null || lon == null) continue;

      if (version != _sessionVersion) return;
      String? address;
      try {
        address = await vehicleServices.geocodeService.getAddress((lat as num).toDouble(), (lon as num).toDouble());
      } catch (_) {
        continue;
      } // Address lookup is optional, never a failure of vehicle tracking.
      if (version != _sessionVersion) return;
      if (address == null) continue;

      final index = list.indexWhere((d) => d.id == device.id);
      if (index == -1) continue;
      list[index] = list[index].copyWith(attributes: list[index].attributes.copyWith(address: address));
    }
  }

  void deviceUpdate(int index, Map<String, dynamic> attrs, {DateTime? positionTime, DateTime? sampledAt, bool? gpsValid}) {
    final previousTime = list[index].telemetryTime;
    if (sampledAt != null && previousTime != null && sampledAt.isBefore(previousTime)) return;
    final command = commandStates[list[index].id];
    if (command != null) {
      commandStates[list[index].id] = command.observe(blocked: TelemetryValues.boolean(attrs['blocked']), sampledAt: sampledAt);
    }
    if (commandStates[list[index].id]?.phase == LockCommandPhase.confirmed) _commandTimers.remove(list[index].id)?.cancel();
    final device = list[index];

    final updatedAttributes = DeviceAttributes(
      ignition: TelemetryValues.boolean(attrs['ignition']),
      motion: TelemetryValues.boolean(attrs['motion']),
      lockState: RxnBool(TelemetryValues.boolean(attrs['blocked'])),
      charge: TelemetryValues.boolean(attrs['charge']),
      totalDistance: TelemetryValues.number(attrs['totalDistance']) ?? device.attributes.totalDistance,
      address: device.attributes.address,
    );

    list[index] = device.copyWith(attributes: updatedAttributes, positionTime: positionTime, telemetryTime: sampledAt, gpsValid: gpsValid);
  }

  void updateDeviceMetadata(DeviceModel updated) {
    final index = list.indexWhere((device) => device.id == updated.id);
    if (index < 0) return;
    list[index] = list[index].copyWith(name: updated.name, uniqueId: updated.uniqueId, phone: updated.phone);
  }

  void updateDeviceStatuses(List<dynamic> updates) {
    for (final update in updates) {
      if (update is! Map) continue;
      final id = TelemetryValues.id(update['id']);
      final index = list.indexWhere((device) => device.id == id);
      if (index == -1) continue;
      list[index] = list[index].copyWith(
        status: update['status'] is String ? update['status'] as String : null,
        lastUpdate: DateTime.tryParse(update['lastUpdate']?.toString() ?? ''),
      );
    }
  }

  void positionsInfo(positions) {
    for (var i = 0; i < list.length; i++) {
      final device = list[i];
      final position = positions[device.id];
      if (position == null) {
        list[i] = device.copyWith(positionLoaded: true);
        continue;
      }

      final sampledAt = DateTime.tryParse(position['deviceTime']?.toString() ?? '');
      if (sampledAt != null && device.telemetryTime != null && sampledAt.isBefore(device.telemetryTime!)) continue;
      final attrs = TelemetryValues.attributes(position['attributes']);

      var updatedDevice = device.copyWith(
        attributes: DeviceAttributes(
          ignition: TelemetryValues.boolean(attrs['ignition']),
          motion: TelemetryValues.boolean(attrs['motion']),
          lockState: RxnBool(TelemetryValues.boolean(attrs['blocked'])),
          charge: TelemetryValues.boolean(attrs['charge']),
          totalDistance: TelemetryValues.number(attrs['totalDistance']) ?? device.attributes.totalDistance,
          address: device.attributes.address,
        ),
        lastPositionId: position['id'],
        positionTime: DateTime.tryParse(position['fixTime']?.toString() ?? ''),
        telemetryTime: DateTime.tryParse(position['deviceTime']?.toString() ?? ''),
        gpsValid: TelemetryValues.boolean(position['valid']),
        positionLoaded: true,
      );
      list[i] = updatedDevice;
    }
  }
}
