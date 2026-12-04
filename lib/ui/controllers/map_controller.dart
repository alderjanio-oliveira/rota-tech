import 'package:app_tracking/data/telemetry_values.dart';
import 'package:app_tracking/core/i18n/command_failure_copy.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'dart:async';
import 'package:app_tracking/app/services/directions_service.dart';
import 'package:app_tracking/core/services/vehicle_motion_egine.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/config/map_tracking_config.dart';
import 'package:app_tracking/ui/model/positiion_model.dart';

class MapCustomController extends GetxController {
  final TraccarService traccarService;
  final TraccarWebSocketService socketService;
  final MapTrackingConfig trackingConfig;
  final VehicleState vehicle;
  final DirectionsService _directionsService = DirectionsService();

  MapCustomController(this.traccarService, this.socketService, this.trackingConfig, this.vehicle);

  // ===============================
  // STATE
  // ===============================

  final devices = <DevicePosition>[].obs;
  final loading = false.obs;
  final loadError = RxnString();
  int _loadGeneration = 0;
  bool _disposed = false;
  Future<void>? _loadFuture;
  Worker? _connectionWorker;
  Worker? _fleetWorker;
  bool _hasConnected = false;

  /// Trilhas por device — lista de TRECHOS (cada trecho é uma sequência
  /// contínua de pontos). Um hiato sem posição real (tela bloqueada, sem
  /// sinal) fecha o trecho atual e abre um novo, em vez de ligar os dois
  /// com uma linha reta cruzando o hiato.
  final trails = <int, List<List<LatLng>>>{}.obs;

  /// Motion engines por device
  final Map<int, VehicleMotionEngine> _motionEngines = {};

  /// Stream subscriptions por device
  final Map<int, StreamSubscription<MotionUpdate>> _motionSubscriptions = {};

  int? _deviceId;
  List<int>? _deviceIds;

  /// Nome exibido no balão de filtro (ex.: nome do cliente), quando o mapa
  /// está restrito aos devices de um usuário específico.
  final RxnString filterLabel = RxnString();

  /// Rota traçada da localização do usuário até o device selecionado. Fica
  /// parada (não recalcula) enquanto o veículo se move — a posição dele já
  /// atualiza sozinha no mapa, não precisa retraçar.
  final Rxn<List<LatLng>> routeToDevice = Rxn<List<LatLng>>();
  final RxBool isTracingRoute = false.obs;
  final RxnString routeError = RxnString();

  /// Callback para mover câmera
  Function(LatLng position)? onPositionUpdated;

  final Map<int, double> _lastHeading = {};

  // ===============================
  // LIFECYCLE
  // ===============================

  @override
  void onClose() {
    _disposed = true;
    ++_loadGeneration;
    onPositionUpdated = null;
    _connectionWorker?.dispose();
    _fleetWorker?.dispose();
    socketService.removeListener(_onSocketData);

    for (var engine in _motionEngines.values) {
      engine.dispose();
    }

    for (var sub in _motionSubscriptions.values) {
      sub.cancel();
    }

    super.onClose();
  }

  // ===============================
  // INIT
  // ===============================

  void init({int? deviceId, List<int>? deviceIds, String? filterLabel}) {
    _deviceId = deviceId;
    _deviceIds = deviceIds;
    this.filterLabel.value = filterLabel;
    _connectionWorker ??= ever<bool>(socketService.connected, (connected) {
      if (!connected) return;
      if (_hasConnected && !_disposed) unawaited(loadDevices());
      _hasConnected = true;
    });
    _hasConnected = socketService.connected.value;
    _fleetWorker ??= ever(vehicle.list, (_) {
      final fleet = {for (final device in vehicle.list) device.id: device};
      for (var i = 0; i < devices.length; i++) {
        final model = fleet[devices[i].id];
        if (model != null && (model.name != devices[i].name || model.status != devices[i].status)) {
          devices[i] = devices[i].copyWith(name: model.name, status: model.status);
        }
      }
    });
    loadDevices();
    _connectSocket();
  }

