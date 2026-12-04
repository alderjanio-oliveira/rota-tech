/// Accept common JSON scalar representations without inventing a telemetry value.
abstract final class TelemetryValues {
  static int? id(dynamic value) => value is int ? value : int.tryParse(value?.toString() ?? '');
  static double? number(dynamic value) {
    final result = value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');
    return result != null && result.isFinite ? result : null;
  }

  static bool? boolean(dynamic value) => switch (value) {
    true || 1 || 'true' || '1' => true,
    false || 0 || 'false' || '0' => false,
    _ => null,
  };
  static DateTime? date(dynamic value) => DateTime.tryParse(value?.toString() ?? '');
  static Map<String, dynamic> attributes(dynamic value) => value is Map ? Map<String, dynamic>.from(value) : {};
}
