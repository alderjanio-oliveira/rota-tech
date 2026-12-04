import 'package:app_tracking/app/models/client_model.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/local_billing_config_service.dart';
import 'package:app_tracking/ui/model/billing_config_model.dart';

class ReminderMessageService {
  final BillingConfigService billingConfigService = BillingConfigService();
  String buildMessage(ClientModel client, ReminderType type, {required int deviceCount}) {
    final config = _loadValidBillingConfig();
    final devices = deviceCount < 1 ? 1 : deviceCount;
    final total = config.pricePerDevice * devices;
    final dueDate = _formatDate(client.expiresAt);
    final pixType = pixKeyTypeLabel(config.pixKeyType);
    final devicesLine = '${AppCopy.current.vehicleCount(devices)} × ${AppCopy.money(config.pricePerDevice)}';
    final days = client.daysToExpire < 0 ? client.daysToExpire.abs() : 0;
    final updated = total + total * (config.dailyInterestPercent / 100) * days;
    return switch (type) {
      ReminderType.before => AppCopy.current.billingReminder(
        client.name,
        config.companyName,
        dueDate,
        AppCopy.money(total),
        devicesLine,
        pixType,
        config.pixKey,
      ),
      ReminderType.dueToday => AppCopy.current.billingDueToday(
        client.name,
        config.companyName,
        dueDate,
        AppCopy.money(total),
        devicesLine,
        pixType,
        config.pixKey,
      ),
      ReminderType.overdue => AppCopy.current.billingOverdue(
        client.name,
        config.companyName,
        dueDate,
        days.toString(),
        AppCopy.money(total),
        devicesLine,
        '${AppCopy.number(config.dailyInterestPercent, 2)}%',
        AppCopy.money(updated),
        pixType,
        config.pixKey,
      ),
    };
  }

  String buildCongratulationMessage(ClientModel client) {
    final config = _loadValidBillingConfig();
    return AppCopy.current.contractRenewed(client.name, config.companyName);
  }

  String buildClientInfoMessage(ClientModel client, {required int deviceCount}) {
    final config = _loadValidBillingConfig();
    final devices = deviceCount < 1 ? 1 : deviceCount;
    return AppCopy.current.financialTerms(
      config.localizedClientInfoMessage,
      devices.toString(),
      AppCopy.money(config.pricePerDevice),
      AppCopy.money(config.pricePerDevice * devices),
      _formatDate(client.expiresAt),
      '${AppCopy.number(config.dailyInterestPercent, 2)}%',
    );
  }

  String buildContractOkMessage(ClientModel client) => AppCopy.current.contractCurrent(client.name, _formatDate(client.expiresAt));
  BillingConfig _loadValidBillingConfig() {
    final config = billingConfigService.loadBillingConfig();
    if (config == null) throw BillingConfigException(AppCopy.current.setUpBillingBeforeSendingMessages);
    if (config.companyName.trim().isEmpty) throw BillingConfigException(AppCopy.current.enterTheCompanyNameInBillingSettings);
    if (config.pixKey.trim().isEmpty) throw BillingConfigException(AppCopy.current.enterThePixKeyInBillingSettings);
    if (!config.pricePerDevice.isFinite || config.pricePerDevice <= 0) {
      throw BillingConfigException(AppCopy.current.setAPricePerVehicleGreaterThanZeroInBillingSettings);
    }
    if (!config.dailyInterestPercent.isFinite || config.dailyInterestPercent < 0) {
      throw BillingConfigException(AppCopy.current.enterAValidDailyInterestRateInBillingSettings);
    }
    return config;
  }

  String _formatDate(DateTime? date) => date == null ? AppCopy.current.noDueDate : AppCopy.date(date);
  String pixKeyTypeLabel(PixKeyType type) => switch (type) {
    PixKeyType.cpf => 'CPF',
    PixKeyType.cnpj => 'CNPJ',
    PixKeyType.email => AppCopy.current.email,
    PixKeyType.phone => AppCopy.current.phone,
    PixKeyType.random => AppCopy.current.randomKey,
  };
}

class BillingConfigException implements Exception {
  final String message;
  BillingConfigException(this.message);
  @override
  String toString() => message;
}
