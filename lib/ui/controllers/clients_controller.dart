import 'package:app_tracking/data/client_devices_exception.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
// lib/features/clients/controller/clients_admin_controller.dart
import 'package:app_tracking/app/models/client_model.dart';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/core/services/remainder_messenger_service.dart';
import 'package:app_tracking/data/client_state.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientsAdminController extends GetxController {
  final TraccarService traccarService;
  final messageServiceWhatsApp = ReminderMessageService();
  final ClientState clients = Get.find<ClientState>();
  final vehicleState = Get.find<VehicleState>();

  ClientsAdminController(this.traccarService);

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final isLoadingDevices = false.obs;
  final devicesError = ''.obs;
  final deviceCountsReady = false.obs;
  final RxString search = ''.obs;
  final RxString filter = 'todos'.obs;

  @override
  void onInit() {
    super.onInit();
    loadClients();
  }

  Future<void> loadClients() async {
    if (isLoading.value || isLoadingDevices.value) return;
    isLoading.value = true;
    error.value = '';
    devicesError.value = '';
    deviceCountsReady.value = false;
    try {
      final data = await traccarService.getClients().timeout(const Duration(seconds: 20));
      if (isClosed) return;
      clients.list.assignAll(data.map(ClientModel.fromMap).toList()..sort((a, b) => a.daysToExpire.compareTo(b.daysToExpire)));
    } catch (_) {
      error.value = AppCopy.current.couldNotLoadClients;
      return;
    } finally {
      isLoading.value = false;
    }
    // Client results are usable immediately; link failures belong to their own state.
    await loadDevicesPerUser();
  }

  Future<void> loadDevicesPerUser() async {
    if (isLoadingDevices.value) return;
    isLoadingDevices.value = true;
    devicesError.value = '';
    try {
      final data = await traccarService.getDevicesPerUser(userIds: clients.list.map((client) => client.id));
      if (isClosed) return;
      final grouped = <int, Map<int, DeviceModel>>{};
      final fleet = {for (final device in vehicleState.list) device.id: device};
      for (final item in data) {
        final userId = item['userId'] as int;
        final deviceId = item['deviceId'] as int;
        final device = fleet[deviceId] ?? DeviceModel.fromJson(Map<String, dynamic>.from(item['device']));
        (grouped[userId] ??= {})[deviceId] = device;
      }
      // Replace links atomically: retries must not append duplicates or keep removed links.
      clients.list.assignAll(clients.list.map((client) => client.copyWith(devices: grouped[client.id]?.values.toList() ?? [])).toList());
      deviceCountsReady.value = true;
    } on ClientDevicesException catch (failure) {
      devicesError.value = switch (failure.statusCode) {
        401 => AppCopy.current.clientLinksSessionExpired,
        403 => AppCopy.current.clientLinksForbidden,
        _ => switch (failure.reason) {
          ClientDevicesFailure.timeout => AppCopy.current.clientLinksTimeout,
          ClientDevicesFailure.invalidResponse => AppCopy.current.clientLinksInvalidResponse,
          ClientDevicesFailure.request => '${AppCopy.current.couldNotLoadClientDevices} (HTTP ${failure.statusCode})',
        },
      };
    } catch (_) {
      devicesError.value = AppCopy.current.couldNotLoadClientDevices;
    } finally {
      isLoadingDevices.value = false;
    }
  }

  Future<void> renewContract(ClientModel client) async {
    if (client.expiresAt == null) return;

    final success = await traccarService.renewClientContract(client);

    if (success) {
      loadClients();
      try {
        final message = messageServiceWhatsApp.buildCongratulationMessage(client);
        await sendMessage(client, message);
      } on BillingConfigException catch (e) {
        _showBillingConfigError(e.message);
      }
    }
  }

  Future<void> sendWhatsAppReminder(ClientModel client) async {
    final days = client.daysToExpire;
    late String message;

    try {
      if (days > 0) {
        message = messageServiceWhatsApp.buildMessage(client, ReminderType.before, deviceCount: client.deviceCount);
      } else if (days == 0) {
        message = messageServiceWhatsApp.buildMessage(client, ReminderType.dueToday, deviceCount: client.deviceCount);
      } else {
        message = messageServiceWhatsApp.buildMessage(client, ReminderType.overdue, deviceCount: client.deviceCount);
      }
    } on BillingConfigException catch (e) {
      _showBillingConfigError(e.message);
      return;
    }

    await sendMessage(client, message);
  }

  Future<void> sendMessage(ClientModel client, String message) async {
    final phoneClient = client.phone;
    if (phoneClient == null || phoneClient.trim().isEmpty) {
      Get.snackbar(AppCopy.current.phoneNumberMissing, AppCopy.current.enterTheClientSPhoneNumberBeforeSending);
      return;
    }

    final phone = phoneClient.replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty) {
      Get.snackbar(AppCopy.current.invalidPhoneNumber, AppCopy.current.theClientSPhoneNumberIsInvalid);
      return;
    }

    final encoded = Uri.encodeComponent(message);

    final uri = Uri.parse('https://wa.me/55$phone?text=$encoded');

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar(AppCopy.current.error, AppCopy.current.couldNotOpenWhatsapp);
    } else {
      // markClientAsNotified(client);
    }
  }

  void _showBillingConfigError(String message) {
    Get.defaultDialog(
      title: AppCopy.current.incompleteSettings,
      middleText: AppCopy.current.openBillingSettings(message),
      textCancel: AppCopy.current.notNow,
      textConfirm: 'Configurar',
      onCancel: () => Get.back(),
      onConfirm: () {
        Get.back();
        Get.toNamed(Routes.billingConfig);
      },
    );
  }
}
