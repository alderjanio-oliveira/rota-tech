import 'package:app_tracking/data/telemetry_values.dart';
import 'package:get/get.dart';

const _unchanged = Object();

class DeviceModel {
  final int id;
  final String name;
  final String status;
  final DateTime? lastUpdate;
  final DateTime? positionTime;
  final DateTime? telemetryTime;
  final bool? gpsValid;
  final DeviceAttributes attributes;
  final int? lastPositionId;
  final RxBool loading = false.obs;

  /// IMEI (identificador que o rastreador usa pra se conectar no Traccar).
  final String? uniqueId;

  /// Número do chip/SIM instalado no rastreador — usado pra mandar os
  /// comandos de configuração por SMS.
  final String? phone;

  /// Indica se já sabemos a posição/última leitura do device (usado para
  /// trocar o skeleton pelo card real na listagem), independente do device
  /// ter ou não uma posição de fato disponível no servidor.
  final bool positionLoaded;

  DeviceModel({
    required this.id,
    required this.name,
    required this.status,
    this.lastUpdate,
    this.positionTime,
    this.telemetryTime,
    this.gpsValid,
    required this.attributes,
    this.lastPositionId,
    this.uniqueId,
    this.phone,
    this.positionLoaded = false,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'],
      name: json['name'],
      status: json['status'] ?? 'unknown',
      lastUpdate: DateTime.tryParse(json['lastUpdate']?.toString() ?? ''),
      attributes: DeviceAttributes.fromJson(json['attributes'] ?? {}),
      lastPositionId: json['lastPositionId'],
      uniqueId: json['uniqueId'],
      phone: json['phone'],
    );
  }

  DeviceModel copyWith({
    DeviceAttributes? attributes,
    String? name,
    Object? uniqueId = _unchanged,
    Object? phone = _unchanged,
    int? lastPositionId,
    bool? positionLoaded,
    String? status,
    DateTime? lastUpdate,
    Object? positionTime = _unchanged,
    Object? gpsValid = _unchanged,
    DateTime? telemetryTime,
  }) {
    return DeviceModel(
      id: id,
      name: name ?? this.name,
      status: status ?? this.status,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      positionTime: identical(positionTime, _unchanged) ? this.positionTime : positionTime as DateTime?,
      telemetryTime: telemetryTime ?? this.telemetryTime,
      gpsValid: identical(gpsValid, _unchanged) ? this.gpsValid : gpsValid as bool?,
      attributes: attributes ?? this.attributes,
      lastPositionId: lastPositionId ?? this.lastPositionId,
      uniqueId: identical(uniqueId, _unchanged) ? this.uniqueId : uniqueId as String?,
      phone: identical(phone, _unchanged) ? this.phone : phone as String?,
      positionLoaded: positionLoaded ?? this.positionLoaded,
    );
  }

  /// 🚗 Odometro em KM
  double? get odometerKm {
    if (attributes.totalDistance == null) return null;
    return attributes.totalDistance! / 1000;
  }
}

class DeviceAttributes {
  final bool? ignition;
  final bool? motion;
  RxnBool lockState;
  final bool? charge;
  final double? totalDistance;
  final String? address;

  DeviceAttributes({required this.ignition, required this.lockState, this.motion, this.charge, this.totalDistance, this.address});

  factory DeviceAttributes.fromJson(Map<String, dynamic> json) {
    return DeviceAttributes(
      ignition: TelemetryValues.boolean(json['ignition']),
      motion: TelemetryValues.boolean(json['motion']),
      lockState: RxnBool(TelemetryValues.boolean(json['blocked'] ?? json['lockState'])),
      charge: TelemetryValues.boolean(json['charge']),
      totalDistance: json['totalDistance']?.toDouble(),
      address: json['address'],
    );
  }

  DeviceAttributes copyWith({bool? ignition, bool? motion, RxnBool? lockState, bool? charge, double? totalDistance, String? address}) {
    return DeviceAttributes(
      ignition: ignition ?? this.ignition,
      motion: motion ?? this.motion,
      lockState: lockState ?? this.lockState,
      charge: charge ?? this.charge,
      totalDistance: totalDistance ?? this.totalDistance,
      address: address ?? this.address,
    );
  }
}
