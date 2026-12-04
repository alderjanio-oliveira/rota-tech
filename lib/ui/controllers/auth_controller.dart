import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/config/trip_alert_config.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/data/client_state.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
// lib/ui/controllers/auth_controller.dart
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/services/auth_service.dart';
import 'package:app_tracking/core/services/auth_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workmanager/workmanager.dart';

class AuthController extends GetxController {
  final TraccarService traccarService;
  final AuthService authService;

  AuthController({
    required this.traccarService,
    required this.authService,
  });

  final AuthStorageService authStorageService = AuthStorageService();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = RxString('');
  final RxBool isLoggedIn = false.obs;

  final obscurePassword = true.obs;
  final rememberMe = false.obs;

  @override
  void onInit() {
    super.onInit();
    Workmanager().registerOneOffTask(
      TripAlertConfig.task,
      TripAlertConfig.task,
      initialDelay: Duration(seconds: 20), // Aguarda 10 segundos para garantir que o app esteja totalmente inicializado
    );
    _loadRememberedCredentials();
  }

  void _loadRememberedCredentials() async {
    emailController.text = await authStorageService.getEmail() ?? '';
    passwordController.text = await authStorageService.getPassword() ?? '';
    rememberMe.value = await authStorageService.rememberMe();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleRememberMe(bool value) {
    rememberMe.value = value;
  }

  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final success = await authService.login(email, password);

      if (success) {
        isLoggedIn.value = true;
        if (rememberMe.value) {
          await authStorageService.saveCredentials(email: email, password: password);
        } else {
          await authStorageService.clear();
        }
        return true;
      } else {
        errorMessage.value = AppCopy.current.invalidCredentials;
        return false;
      }
    } catch (e) {
      errorMessage.value = AppCopy.current.couldNotCompleteTheOperation;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void logout() {
    if (Get.isRegistered<TraccarWebSocketService>()) Get.find<TraccarWebSocketService>().disconnect();
    authService.logout();
    authStorageService.clear();
    if (Get.isRegistered<VehicleState>()) Get.find<VehicleState>().clearSession();
    if (Get.isRegistered<ClientState>()) Get.find<ClientState>().list.clear();
    isLoggedIn.value = false;
  }
}