  /// Volta pra visualização padrão (todos os devices).
  void clearFilter() {
    _deviceId = null;
    _deviceIds = null;
    filterLabel.value = null;
    loadDevices();
  }

  // ===============================
  // LOAD INITIAL POSITIONS
  // ===============================

  Future<void> loadDevices() {
    if (_disposed) return Future.value();
    return _loadFuture ??= _refreshPositions().whenComplete(() => _loadFuture = null);
  }

  Future<void> _refreshPositions() async {
    final generation = ++_loadGeneration;
    if (_disposed) return;
    loading.value = true;
    loadError.value = null;

    try {
      final allPositions = await traccarService.getAllPositions().timeout(const Duration(seconds: 20));
      if (_disposed || generation != _loadGeneration) return;
      final fleet = {for (final device in vehicle.list) device.id: device};
      final previous = {for (final device in devices) device.id: device};
      final parsed = <int, DevicePosition>{};
      for (final raw in allPositions) {
        if (raw is! Map) continue;
        final id = TelemetryValues.id(raw['deviceId']);
        final model = fleet[id];
        final lat = TelemetryValues.number(raw['latitude']);
        final lng = TelemetryValues.number(raw['longitude']);
        if (id == null || model == null || lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) continue;
        final attrs = TelemetryValues.attributes(raw['attributes']);
        final sampledAt = TelemetryValues.date(raw['deviceTime']);
        final old = previous[id];
        if (old?.sampledAt != null && (sampledAt == null || sampledAt.isBefore(old!.sampledAt!))) {
          parsed[id] = old!.copyWith(name: model.name, status: model.status);
          continue;
        }
        parsed[id] = DevicePosition(
          id: id,
          name: model.name,
          status: model.status,
          latitude: lat,
          longitude: lng,
          ignition: TelemetryValues.boolean(attrs['ignition']),
          motion: TelemetryValues.boolean(attrs['motion']),
          gpsValid: TelemetryValues.boolean(raw['valid']),
          positionTime: TelemetryValues.date(raw['fixTime']),
          sampledAt: sampledAt,
          totalDistance: TelemetryValues.number(attrs['totalDistance']) ?? old?.totalDistance ?? 0,
          heading: TelemetryValues.number(raw['course']) ?? 0,
          charge: TelemetryValues.boolean(attrs['charge']),
          blocked: TelemetryValues.boolean(attrs['blocked']),
        );
      }
      for (final old in previous.values) {
        final model = fleet[old.id];
        if (model != null) parsed.putIfAbsent(old.id, () => old.copyWith(name: model.name, status: model.status));
      }
      final list = parsed.values.toList();

      if (_deviceIds != null && _deviceIds!.isNotEmpty) {
        devices.value = list.where((d) => _deviceIds!.contains(d.id)).toList();
      } else if (_deviceId != null) {
        devices.value = list.where((d) => d.id == _deviceId).toList();
      } else {
        devices.value = list;
      }

      final ids = devices.map((device) => device.id).toSet();
      for (final id in _motionEngines.keys.toList()) {
        if (ids.contains(id)) continue;
        _motionSubscriptions.remove(id)?.cancel();
        _motionEngines.remove(id)?.dispose();
        trails.remove(id);
      }
      for (final device in devices) {
        trails.putIfAbsent(device.id, () => [<LatLng>[]]);
        _initializeMotionEngine(device.id);
      }
    } catch (_) {
      if (!_disposed && generation == _loadGeneration) loadError.value = AppCopy.current.couldNotLoadData;
    } finally {
      if (!_disposed && generation == _loadGeneration) loading.value = false;
    }
  }

  // ===============================
  // SOCKET
  // ===============================

  void _connectSocket() {
    socketService.connect(onData: _onSocketData);
  }

