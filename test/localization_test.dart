import 'package:app_tracking/app/services/km_report_pdf.dart';
import 'package:app_tracking/ui/models/daily_distance.dart';
import 'dart:convert';
import 'dart:io';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/i18n/generated/app_localizations.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/core/services/local_billing_config_service.dart';
import 'package:app_tracking/core/services/remainder_messenger_service.dart';
import 'package:app_tracking/app/models/client_model.dart';
import 'package:app_tracking/ui/model/billing_config_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support.dart';

void main() {
  setUpAll(initializeTestApp);
  test('Every locale has the same nonempty keys and typed placeholders', () {
    final arbs = [
      'pt',
      'en',
      'es',
    ].map((locale) => jsonDecode(File('lib/core/i18n/arb/app_$locale.arb').readAsStringSync()) as Map<String, dynamic>).toList();
    final keys = arbs.first.keys.where((key) => !key.startsWith('@')).toSet();
    for (final arb in arbs) {
      expect(arb.keys.where((key) => !key.startsWith('@')).toSet(), keys);
      for (final key in keys) {
        expect((arb[key] as String).trim(), isNotEmpty, reason: key);
        expect(arb['@$key'], arbs.first['@$key'], reason: '$key metadata');
      }
    }
  });
  test('Language and appearance survive preference reload; unsupported locale falls back', () async {
    await AppPreferences.instance.setLocale(const Locale('es', 'ES'));
    await AppPreferences.instance.setThemeMode(ThemeMode.dark);
    final restored = AppPreferences();
    await restored.initialize(observeSystem: false);
    expect(restored.locale, const Locale('es', 'ES'));
    expect(restored.themeMode, ThemeMode.dark);
    expect(AppPreferences.resolveLocale(const Locale('fr', 'FR')), const Locale('pt', 'BR'));
    expect(AppPreferences.resolveLocale(const Locale('es', 'MX')), const Locale('es', 'ES'));
    await AppPreferences.instance.setLocale(null);
    final system = AppPreferences();
    await system.initialize(observeSystem: false);
    expect(system.locale, isNull);
  });
  test('Plurals, dates and numbers follow locale while currency remains BRL', () async {
    for (final language in ['pt', 'en', 'es']) {
      await AppPreferences.instance.setLocale(Locale(language));
      final copy = lookupAppLocalizations(Locale(language));
      expect(copy.vehicleCount(1), isNot(copy.vehicleCount(2)));
      expect(copy.daysRemaining(1), isNot(copy.daysRemaining(2)));
      expect(AppCopy.money(1234.56), contains('R\$'));
      expect(AppCopy.date(DateTime(2026, 11, 13)), contains('2026'));
      expect(AppCopy.number(12.5), language == 'en' ? '12.5' : '12,5');
    }
  });
  test('Billing translates stock templates and retains operator-written content', () async {
    final service = BillingConfigService();
    final config = BillingConfig(
      companyName: 'RotaTec',
      pixKey: 'example',
      pixKeyType: PixKeyType.random,
      pricePerDevice: 50,
      dailyInterestPercent: 1.5,
    );
    service.saveBillingConfig(config);
    final client = ClientModel(id: 1, name: 'Ana', expiresAt: DateTime.now().add(const Duration(days: 10)), notified: false);
    for (final language in ['pt', 'en', 'es']) {
      await AppPreferences.instance.setLocale(Locale(language));
      final text = ReminderMessageService().buildMessage(client, ReminderType.before, deviceCount: 2);
      expect(text, contains('Ana'));
      expect(text, contains('100'));
      expect(text, contains('R\$'));
      expect(text, isNot(contains('{name}')));
      expect(config.localizedClientInfoMessage, contains('10'));
      expect(text, contains('*${AppCopy.date(client.expiresAt!)}*'));
      expect(text, contains('*${AppCopy.money(100)}*'));
      expect(text, contains('\n\n'));
      final now = DateTime.now();
      final overdueClient = client.copyWith(expiresAt: DateTime(now.year, now.month, now.day - 3));
      final overdue = ReminderMessageService().buildMessage(overdueClient, ReminderType.overdue, deviceCount: 2);
      expect(overdue, contains('*${AppCopy.money(104.5)}*'));
      expect(overdue, contains('*${AppCopy.date(overdueClient.expiresAt!)}*'));
      expect(overdue, contains(config.pixKey));
      final contract = ReminderMessageService().buildClientInfoMessage(client, deviceCount: 2);
      expect(contract, contains('*${AppCopy.money(100)}*'));
      expect(contract, contains('*${AppCopy.date(client.expiresAt!)}*'));
    }
    final custom = BillingConfig(
      companyName: 'RotaTec',
      pixKey: 'example',
      pixKeyType: PixKeyType.random,
      pricePerDevice: 50,
      clientInfoMessage: 'Texto do operador',
    );
    expect(custom.localizedClientInfoMessage, 'Texto do operador');
  });
  test('Long localized PDF reports paginate and use offline font assets', () async {
    final data = List.generate(
      150,
      (index) => DailyDistance(
        day: DateTime(2026, 1, 1).add(Duration(days: index)),
        km: 12.5 + index,
      ),
    );
    for (final language in ['pt', 'en', 'es']) {
      await AppPreferences.instance.setLocale(Locale(language));
      final bytes = await KmReportPdfService.build(deviceName: 'Demonstração', data: data);
      expect(latin1.decode(bytes.take(5).toList()), '%PDF-');
      final pages = RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length;
      expect(pages, greaterThan(1));
      if (const bool.fromEnvironment('CAPTURE_PREVIEWS')) {
        final file = File('build/review/mileage-report-$language.pdf');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes);
      }
    }
  });
}
