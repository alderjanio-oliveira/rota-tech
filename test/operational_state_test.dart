import 'dart:async';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/lock_command_state.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support.dart';

class DelayedVehicles extends VehicleServices {
  final result = Completer<List<dynamic>>();
  DelayedVehicles() : super(geocodeService: ReverseGeocodeService(), session: UserSessionService());
  @override
  Future<List<dynamic>> getDevices() => result.future;
}

void main() {
  setUpAll(initializeTestApp);
  test('Absent telemetry is unknown, never false ignition or unlocked', () {
    final device = DeviceModel.fromJson({'id': 1, 'name': 'Test', 'status': 'offline', 'attributes': <String, dynamic>{}});
    expect(device.attributes.ignition, isNull);
    expect(device.attributes.motion, isNull);
    expect(device.attributes.lockState.value, isNull);
    expect(device.attributes.charge, isNull);
    expect(DeviceStatus.communication(device.status).tone, StatusTone.danger);
    expect(DeviceStatus.ignition(null).tone, StatusTone.neutral);
    expect(DeviceStatus.motion(false).tone, StatusTone.neutral);
    expect(DeviceStatus.ignition(true, lastKnown: true).tone, StatusTone.neutral);
  });
  test('Only fresh matching telemetry confirms a lock command', () {
    final now = DateTime.utc(2026, 11, 13, 12);
    final pending = LockCommandState(block: true, requestedAt: now, phase: LockCommandPhase.sending).accepted(true);
    expect(pending.phase, LockCommandPhase.awaitingTelemetry);
    expect(pending.observe(blocked: true, sampledAt: now.subtract(const Duration(seconds: 1))).phase, LockCommandPhase.awaitingTelemetry);
    expect(pending.observe(blocked: true, sampledAt: null).phase, LockCommandPhase.awaitingTelemetry);
    expect(pending.observe(blocked: false, sampledAt: now.add(const Duration(seconds: 1))).phase, LockCommandPhase.awaitingTelemetry);
    expect(pending.observe(blocked: true, sampledAt: now.add(const Duration(seconds: 1))).phase, LockCommandPhase.confirmed);
    expect(pending.accepted(false).phase, LockCommandPhase.unconfirmed);
  });
  test('Server acceptance keeps the physical state; duplicate requests are suppressed', () async {
    final state = VehicleState(
      vehicleServices: VehicleServices(geocodeService: ReverseGeocodeService(), session: UserSessionService()),
    );
    state.list.add(
      DeviceModel.fromJson({
        'id': 1,
        'name': 'Test',
        'status': 'online',
        'attributes': {'blocked': false, 'ignition': true},
      }),
    );
    var calls = 0;
    expect(
      await state.sendLockCommand(1, true, () async {
        calls++;
        return true;
      }),
      isTrue,
    );
    expect(state.list.first.attributes.lockState.value, false);
    expect(
      await state.sendLockCommand(1, true, () async {
        calls++;
        return true;
      }),
      isFalse,
    );
    expect(calls, 1);
    final requestedAt = state.commandStates[1]!.requestedAt;
    state.deviceUpdate(0, {'blocked': true}, sampledAt: requestedAt.add(const Duration(seconds: 1)));
    expect(state.commandStates[1]!.phase, LockCommandPhase.confirmed);
    expect(state.list.first.attributes.ignition, isNull);
    state.clearSession();
  });
  test('Failed command cannot create a confirmed physical state', () async {
    final state = VehicleState(
      vehicleServices: VehicleServices(geocodeService: ReverseGeocodeService(), session: UserSessionService()),
    );
    expect(await state.sendLockCommand(1, true, () async => throw Exception('network')), isFalse);
    expect(state.commandStates[1]!.phase, LockCommandPhase.unconfirmed);
    state.clearSession();
  });
  test('Late and incomplete telemetry cannot resurrect newer states', () {
    final state = VehicleState(
      vehicleServices: VehicleServices(geocodeService: ReverseGeocodeService(), session: UserSessionService()),
    );
    state.list.add(DeviceModel.fromJson({'id': 1, 'name': 'Test', 'status': 'online', 'attributes': <String, dynamic>{}}));
    final now = DateTime.utc(2026, 11, 13, 12);
    state.deviceUpdate(0, {'ignition': true, 'blocked': true}, sampledAt: now, positionTime: now, gpsValid: true);
    state.deviceUpdate(
      0,
      {'ignition': false, 'blocked': false},
      sampledAt: now.subtract(const Duration(seconds: 1)),
      positionTime: now.subtract(const Duration(seconds: 1)),
      gpsValid: false,
    );
    expect(state.list.first.attributes.ignition, true);
    expect(state.list.first.gpsValid, true);
    state.positionsInfo({
      1: {
        'deviceTime': now.subtract(const Duration(seconds: 1)).toIso8601String(),
        'attributes': {'ignition': false},
      },
    });
    expect(state.list.first.attributes.ignition, true);
    state.deviceUpdate(0, {}, sampledAt: now.add(const Duration(seconds: 1)));
    expect(state.list.first.attributes.ignition, isNull);
    expect(state.list.first.gpsValid, isNull);
    expect(state.list.first.positionTime, isNull);
    state.clearSession();
  });
  test('A delayed HTTP response cannot turn a timed-out command back into pending', () {
    final command = LockCommandState(block: true, requestedAt: DateTime.utc(2026), phase: LockCommandPhase.awaitingTelemetry);
    expect(command.accepted(false).accepted(true).phase, LockCommandPhase.unconfirmed);
  });
  test('A response from before logout cannot repopulate the next session', () async {
    final service = DelayedVehicles();
    final state = VehicleState(vehicleServices: service);
    final request = state.loadDevices();
    state.clearSession();
    service.result.complete([
      {'id': 1, 'name': 'Old session', 'status': 'online', 'attributes': <String, dynamic>{}},
    ]);
    await request;
    expect(state.list, isEmpty);
  });
}