  void _onSocketData(Map<String, dynamic> data) {
    if (data['devices'] is List) {
      vehicle.updateDeviceStatuses(data['devices']);
      for (var i = 0; i < devices.length; i++) {
        final current = vehicle.list.firstWhereOrNull((item) => item.id == devices[i].id);
        if (current != null) devices[i] = devices[i].copyWith(status: current.status);
      }
    }
    if (data['positions'] is! List) return;

    for (var pos in data['positions']) {
      if (pos is! Map) continue;
      final deviceId = TelemetryValues.id(pos['deviceId']);
      if (deviceId == null) continue;

      final index = devices.indexWhere((d) => d.id == deviceId);

      if (index == -1) continue;

      // Bateria/bloqueio atualizam sempre, mesmo sem mudança de posição.
      // Reconstrói explícito (não via copyWith) pra aceitar volta a `null`,
      // que copyWith não conseguiria distinguir de "não informado".
      final attrs = TelemetryValues.attributes(pos['attributes']);
      final charge = TelemetryValues.boolean(attrs['charge']);
      final blocked = TelemetryValues.boolean(attrs['blocked']);
      final current = devices[index];
      final sampledAt = DateTime.tryParse(pos['deviceTime']?.toString() ?? '');
      if (sampledAt != null && current.sampledAt != null && sampledAt.isBefore(current.sampledAt!)) continue;
      devices[index] = DevicePosition(
        id: current.id,
        name: current.name,
        latitude: current.latitude,
        longitude: current.longitude,
        ignition: TelemetryValues.boolean(attrs['ignition']),
        motion: TelemetryValues.boolean(attrs['motion']),
        status: vehicle.list.firstWhereOrNull((d) => d.id == deviceId)?.status ?? current.status,
        gpsValid: TelemetryValues.boolean(pos['valid']),
        positionTime: DateTime.tryParse(pos['fixTime']?.toString() ?? ''),
        sampledAt: sampledAt,
        totalDistance: TelemetryValues.number(attrs['totalDistance']) ?? current.totalDistance,
        heading: TelemetryValues.number(pos['course']) ?? current.heading,
        charge: charge,
        blocked: blocked,
      );
      final vehicleIndex = vehicle.list.indexWhere((d) => d.id == deviceId);
      if (vehicleIndex >= 0) {
        vehicle.deviceUpdate(
          vehicleIndex,
          attrs,
          sampledAt: DateTime.tryParse(pos['deviceTime']?.toString() ?? ''),
          positionTime: DateTime.tryParse(pos['fixTime']?.toString() ?? ''),
          gpsValid: TelemetryValues.boolean(pos['valid']),
        );
      }

      final newLat = TelemetryValues.number(pos['latitude']);
      final newLng = TelemetryValues.number(pos['longitude']);
      if (newLat == null || newLng == null || newLat.abs() > 90 || newLng.abs() > 180) continue;

      final heading = TelemetryValues.number(pos['course']) ?? 0;

      _lastHeading[deviceId] = heading;

      final speedKnots = TelemetryValues.number(pos['speed']);
      final speedKmh = speedKnots == null ? null : speedKnots * 1.852;

      // Atualiza engine (NÃO atualiza device direto)
      _motionEngines[deviceId]?.updateRealPosition(newPosition: LatLng(newLat, newLng), heading: heading, speedKmh: speedKmh);
    }
  }

  // ===============================
  // MOTION ENGINE
  // ===============================

  void _initializeMotionEngine(int deviceId) {
    if (_motionSubscriptions.containsKey(deviceId)) return;
    _motionEngines.putIfAbsent(deviceId, () => VehicleMotionEngine());

    _motionSubscriptions[deviceId] = _motionEngines[deviceId]!.stream.listen((update) {
      final index = devices.indexWhere((d) => d.id == deviceId);

      if (index == -1) return;

      final updated = devices[index].copyWith(
        latitude: update.position.latitude,
        longitude: update.position.longitude,
        heading: _lastHeading[deviceId] ?? devices[index].heading,
      );

      devices[index] = updated;

      _updateTrail(deviceId, update.position, newSegment: update.startsNewSegment);

      if (devices.length == 1) {
        onPositionUpdated?.call(update.position);
      }
    });
  }

