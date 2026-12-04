class DevicePosition {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final bool? ignition;
  final String status;
  final bool? motion;
  final bool? gpsValid;
  final DateTime? positionTime;
  final DateTime? sampledAt;
  final double totalDistance;
  final double heading; // direção do veículo (graus)

  /// true = carregando, false = desconectada, null = sem info.
  final bool? charge;

  /// true = bloqueado, false = desbloqueado, null = sem info.
  final bool? blocked;

  const DevicePosition({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.ignition,
    required this.totalDistance,
    required this.heading,
    this.charge,
    this.status = 'unknown',
    this.motion,
    this.gpsValid,
    this.positionTime,
    this.sampledAt,
    this.blocked,
  });

  DevicePosition copyWith({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    bool? ignition,
    String? status,
    bool? motion,
    bool? gpsValid,
    DateTime? positionTime,
    DateTime? sampledAt,
    double? totalDistance,
    double? heading,
    bool? charge,
    bool? blocked,
  }) {
    return DevicePosition(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      ignition: ignition ?? this.ignition,
      status: status ?? this.status,
      motion: motion ?? this.motion,
      gpsValid: gpsValid ?? this.gpsValid,
      positionTime: positionTime ?? this.positionTime,
      sampledAt: sampledAt ?? this.sampledAt,
      totalDistance: totalDistance ?? this.totalDistance,
      heading: heading ?? this.heading,
      charge: charge ?? this.charge,
      blocked: blocked ?? this.blocked,
    );
  }
}
