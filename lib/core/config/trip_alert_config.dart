abstract final class TripAlertConfig {
  static const task = 'trip_alert';
  static const nextTask = 'trip_alert_next';
  static const manualTask = 'trip_manual';
  static const hourlyThresholdKm = 200;
  static const hourlyFrequencyMinutes = 60;
  static const normalFrequencyMinutes = 60 * 24;
}