  // ===============================
  // TRAIL MANAGEMENT
  // ===============================

  void _updateTrail(int deviceId, LatLng point, {required bool newSegment}) {
    if (trackingConfig.isDisabled) return;

    final segments = trails.putIfAbsent(deviceId, () => [<LatLng>[]]);

    if (newSegment || segments.isEmpty) {
      segments.add(<LatLng>[point]);
    } else {
      segments.last.add(point);
    }

    if (!trackingConfig.isInfinite && trackingConfig.usePoints) {
      _trimByPoints(segments);
    }

    trails.refresh();
  }

  /// Remove os pontos mais antigos (do trecho mais antigo) até caber no
  /// limite configurado, descartando trechos que ficarem vazios.
  void _trimByPoints(List<List<LatLng>> segments) {
    var total = segments.fold<int>(0, (sum, s) => sum + s.length);

    while (total > trackingConfig.value && segments.isNotEmpty) {
      final oldest = segments.first;

      if (oldest.isEmpty) {
        segments.removeAt(0);
        continue;
      }

      oldest.removeAt(0);
      total--;

      if (oldest.isEmpty) segments.removeAt(0);
    }
  }

  // ===============================
  // COMANDOS
  // ===============================

  /// Server acceptance never changes the reported physical lock state.
  Future<void> toggleLock(int deviceId, {required bool block}) async {
    if (vehicle.commandStates[deviceId]?.pending == true) return;
    final accepted = await vehicle.sendLockCommand(
      deviceId,
      block,
      () => traccarService.sendCommand(deviceId, block ? 'engineStop' : 'engineResume'),
    );
    if (_disposed) return;
    Get.snackbar(
      AppCopy.current.commands,
      accepted ? AppCopy.current.commandSentAwaitingTelemetry : commandFailureCopy(vehicle.commandErrors[deviceId]),
    );
  }

  // ===============================
  // ROTA ATÉ O DEVICE
  // ===============================

  /// Traça a rota rodoviária da localização atual do usuário até o device.
  /// É uma "foto" única — não recalcula sozinha se o veículo se mover, já
  /// que a posição dele no mapa já atualiza em tempo real por conta própria.
  Future<void> traceRouteTo(DevicePosition device) async {
    routeError.value = null;

    try {
      isTracingRoute.value = true;

      final origin = await _getCurrentPosition();
      if (origin == null) {
        routeError.value = AppCopy.current.couldNotGetYourLocation;
        return;
      }

      final route = await _directionsService.getRoute(
        from: LatLng(origin.latitude, origin.longitude),
        to: LatLng(device.latitude, device.longitude),
      );

      if (route == null) {
        routeError.value = AppCopy.current.couldNotCalculateARouteToTheVehicle;
        return;
      }

      routeToDevice.value = route;
    } catch (e) {
      routeError.value = AppCopy.current.couldNotCalculateARouteToTheVehicle;
    } finally {
      isTracingRoute.value = false;
    }
  }

  void clearRoute() {
    routeToDevice.value = null;
  }

  Future<Position?> _getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high));
  }

  // ===============================
  // PUBLIC API
  // ===============================

  List<List<LatLng>> getTrail(int deviceId) {
    return trails[deviceId] ?? [];
  }

  void clearTrail(int deviceId) {
    trails[deviceId] = [<LatLng>[]];
  }

  void clearAllTrails() {
    for (final deviceId in trails.keys.toList()) {
      trails[deviceId] = [<LatLng>[]];
    }
  }
}
