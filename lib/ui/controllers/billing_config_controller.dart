import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/local_billing_config_service.dart';
import 'package:app_tracking/ui/model/billing_config_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BillingConfigController extends GetxController {
  final BillingConfigService service;

  BillingConfigController({required this.service});

  bool _stockMessage = true;
  String _initialMessage = '';
  final companyName = ''.obs;
  final pixKey = ''.obs;
  final pixKeyType = PixKeyType.cpf.obs;
  final pricePerDevice = 0.0.obs;
  final dailyInterestPercent = 1.5.obs;
  final toleranceDays = 10.obs;
  final companyNameInput = TextEditingController();
  final pixKeyInput = TextEditingController();
  final priceInput = TextEditingController();
  final interestInput = TextEditingController();
  final toleranceInput = TextEditingController();
  final clientInfoMessageController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final config = service.loadBillingConfig();
    _stockMessage =
        config == null || config.clientInfoMessage.trim().isEmpty || config.clientInfoMessage == BillingConfig.defaultClientInfoMessage;
    if (config != null) {
      companyName.value = config.companyName;
      pixKey.value = config.pixKey;
      pixKeyType.value = config.pixKeyType;
      pricePerDevice.value = config.pricePerDevice;
      dailyInterestPercent.value = config.dailyInterestPercent;
      toleranceDays.value = config.toleranceDays;
      clientInfoMessageController.text = config.localizedClientInfoMessage;
    } else {
      clientInfoMessageController.text = AppCopy.current.defaultWelcome(toleranceDays.value.toString());
    }
    _initialMessage = clientInfoMessageController.text;
    companyNameInput.text = companyName.value;
    pixKeyInput.text = pixKey.value;
    priceInput.text = pricePerDevice.value.toString();
    interestInput.text = dailyInterestPercent.value.toString();
    toleranceInput.text = toleranceDays.value.toString();
  }

  @override
  void onClose() {
    for (final input in [companyNameInput, pixKeyInput, priceInput, interestInput, toleranceInput, clientInfoMessageController]) {
      input.dispose();
    }
    super.onClose();
  }

  bool save() {
    final price = double.tryParse(priceInput.text.replaceAll(',', '.'));
    final interest = double.tryParse(interestInput.text.replaceAll(',', '.'));
    final tolerance = int.tryParse(toleranceInput.text);
    if (companyNameInput.text.trim().isEmpty ||
        pixKeyInput.text.trim().isEmpty ||
        price == null ||
        !price.isFinite ||
        price <= 0 ||
        interest == null ||
        !interest.isFinite ||
        interest < 0 ||
        tolerance == null ||
        tolerance < 0) {
      Get.snackbar(AppCopy.current.attention, AppCopy.current.checkYourEntriesAndTryAgain);
      return false;
    }
    companyName.value = companyNameInput.text.trim();
    pixKey.value = pixKeyInput.text.trim();
    pricePerDevice.value = price;
    dailyInterestPercent.value = interest;
    toleranceDays.value = tolerance;
    service.saveBillingConfig(
      BillingConfig(
        companyName: companyName.value,
        pixKey: pixKey.value,
        pixKeyType: pixKeyType.value,
        pricePerDevice: pricePerDevice.value,
        dailyInterestPercent: dailyInterestPercent.value,
        toleranceDays: toleranceDays.value,
        clientInfoMessage: _stockMessage && clientInfoMessageController.text == _initialMessage
            ? BillingConfig.defaultClientInfoMessage
            : clientInfoMessageController.text,
      ),
    );
    Get.snackbar(AppCopy.current.success, AppCopy.current.settingsSaved);
    return true;
  }

  void resetClientInfoMessage() {
    _stockMessage = true;
    clientInfoMessageController.text = AppCopy.current.defaultWelcome(toleranceDays.value.toString());
    _initialMessage = clientInfoMessageController.text;
    Get.snackbar(AppCopy.current.messageRestored, AppCopy.current.theDefaultMessageHasBeenRestored);
  }
}
