import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/whatsapp_service.dart';
import 'package:app_tracking/core/services/mileage_target_message_service.dart';
import 'package:app_tracking/ui/components/whatsapp_composer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'support.dart';

void main() {
  setUpAll(initializeTestApp);
  tearDown(() => Get.reset());
  Future<void> mount(WidgetTester tester, WhatsAppService service, String? phone) => tester.pumpWidget(
    GetMaterialApp(
      home: Scaffold(
        body: TextButton(
          onPressed: () => composeWhatsAppMessage(message: 'Meta: *100 km*', phone: phone, service: service),
          child: const Text('Compose'),
        ),
      ),
    ),
  );
  testWidgets('Missing client/phone opens share picker only after confirmation', (tester) async {
    final launches = <Uri>[];
    final service = WhatsAppService(
      launch: (uri) async {
        launches.add(uri);
        return true;
      },
    );
    await mount(tester, service, null);
    await tester.tap(find.text('Compose'));
    await tester.pumpAndSettle();
    expect(find.text(AppCopy.current.confirmWhatsappWithoutRecipient), findsOneWidget);
    expect(launches, isEmpty);
    await tester.tap(find.text(AppCopy.current.cancel));
    await tester.pumpAndSettle();
    expect(launches, isEmpty);
    await tester.tap(find.text('Compose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppCopy.current.confirm));
    await tester.pumpAndSettle();
    expect(launches.single.host, 'wa.me');
    expect(launches.single.path, '/');
    expect(launches.single.queryParameters['text'], 'Meta: *100 km*');
  });
  testWidgets('Valid phone keeps direct conversation without confirmation', (tester) async {
    Uri? opened;
    await mount(
      tester,
      WhatsAppService(
        launch: (uri) async {
          opened = uri;
          return true;
        },
      ),
      '+55 92 99999-9999',
    );
    await tester.tap(find.text('Compose'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(opened!.path, '/5592999999999');
  });
  testWidgets('Invalid phone also requires confirmation and dismissal cancels', (tester) async {
    int launches = 0;
    await mount(
      tester,
      WhatsAppService(
        launch: (_) async {
          launches++;
          return true;
        },
      ),
      '123',
    );
    await tester.tap(find.text('Compose'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();
    expect(launches, 0);
  });
  test('Without a client the target message has a generic greeting', () {
    final message = MileageTargetMessageService.build(
      client: '',
      vehicle: 'Moto',
      reminder: 'Óleo',
      traveledKm: 80,
      targetKm: 100,
      totalKm: 1000,
    );
    expect(message, startsWith('${AppCopy.current.genericWhatsappGreeting}\n'));
    expect(message, contains('Moto'));
    expect(message, contains('*80 km*'));
  });
}
