import 'dart:io';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/services/api_helper.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/core/services/auth_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/ui/controllers/auth_controller.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

Future<void> initializeTestApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final font = FontLoader('Roboto')..addFont(rootBundle.load('assets/branding/DejaVuSans.ttf'));
  await font.load();
  final icons = FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
  final directory = await Directory.systemTemp.createTemp('rotatec-tests-');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => directory.path,
  );
  GetStorage('GetStorage', directory.path);
  await GetStorage.init();
  await AppPreferences.instance.initialize(observeSystem: false);
  dotenv.loadFromString(envString: 'BASEURL=https://example.invalid/api\nSOCKET_URL=wss://example.invalid/socket');
  Get.testMode = true;
}

class TestAuthController extends AuthController {
  int attempts = 0;
  TestAuthController(UserSessionService session)
    : super(
        traccarService: TraccarService(),
        authService: AuthService(
          session: session,
          apiHelper: ApiHelper(session: session),
        ),
      );
  @override
  // ignore: must_call_super
  void onInit() {} // No platform jobs in a widget test.
  @override
  Future<bool> login(String email, String password) async {
    attempts++;
    errorMessage.value = 'Test';
    return false;
  }
}
