import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/whatsapp_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Missing recipients require explicit consent before opening the share picker.
Future<void> composeWhatsAppMessage({required String message, String? phone, WhatsAppService? service}) async {
  final whatsapp = service ?? WhatsAppService();
  final hasRecipient = WhatsAppService.phoneNumber(phone ?? '') != null;
  if (!hasRecipient) {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text(AppCopy.current.openOwnWhatsapp),
        content: Text(AppCopy.current.confirmWhatsappWithoutRecipient),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text(AppCopy.current.cancel)),
          FilledButton(onPressed: () => Get.back(result: true), child: Text(AppCopy.current.confirm)),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  try {
    final opened = hasRecipient ? await whatsapp.openMessage(phone: phone!, message: message) : await whatsapp.openShare(message: message);
    if (!opened) Get.snackbar(AppCopy.current.error, AppCopy.current.couldNotOpenWhatsapp);
  } catch (_) {
    Get.snackbar(AppCopy.current.error, AppCopy.current.couldNotOpenWhatsapp);
  }
}
