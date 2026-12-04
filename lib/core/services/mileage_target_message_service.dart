import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:intl/intl.dart';

abstract final class MileageTargetMessageService {
  static String build({
    required String client,
    required String vehicle,
    required String reminder,
    required double traveledKm,
    required double targetKm,
    required double totalKm,
  }) {
    if (!traveledKm.isFinite || !targetKm.isFinite || !totalKm.isFinite || traveledKm < 0 || targetKm <= 0 || totalKm < 0) {
      throw ArgumentError('Mileage values must be valid');
    }
    final format = NumberFormat.decimalPattern(AppCopy.localeName)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 3;
    String km(double value) => format.format(value);
    String greeting(String message) =>
        client.trim().isEmpty ? message.replaceFirst(RegExp(r'^.*?\n'), '${AppCopy.current.genericWhatsappGreeting}\n') : message;
    if (traveledKm >= targetKm) {
      return greeting(
        AppCopy.current.mileageTargetAlert(
          client,
          vehicle,
          reminder,
          km(traveledKm),
          km(targetKm),
          km(traveledKm - targetKm),
          km(totalKm),
        ),
      );
    }
    return greeting(
      AppCopy.current.mileageTargetProgress(
        client,
        vehicle,
        reminder,
        km(traveledKm),
        km(targetKm),
        km(targetKm - traveledKm),
        km(totalKm),
      ),
    );
  }
}
