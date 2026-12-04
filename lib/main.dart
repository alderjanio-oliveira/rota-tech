import 'package:app_tracking/core/config/trip_alert_config.dart';
// lib/main.dart
import 'package:app_tracking/core/bindings/main.binding.dart';
import 'package:app_tracking/core/i18n/generated/app_localizations.dart';
import 'package:app_tracking/core/config/app_identity.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/core/routes/routes.dart';
import 'package:app_tracking/core/services/auth_service.dart';
import 'package:app_tracking/core/services/auth_storage_service.dart';
import 'package:app_tracking/core/services/notification_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/core/services/work_manager_service.dart';
import 'package:app_tracking/ui/pages/login/login_page.dart';
import 'package:app_tracking/ui/pages/splash/splash_page.dart';
import 'package:app_tracking/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:workmanager/workmanager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await GetStorage.init();
  await AppPreferences.instance.initialize();
  await Workmanager().initialize(callbackDispatcher);
  final notificationService = NotificationService();
  await notificationService.init();

  await Workmanager().registerPeriodicTask(
    TripAlertConfig.task, // uniqueName
    TripAlertConfig.task, // taskName
    frequency: Duration(minutes: TripAlertConfig.normalFrequencyMinutes),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );

  Workmanager().registerOneOffTask(TripAlertConfig.manualTask, TripAlertConfig.task);

  final launchDetails = await notificationService.getLaunchDetails();
  await notificationService.requestPermission();

  runApp(MyApp(notificationPayload: launchDetails?.notificationResponse?.payload));
}

class MyApp extends StatefulWidget {
  // final TraccarService traccarService = TraccarService();
  final String? notificationPayload;

  const MyApp({super.key, this.notificationPayload});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final Future<bool> _auth = _checkAuth();
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppPreferences.instance,
    builder: (context, _) => GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: AppPreferences.instance.themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppPreferences.supportedLocales,
      locale: AppPreferences.instance.effectiveLocale,
      title: AppIdentity.name,
      initialBinding: MainBinding(),
      getPages: mainRouters,
      home: FutureBuilder<bool>(
        future: _auth,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const SplashPage();
          return choiseFirstPage(snapshot.data == true);
        },
      ),
    ),
  );

  choiseFirstPage(data) {
    if (data == true) {
      if (widget.notificationPayload != null) return _RouteRedirect(route: Routes.notifications);
      // Precisa passar pelo roteador (não retornar HomePage() direto) pra
      // HomeBinding rodar — senão HomeController nunca
      // são registrados e a Home quebra ao tentar encontrá-los.
      return _RouteRedirect(route: Routes.home);
    } else {
      return LoginPage(notificationPayload: widget.notificationPayload);
    }
  }

  Future<bool> _checkAuth() async {
    if (Get.isRegistered<UserSessionService>()) {
      final sessionId = Get.find<UserSessionService>().sessionId;
      if (sessionId.isNotEmpty) {
        return true;
      }
    }

    // "Lembrar de mim" — tenta logar de verdade (não só preencher o
    // formulário) enquanto a splash ainda está na tela.
    final authStorage = AuthStorageService();
    if (!await authStorage.rememberMe()) return false;

    final email = await authStorage.getEmail();
    final password = await authStorage.getPassword();
    if (email == null || password == null || email.isEmpty || password.isEmpty) return false;

    return Get.find<AuthService>().login(email, password);
  }
}

/// Mostra a splash por um frame e redireciona via rota nomeada — necessário
/// pra o binding da rota rodar (retornar a page direto, sem navegar, pula o
/// binding e quebra qualquer tela que dependa de Get.find).
class _RouteRedirect extends StatelessWidget {
  final String route;

  const _RouteRedirect({required this.route});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.offAllNamed(route);
    });

    return const SplashPage();
  }
}
