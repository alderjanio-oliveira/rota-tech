import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/app/services/device_admin_service.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class DeviceCreateController extends GetxController {
  final DeviceAdminService deviceAdminService;
  final VehicleState vehicleState;

  DeviceCreateController({required this.deviceAdminService, required this.vehicleState});

  final nameController = TextEditingController();
  final imeiController = TextEditingController();
  final phoneController = TextEditingController();

  final RxBool isSaving = false.obs;

  @override
  void onClose() {
    nameController.dispose();
    imeiController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  Future<void> scanInto(TextEditingController target) async {
    final result = await Get.to<String>(() => _BarcodeScanPage());
    if (result != null && result.isNotEmpty) {
      target.text = result;
    }
  }

  Future<void> save() async {
    if (isSaving.value) return;
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(AppCopy.current.nameRequired, AppCopy.current.enterADeviceName);
      return;
    }
    if (imeiController.text.trim().isEmpty) {
      Get.snackbar(AppCopy.current.imeiRequired, AppCopy.current.enterOrScanTheTrackerSImei);
      return;
    }
    if (phoneController.text.trim().isEmpty) {
      Get.snackbar(AppCopy.current.phoneNumberRequired, AppCopy.current.enterOrScanTheSimPhoneNumber);
      return;
    }

    try {
      isSaving.value = true;
      final result = await deviceAdminService.createDevice(
        name: nameController.text,
        imei: imeiController.text,
        phone: phoneController.text,
      );

      if (!result.ok) {
        Get.snackbar(AppCopy.current.error, result.error ?? AppCopy.current.couldNotCreateTheDevice);
        return;
      }

      // Recarrega a lista pra pegar o device recém-criado (ainda não estava
      // no VehicleState) e já abre os detalhes dele, de onde dá pra mandar
      // os comandos de configuração por SMS.
      await vehicleState.loadDevices();
      final device = vehicleState.list.firstWhereOrNull((d) => d.id == result.id);

      if (device == null) {
        Get.snackbar(AppCopy.current.deviceAdded, AppCopy.current.deviceAddedHint(result.name ?? nameController.text));
        Get.offNamed(Routes.home);
        return;
      }

      Get.offNamed(Routes.vehicleDetails, arguments: device);
    } catch (_) {
      Get.snackbar(AppCopy.current.error, AppCopy.current.couldNotCreateTheDevice);
    } finally {
      isSaving.value = false;
    }
  }
}

/// Tela cheia de leitura de código de barras/QR — volta com o texto lido.
class _BarcodeScanPage extends StatefulWidget {
  const _BarcodeScanPage();

  @override
  State<_BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends State<_BarcodeScanPage> {
  final _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    // A câmera continua analisando frames e dispararia onDetect de novo pro
    // mesmo código enquanto ele estiver no enquadramento — para a câmera já
    // na primeira leitura válida, antes de voltar, em vez de só ignorar
    // detecções repetidas (o que ainda deixava a leitura "correndo" por trás
    // da navegação de volta).
    if (_handled) return;

    final value = capture.barcodes.firstOrNull?.rawValue;
    if (value == null || value.isEmpty) return;

    _handled = true;
    _controller.stop();
    Get.back(result: value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.current.scanCode)),
      body: MobileScanner(controller: _controller, onDetect: _onDetect),
    );
  }
}
