import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/utils/vehicle_search.dart';
import 'package:app_tracking/data/telemetry_values.dart';
import 'package:app_tracking/core/i18n/command_failure_copy.dart';
import 'package:app_tracking/core/config/storage_keys.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'dart:async';

import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/services/notification_service.dart';
import 'package:app_tracking/core/services/position_event_handler.dart';
import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  final TraccarService traccarService;
  final ReverseGeocodeService geocodeService;
  final VehicleState vehicles;
  final UserSessionService session;

  final TraccarWebSocketService socketService;
  final PositionEventHandler eventHandler;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  /// Alterna entre a lista de devices e o mapa na Home. Persistido em disco
  /// pra continuar no mesmo modo mesmo se o controller for recriado (app
  /// fechado/reaberto).
  final _storage = GetStorage();
  late final RxBool isMapView = (_storage.read<bool>(StorageKeys.homeViewMode) ?? false).obs;

  /// Texto de busca — filtra a lista e, quando casa com um único device,
  /// centraliza o mapa nele.
  final RxString search = ''.obs;
  List<DeviceModel> get filteredVehicles => vehicles.list.where((device) => VehicleSearch.matches(device.name, search.value)).toList();
  final TextEditingController searchController = TextEditingController();

  Future<void>? _refreshFuture;
  Worker? _connectionWorker;
  bool _hasConnected = false;

  HomeController({
    required this.traccarService,
    required this.geocodeService,
    required this.vehicles,
    required this.socketService,
    required this.eventHandler,
    required this.session,
  });

  @override
  void onInit() async {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _hasConnected = socketService.connected.value;
    _connectionWorker = ever<bool>(socketService.connected, (connected) {
      if (!connected) return;
      if (_hasConnected && !isClosed) unawaited(loadDevices());
      _hasConnected = true;
    });
    _connectSocket();
    await _init();
    if (isClosed) return;
    NotificationService.openPendingNavigation();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectionWorker?.dispose();
    socketService.removeListener(_onSocketData);
    searchController.dispose();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      socketService.reconnect();
      unawaited(loadDevices());
      NotificationService.openPendingNavigation();
    }
  }

  void toggleMapView() {
    isMapView.value = !isMapView.value;
    _storage.write(StorageKeys.homeViewMode, isMapView.value);
  }

  void clearSearch() {
    searchController.clear();
    search.value = '';
  }

  void selectSearchSuggestion(String deviceName) {
    searchController.text = deviceName;
    search.value = deviceName;
  }

  // =======================
  // SOCKET
  // =======================

  void _connectSocket() {
    socketService.connect(onData: _onSocketData);
  }

  void _onSocketData(Map<String, dynamic> data) {
    if (data['devices'] is List) vehicles.updateDeviceStatuses(data['devices']);
    final positions = data['positions'];
    if (positions is! List) return;

    for (final pos in positions) {
      if (pos is! Map) continue;
      final deviceId = TelemetryValues.id(pos['deviceId']);
      if (deviceId == null) continue;
      final index = vehicles.list.indexWhere((d) => d.id == deviceId);
      if (index == -1) continue;
      final attrs = TelemetryValues.attributes(pos['attributes']);

      eventHandler.handle(deviceId, attrs, vehicles.list[index]);
      vehicles.deviceUpdate(
        index,
        attrs,
        positionTime: DateTime.tryParse(pos['fixTime']?.toString() ?? ''),
        sampledAt: DateTime.tryParse(pos['deviceTime']?.toString() ?? ''),
        gpsValid: TelemetryValues.boolean(pos['valid']),
      );
      vehicles.list.refresh();
    }
  }

  // =======================
  // INIT
  // =======================

  Future<void> _init() async {
    await loadDevices();
    // _timer = Timer.periodic(Duration(seconds: 30), (_) => refreshStatus());
  }

  // =======================
  // DEVICES
  // =======================

  Future<void> loadDevices() => _refreshFuture ??= _refreshDevices().whenComplete(() => _refreshFuture = null);

  Future<void> _refreshDevices() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await vehicles.loadDevices().timeout(const Duration(seconds: 20));
    } catch (_) {
      if (!isClosed) errorMessage.value = AppCopy.current.couldNotLoadDevices;
      return;
    } finally {
      isLoading.value = false;
    }
    if (isClosed) return;
    try {
      await vehicles.loadPositionsAndAddresses(waitForAddresses: false).timeout(const Duration(seconds: 30));
    } catch (_) {
      // Keep the fleet and map mounted when a positions/address refresh fails.
      if (!isClosed) errorMessage.value = AppCopy.current.couldNotLoadData;
    }
  }

  // =======================
  // COMMANDS
  // =======================

  Future<void> sendCommand(int index, String command) async {
    if (index < 0 || index >= vehicles.list.length) return;
    final device = vehicles.list[index];
    if (vehicles.commandStates[device.id]?.pending == true) return;
    device.loading.value = true;
    final deviceId = device.id;
    try {
      final accepted = await vehicles.sendLockCommand(
        deviceId,
        command == 'engineStop',
        () => traccarService.sendCommand(deviceId, command),
      );
      if (isClosed) return;
      Get.snackbar(
        AppCopy.current.commands,
        accepted ? AppCopy.current.commandSentAwaitingTelemetry : commandFailureCopy(vehicles.commandErrors[deviceId]),
      );
    } catch (_) {
      if (!isClosed) Get.snackbar(AppCopy.current.commands, AppCopy.current.commandNetwork);
    } finally {
      device.loading.value = false;
    }
  }
}
