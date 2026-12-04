import 'package:app_tracking/data/lock_command_state.dart';
import 'package:app_tracking/ui/pages/home/widgets/vehicle_lock_action.dart';
import 'package:app_tracking/ui/components/status_chip.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/ui/pages/clients/clients_datails_page.dart';
import 'package:app_tracking/ui/controllers/clients_details_controller.dart';
import 'package:app_tracking/app/services/client_admin_service.dart';
import 'package:app_tracking/app/models/client_model.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:app_tracking/app/services/reverse_geocode_service.dart';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/app/services/vehicle_services.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/i18n/generated/app_localizations.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/core/services/notification_service.dart';
import 'package:app_tracking/core/services/position_event_handler.dart';
import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/notification_state.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/controllers/auth_controller.dart';
import 'package:app_tracking/ui/controllers/home_controller.dart';
import 'package:app_tracking/ui/controllers/vehicles/vehicles_detail_controller.dart';
import 'package:app_tracking/ui/model/positiion_model.dart';
import 'package:app_tracking/ui/models/daily_distance.dart';
import 'package:app_tracking/ui/pages/home/home_page.dart';
import 'package:app_tracking/ui/pages/login/login_page.dart';
import 'package:app_tracking/ui/pages/settings/preferences_page.dart';
import 'package:app_tracking/ui/pages/map/widgets/vehicle_info_card.dart';
import 'package:app_tracking/ui/pages/vehicle/vehicle_details_page.dart';
import 'package:app_tracking/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'support.dart';

class TestTraccar extends TraccarService {
  @override
  Future<List<Map<String, dynamic>>> getDistanceReminders(int deviceId) async => [];
  @override
  Future<List<Map<String, dynamic>>> getUsersByDevice(int deviceId) async => [];
  @override
  Future<List<DailyDistance>> getDistanceByDay({required int deviceId, required DateTime from, required DateTime to}) async => [
    DailyDistance(day: DateTime(2026, 11, 13), km: 34.5),
  ];
}

class RecordingCommands extends TestTraccar {
  final sent = <(int, String)>[];
  @override
  Future<bool> sendCommand(int deviceId, String command) async {
    sent.add((deviceId, command));
    return true;
  }
}

class TestNotificationState extends NotificationState {
  @override
  Future<void> loadNotifications() async {}
}

class TestHomeController extends HomeController {
  TestHomeController(UserSessionService session, VehicleState state, {TraccarService? commands})
    : super(
        traccarService: commands ?? TestTraccar(),
        geocodeService: ReverseGeocodeService(),
        vehicles: state,
        socketService: TraccarWebSocketService(),
        eventHandler: PositionEventHandler(NotificationService()),
        session: session,
      );
  @override
  // ignore: must_call_super
  void onInit() {} // Fleet fixtures instead of network/platform initialization.
}

class TestClientDetailsController extends ClientsDetailsController {
  TestClientDetailsController(VehicleState state) : super(vehicle: state, clientAdminService: ClientAdminService());
  @override
  // ignore: must_call_super
  void onInit() {
    client = ClientModel(id: 1, name: 'Cliente de demonstração com nome completo', notified: false, expiresAt: DateTime(2026, 12, 13));
    clientName.value = client.name;
    expiresAt.value = client.expiresAt;
    nameController.text = client.name;
    linkedDevicesList.assignAll(vehicle.list);
  }
}

