import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/core/i18n/generated/app_localizations.dart';
import 'package:intl/intl.dart';

/// Typed resources also usable by notifications and report generation without UI context.
abstract final class AppCopy {
  static AppLocalizations get current => lookupAppLocalizations(AppPreferences.instance.effectiveLocale);
  static String get localeName => AppPreferences.instance.effectiveLocale.toLanguageTag();
  static String number(num value, [int decimals = 1]) =>
      NumberFormat.decimalPatternDigits(locale: localeName, decimalDigits: decimals).format(value);
  static String money(num value) => NumberFormat.currency(locale: localeName, name: 'BRL', symbol: 'R\$', decimalDigits: 2).format(value);
  static String date(DateTime value) => DateFormat.yMd(localeName).format(value.toLocal());
  static String dateTime(DateTime value) => DateFormat.yMd(localeName).add_Hm().format(value.toLocal());
}
