import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/config/map_tracking_config.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/pages/map/widgets/map_controls.dart';
import 'package:app_tracking/ui/pages/map/widgets/vehicle_marker.dart';
import 'package:app_tracking/ui/pages/map/widgets/vehicle_info_card.dart';
import 'package:app_tracking/ui/components/app_state_view.dart';
import 'package:app_tracking/ui/components/device_status.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'dart:async';

import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/ui/controllers/map_controller.dart';
import 'package:app_tracking/ui/model/positiion_model.dart';
import 'package:app_tracking/ui/molecules/modal/modal_generic_molecule.dart';
import 'package:app_tracking/ui/pages/home/widgets/egine_action_modal.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/utils/vehicle_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher_string.dart';

class MapWidget extends StatefulWidget {
  final int? deviceId;
  final TileProvider? tileProvider;

  /// Restringe o mapa a esses devices (ex.: todas as motos de um cliente).
  /// Tem prioridade sobre [deviceId].
  final List<int>? deviceIds;

  /// Rótulo do balão de filtro (ex.: nome do cliente) — só aparece junto
  /// com [deviceIds]. Some com o "x" pra voltar à visualização padrão.
  final String? filterLabel;

  /// Altura fixa (ex.: quando embutido num card/lista). Se nulo, o mapa
  /// preenche o espaço disponível do pai (ex.: dentro de um IndexedStack).
  final double? height;

  /// Texto de busca (ex.: da Home) — quando casa com um único device,
  /// o mapa centraliza e seleciona ele.
  final RxString? searchQuery;

  const MapWidget({super.key, this.deviceId, this.deviceIds, this.filterLabel, this.height, this.searchQuery, this.tileProvider});

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  late final controller = MapCustomController(
    Get.find<TraccarService>(),
    Get.find<TraccarWebSocketService>(),
    MapTrackingConfig(mode: TrailMode.byPoints, value: 2000),
    Get.find<VehicleState>(),
  );
  final MapController mapController = MapController();

  bool _initialCameraSet = false;
  bool _mapReady = false;
  late final void Function(LatLng) _onPositionUpdated;
  bool _followVehicle = true;
  int? _selectedDeviceId;

  StreamSubscription<String>? _searchSub;

  @override
  void initState() {
    super.initState();

    controller.init(deviceId: widget.deviceId, deviceIds: widget.deviceIds, filterLabel: widget.filterLabel);

    _onPositionUpdated = (position) {
      if (mounted && _mapReady && _followVehicle && controller.devices.length == 1) {
        mapController.move(position, mapController.camera.zoom);
      }
    };

    controller.onPositionUpdated = _onPositionUpdated;

    if (widget.searchQuery != null) {
      _searchSub = widget.searchQuery!.listen(_focusFromSearch);
    }
  }

  @override
  void dispose() {
    _searchSub?.cancel();
    if (identical(controller.onPositionUpdated, _onPositionUpdated)) controller.onPositionUpdated = null;
    controller.onClose();
    mapController.dispose();
    super.dispose();
  }

  void _focusFromSearch(String query) {
    if (!mounted || !_mapReady) return;
    final q = VehicleSearch.query(query);
    final matches = _visibleDevices.where((device) => device.latitude != 0 || device.longitude != 0).toList();
    setState(() {
      if (!matches.any((device) => device.id == _selectedDeviceId)) _selectedDeviceId = null;
    });
    if (matches.isEmpty) return;
    if (q.isEmpty || matches.length > 1) {
      _setInitialZoom(matches);
      return;
    }

    final device = matches.first;
    controller.clearRoute();
    setState(() => _selectedDeviceId = device.id);
    mapController.move(LatLng(device.latitude, device.longitude), 17);
  }

  List<DevicePosition> get _visibleDevices =>
      controller.devices.where((device) => VehicleSearch.matches(device.name, widget.searchQuery?.value ?? '')).toList();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final stack = Stack(
      children: [
        /// 🗺️ MAPA
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            onPositionChanged: (_, hasGesture) {
              if (hasGesture && _followVehicle) setState(() => _followVehicle = false);
            },
            onMapReady: () {
              _mapReady = true;
              if (widget.searchQuery != null) _focusFromSearch(widget.searchQuery!.value);
            },
            onTap: (_, __) {
              controller.clearRoute();
              setState(() {
                _selectedDeviceId = null;
              });
            },
          ),
          children: [
            /// TILE — Mapbox streets-v12 / dark-v11. Atenção: ordem padrão
            /// {z}/{x}/{y} (diferente da Esri, que usava {z}/{y}/{x}).
            TileLayer(
              tileProvider: widget.tileProvider,
              urlTemplate:
                  'https://api.mapbox.com/styles/v1/mapbox/${isDark ? "dark-v11" : "streets-v12"}/tiles/{z}/{x}/{y}{r}'
                  '?access_token=${dotenv.env['MAP_BOX_TOKEN']}',
              retinaMode: RetinaMode.isHighDensity(context),
              userAgentPackageName: 'com.mobgotech.rotatec',
            ),

            /// TRILHAS — cada trecho (entre hiatos de sinal) é uma Polyline
            /// separada, então um hiato (tela bloqueada, sem sinal) aparece
            /// como uma quebra na trilha, nunca como uma linha reta ligando
            /// o ponto de antes ao de depois.
            Obx(() {
              final polylines = <Polyline>[
                for (final segments in controller.trails.values)
                  for (final segment in segments)
                    if (segment.length > 1)
                      Polyline(
                        points: segment,
                        strokeWidth: 4,
                        color: AppColors.primary.withValues(alpha: 0.85),
                        borderStrokeWidth: 1.5,
                        borderColor: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.6),
                      ),
              ];

              if (polylines.isEmpty) return SizedBox();

              return PolylineLayer(polylines: polylines);
            }),

            /// ROTA até o veículo selecionado — tracejada, cor diferente da
            /// trilha (que é o caminho já percorrido; essa é a pra chegar lá).
            Obx(() {
              final route = controller.routeToDevice.value;
              if (route == null || route.length < 2) return SizedBox();

              return PolylineLayer(
                polylines: [
                  Polyline(
                    points: route,
                    strokeWidth: 5,
                    color: Colors.blueAccent.withValues(alpha: 0.9),
                    pattern: StrokePattern.dashed(segments: [12, 8]),
                    borderStrokeWidth: 1.5,
                    borderColor: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.6),
                  ),
                ],
              );
            }),