final boundaryKey = GlobalKey();
Widget app(Widget home, {ThemeMode mode = ThemeMode.light, double scale = 1}) => RepaintBoundary(
  key: boundaryKey,
  child: GetMaterialApp(
    debugShowCheckedModeBanner: false,
    locale: AppPreferences.instance.effectiveLocale,
    supportedLocales: AppPreferences.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: home,
  ),
);
Future<void> capture(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('CAPTURE_PREVIEWS')) return;
  await tester.runAsync(() => precacheImage(const AssetImage('assets/branding/symbol-light.png'), boundaryKey.currentContext!));
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary = boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final output = File('build/review/$name.png');
    await output.parent.create(recursive: true);
    await output.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(initializeTestApp);
  late UserSessionService session;
  setUp(() {
    session = Get.put(UserSessionService());
  });
  tearDown(() {
    Get.reset();
  });
  for (final language in ['pt', 'en', 'es']) {
    testWidgets('Login and preferences fit $language, both themes, small screens and large text', (tester) async {
      await AppPreferences.instance.setLocale(Locale(language));
      Get.put<AuthController>(TestAuthController(session));
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final size in [const Size(320, 640), const Size(1080, 800)]) {
          await tester.binding.setSurfaceSize(size);
          await tester.pumpWidget(app(LoginPage(), mode: mode, scale: size.width == 320 ? 2 : 1));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(app(LoginPage()));
      await tester.pumpAndSettle();
      await capture(tester, 'login-$language');
      await tester.tap(find.byTooltip(AppCopy.current.preferences));
      await tester.pumpAndSettle();
      expect(find.text(AppCopy.current.language), findsOneWidget);
      await tester.binding.setSurfaceSize(const Size(320, 640));
      await tester.pumpWidget(app(const PreferencesPage(), scale: 2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.binding.setSurfaceSize(null);
    });
  }
  testWidgets('Device status card and map summary remain readable at 200% text', (tester) async {
    await AppPreferences.instance.setLocale(const Locale('es'));
    await tester.binding.setSurfaceSize(const Size(320, 640));
    const device = DevicePosition(
      id: 1,
      name: 'Veículo de demonstração',
      latitude: -3,
      longitude: -60,
      ignition: true,
      totalDistance: 123456,
      heading: 0,
      status: 'offline',
      gpsValid: false,
    );
    await tester.pumpWidget(
      app(
        Scaffold(
          body: SingleChildScrollView(
            child: VehicleInfoCard(device: device, isTracingRoute: false, hasRoute: false, onTraceRoute: () {}, onClearRoute: () {}),
          ),
        ),
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(AppCopy.current.offline), findsOneWidget);
    expect(find.text(AppCopy.current.lastKnownValue(AppCopy.current.ignitionOnAlt)), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('Fleet distinguishes search results, failure and device state, without eagerly mounting a map', (tester) async {
    await AppPreferences.instance.setLocale(const Locale('pt'));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final state = VehicleState(
      vehicleServices: VehicleServices(geocodeService: ReverseGeocodeService(), session: session),
    );
    state.list.add(
      DeviceModel.fromJson({
        'id': 1,
        'name': 'Frota · 01',
        'status': 'offline',
        'attributes': {'ignition': true, 'motion': false, 'charge': true, 'totalDistance': 123456},
      }),
    );
    Get.put<NotificationState>(TestNotificationState());
    final home = Get.put<HomeController>(TestHomeController(session, state));
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Frota · 01'), findsOneWidget);
    await capture(tester, 'fleet-pt');
    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pumpAndSettle();
    expect(find.text(AppCopy.current.noDevicesFound), findsOneWidget);
    home.clearSearch();
    home.errorMessage.value = 'Test error';
    await tester.pumpAndSettle();
    expect(find.text('Test error'), findsOneWidget);
    expect(find.text('Frota · 01'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    state.clearSession();
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('Vehicle flows separate overview, mileage, targets and admin commands; invalid target stays open', (tester) async {
    await AppPreferences.instance.setLocale(const Locale('pt'));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final state = VehicleState(
      vehicleServices: VehicleServices(geocodeService: ReverseGeocodeService(), session: session),
    );
    final device = DeviceModel.fromJson({
      'id': 1,
      'name': 'Frota · 01',
      'status': 'online',
      'attributes': {'ignition': true, 'motion': false, 'charge': true, 'totalDistance': 123456},
    });
    state.list.add(device);
    Get.put<VehicleDetailsController>(VehicleDetailsController(traccarService: TestTraccar(), device: device, vehicleState: state));
    await tester.pumpWidget(app(VehicleDetailsPage(device: device)));
    await tester.pumpAndSettle();
    expect(find.text(AppCopy.current.trackerSetupBySms), findsNothing);
    session.setAdmin(true);
    await tester.pumpAndSettle();
    expect(find.text(AppCopy.current.trackerSetupBySms), findsOneWidget);
    await capture(tester, 'vehicle-pt');
    await tester.tap(find.text(AppCopy.current.targets));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppCopy.current.newMileageTarget));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '0');
    await tester.tap(find.text(AppCopy.current.save));
    await tester.pumpAndSettle();
    expect(find.text(AppCopy.current.enterATargetGreaterThanZero), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.clearSession();
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('Client detail and vehicle selector fit compact screens with keyboard', (tester) async {
    await AppPreferences.instance.setLocale(const Locale('es'));
    await tester.binding.setSurfaceSize(const Size(320, 640));
    final state = VehicleState(
      vehicleServices: VehicleServices(geocodeService: ReverseGeocodeService(), session: session),
    );
    Get.put<ClientsDetailsController>(TestClientDetailsController(state));
    await tester.pumpWidget(app(const ClientsDatailsPage(), scale: 2));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text(AppCopy.current.addVehicle), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppCopy.current.addVehicle));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sample');
    await tester.pumpAndSettle();
    expect(find.text(AppCopy.current.noVehiclesMatchYourSearch), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.clearSession();
    tester.view.resetViewInsets();
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('Semantic status text maintains WCAG AA contrast in both themes', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(theme.brightness),
          theme: theme,
          home: Builder(
            builder: (context) {
              for (final tone in StatusTone.values) {
                final fg = tone.foreground(context);
                final bg = Color.alphaBlend(tone.background(context), theme.colorScheme.surface);
                final a = fg.computeLuminance();
                final b = bg.computeLuminance();
                final contrast = ((a > b ? a : b) + .05) / ((a < b ? a : b) + .05);
                expect(contrast, greaterThanOrEqualTo(4.5), reason: '$tone / ${theme.brightness}');
              }
              return Scaffold(
                body: StatusChip(label: AppCopy.current.unknownState, icon: Icons.help_outline, tone: StatusTone.neutral),
              );
            },
          ),
        ),
      );
      expect(find.text(AppCopy.current.unknownState), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final block in [true, false]) {
    testWidgets('Unknown lock action sends explicit ${block ? 'block' : 'unblock'} command', (tester) async {
      await AppPreferences.instance.setLocale(const Locale('pt'));
      await tester.binding.setSurfaceSize(const Size(320, 640));
      final state = VehicleState(
        vehicleServices: VehicleServices(session: session, geocodeService: ReverseGeocodeService()),
      );
      final device = DeviceModel.fromJson({'id': 42, 'name': 'Test', 'status': 'unknown', 'attributes': <String, dynamic>{}});
      state.list.add(device);
      final commands = RecordingCommands();
      final home = TestHomeController(session, state, commands: commands);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Center(
              child: VehicleLockAction(device: device, controller: home),
            ),
          ),
          scale: 2,
        ),
      );
      await tester.tap(find.byIcon(Icons.lock_outline));
      await tester.pumpAndSettle();
      expect(find.text(AppCopy.current.blockVehicle), findsOneWidget);
      expect(find.text(AppCopy.current.unblockVehicle), findsOneWidget);
      await tester.ensureVisible(find.text(block ? AppCopy.current.blockVehicle : AppCopy.current.unblockVehicle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(block ? AppCopy.current.blockVehicle : AppCopy.current.unblockVehicle));
      await tester.pumpAndSettle();
      expect(commands.sent, [(42, block ? 'engineStop' : 'engineResume')]);
      expect(device.attributes.lockState.value, isNull);
      expect(state.commandStates[42]!.phase, LockCommandPhase.awaitingTelemetry);
      expect(tester.takeException(), isNull);
      Get.closeAllSnackbars();
      await tester.pumpAndSettle();
      state.clearSession();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.binding.setSurfaceSize(null);
    });
  }
}