            /// MARKERS
            Obx(() {
              final validDevices = _visibleDevices.where((d) => (d.latitude != 0 || d.longitude != 0)).toList();

              if (validDevices.isEmpty) return SizedBox();

              if (!_initialCameraSet) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _mapReady) _setInitialZoom(validDevices);
                });
                _initialCameraSet = true;
              }

              return MarkerLayer(
                markers: validDevices.map((d) {
                  final isSelected = _selectedDeviceId == d.id;

                  return Marker(
                    width: 90,
                    height: 70,
                    point: LatLng(d.latitude, d.longitude),
                    // O ícone é o primeiro item da Column (rótulo do nome vem
                    // depois, abaixo dele) — ancora o ponto geográfico no
                    // topo do widget, senão o flutter_map centraliza o bloco
                    // inteiro (ícone + rótulo) no ponto, e o ícone acaba
                    // desenhado acima da coordenada real / ponta da trilha.
                    alignment: Alignment.bottomCenter,
                    child: GestureDetector(
                      onTap: () {
                        if (_selectedDeviceId != d.id) controller.clearRoute();
                        setState(() {
                          _selectedDeviceId = d.id;
                        });
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.rotate(
                            angle: d.heading * (pi / 180),
                            child: VehicleMarker(status: DeviceStatus.communication(d.status), isSelected: isSelected),
                          ),
                          SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              d.name,
                              style: TextStyle(color: Colors.white, fontSize: 10),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            }),

            /// ATRIBUIÇÃO (obrigatória pelos termos do Mapbox)
            RichAttributionWidget(
              alignment: AttributionAlignment.bottomLeft,
              attributions: [
                TextSourceAttribution('© Mapbox', onTap: () => launchUrlString('https://www.mapbox.com/about/maps/')),
                TextSourceAttribution('© OpenStreetMap', onTap: () => launchUrlString('https://www.openstreetmap.org/copyright')),
              ],
            ),
          ],
        ),

        Obx(() {
          if (controller.loading.value) return const Center(child: CircularProgressIndicator());
          if (controller.loadError.value != null && controller.devices.isEmpty) {
            return AppStateView(
              icon: Icons.cloud_off_outlined,
              title: AppCopy.current.couldNotLoadData,
              actionLabel: AppCopy.current.tryAgain,
              onAction: controller.loadDevices,
            );
          }
          if (_visibleDevices.where((d) => (d.latitude != 0 || d.longitude != 0)).isEmpty) {
            return AppStateView(
              icon: Icons.location_off_outlined,
              title: VehicleSearch.query(widget.searchQuery?.value ?? "").isNotEmpty && _visibleDevices.isEmpty
                  ? AppCopy.current.noDevicesFound
                  : AppCopy.current.noPositionAvailable,
              description: AppCopy.current.waitingForTrackerLocationData,
            );
          }
          return const SizedBox.shrink();
        }),

        Positioned(
          top: 76,
          left: 16,
          right: 16,
          child: Obx(
            () => controller.loadError.value != null && controller.devices.isNotEmpty
                ? MaterialBanner(
                    content: Text(controller.loadError.value!),
                    actions: [TextButton(onPressed: controller.loadDevices, child: Text(AppCopy.current.tryAgain))],
                  )
                : const SizedBox.shrink(),
          ),
        ),

        /// TROCAR VEÍCULO (um por um)
        Positioned(
          top: 16,
          right: 16,
          child: MapControlButton(icon: Icons.swap_horiz, onTap: _selectNextDevice),
        ),

        /// BALÃO DE FILTRO (ex.: "motos do cliente X") — some ao tocar no x.
        Positioned(
          top: 16,
          left: 16,
          right: 76,
          child: Obx(() {
            final label = controller.filterLabel.value;
            if (label == null) return const SizedBox.shrink();

            return MapFilterBadge(label: label, onClear: _clearFilter);
          }),
        ),

        /// CONTROLES + CARD num único bloco — nunca um por trás do outro,
        /// porque crescem juntos na mesma Column em vez de Positioned soltos.
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Obx(() {
            final device = _visibleDevices.firstWhereOrNull((d) => d.id == _selectedDeviceId);

            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .55),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.end,
                      runSpacing: 8,
                      children: [
                        if (device != null) ...[
                          MapControlButton(icon: Icons.visibility, onTap: () => _openDetails(device)),
                          SizedBox(width: 10),
                          MapControlButton(
                            icon: device.blocked == null
                                ? Icons.lock_outline
                                : device.blocked == true
                                ? Icons.lock
                                : Icons.lock_open,
                            onTap: () => _toggleLock(device),
                          ),
                          SizedBox(width: 10),
                        ],
                        MapControlButton(icon: Icons.my_location, onTap: _centerMap),
                        SizedBox(width: 10),
                        MapControlButton(
                          icon: _followVehicle ? Icons.gps_fixed : Icons.gps_not_fixed,
                          onTap: () {
                            setState(() => _followVehicle = !_followVehicle);
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) {
                        final slide = Tween(begin: Offset(0, 1), end: Offset.zero).animate(animation);

                        return SlideTransition(
                          position: slide,
                          child: FadeTransition(opacity: animation, child: child),
                        );
                      },
                      child: device == null
                          ? SizedBox()
                          : GestureDetector(
                              key: ValueKey(device.id),
                              onTap: () => _openDetails(device),
                              child: VehicleInfoCard(
                                device: device,
                                commandState: controller.vehicle.commandStates[device.id],
                                isTracingRoute: controller.isTracingRoute.value,
                                hasRoute: controller.routeToDevice.value != null,
                                onTraceRoute: () => _traceRoute(device),
                                onClearRoute: controller.clearRoute,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );

    if (widget.height != null) {
      return SizedBox(height: widget.height, child: stack);
    }
    return stack;
  }

  void _clearFilter() {
    controller.clearFilter();
    setState(() => _initialCameraSet = false);
  }

  void _centerMap() {
    if (!_mapReady || _visibleDevices.isEmpty) return;

    final d = _visibleDevices.firstWhereOrNull((item) => item.id == _selectedDeviceId) ?? _visibleDevices.first;

    mapController.move(LatLng(d.latitude, d.longitude), 17);
  }

  /// Vai selecionando os veículos um por um (ordem da lista, com wrap-around).
  void _selectNextDevice() {
    final list = _visibleDevices.where((d) => (d.latitude != 0 || d.longitude != 0)).toList();
    if (!_mapReady || list.isEmpty) return;

    final currentIndex = list.indexWhere((d) => d.id == _selectedDeviceId);
    final next = list[(currentIndex + 1) % list.length];

    controller.clearRoute();
    setState(() => _selectedDeviceId = next.id);
    mapController.move(LatLng(next.latitude, next.longitude), 17);
  }

  void _openDetails(DevicePosition device) {
    final vehicle = controller.vehicle.list.firstWhereOrNull((d) => d.id == device.id);
    if (vehicle == null) return;

    Get.toNamed(Routes.vehicleDetails, arguments: vehicle);
  }

  Future<void> _traceRoute(DevicePosition device) async {
    await controller.traceRouteTo(device);

    final error = controller.routeError.value;
    if (error != null) {
      Get.snackbar(AppCopy.current.getDirections, error);
    }
  }

  void _toggleLock(DevicePosition device) {
    if (controller.vehicle.commandStates[device.id]?.pending == true) return;
    final blocked = device.blocked;

    if (blocked == null) {
      EngineActionModal.show(
        context: context,
        onEngineOn: () => controller.toggleLock(device.id, block: false),
        onEngineOff: () => controller.toggleLock(device.id, block: true),
      );
      return;
    }

    GenericModalMolecule.show(
      context: context,
      isDanger: !blocked,
      icon: blocked ? Icons.lock_open : Icons.lock,
      title: blocked ? AppCopy.current.unblockVehicle : AppCopy.current.blockVehicle,
      description: blocked ? AppCopy.current.doYouWantToUnblockThisVehicle : AppCopy.current.blockThisVehicleThisMayStopItRemotely,
      successTextButton: blocked ? AppCopy.current.unblock : AppCopy.current.block,
      secondyTextButton: AppCopy.current.cancel,
      primaryMethod: () => controller.toggleLock(device.id, block: !blocked),
      secondyMethod: () {},
    );
  }

  void _setInitialZoom(List validDevices) {
    if (validDevices.isEmpty) return;

    if (validDevices.length == 1) {
      final d = validDevices.first;
      mapController.move(LatLng(d.latitude, d.longitude), 17);
    } else {
      final points = validDevices.map((d) => LatLng(d.latitude, d.longitude)).toList();

      final bounds = LatLngBounds.fromPoints(points);

      mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)));
    }
  }
}
