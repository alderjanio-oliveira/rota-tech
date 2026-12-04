import 'dart:ui';
import 'package:app_tracking/core/config/storage_keys.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class AppPreferences extends ChangeNotifier with WidgetsBindingObserver {
  static final instance = AppPreferences();
  static const supportedLocales = [Locale('pt', 'BR'), Locale('en', 'US'), Locale('es', 'ES')];
  final GetStorage _storage;
  AppPreferences({GetStorage? storage}) : _storage = storage ?? GetStorage();
  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.system;
  Locale? get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  Locale get effectiveLocale => resolveLocale(_locale ?? PlatformDispatcher.instance.locale);

  static Locale resolveLocale(Locale locale) =>
      supportedLocales.firstWhere((item) => item.languageCode == locale.languageCode, orElse: () => supportedLocales.first);

  Future<void> initialize({bool observeSystem = true}) async {
    await initializeDateFormatting();
    final language = _storage.read<String>(StorageKeys.locale);
    _locale = language == null ? null : resolveLocale(Locale(language));
    final theme = _storage.read<String>(StorageKeys.theme);
    _themeMode = ThemeMode.values.firstWhere((mode) => mode.name == theme, orElse: () => ThemeMode.system);
    Intl.defaultLocale = effectiveLocale.toLanguageTag();
    if (observeSystem) WidgetsBinding.instance.addObserver(this);
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale == null ? null : resolveLocale(locale);
    if (_locale == null) {
      await _storage.remove(StorageKeys.locale);
    } else {
      await _storage.write(StorageKeys.locale, _locale!.languageCode);
    }
    Intl.defaultLocale = effectiveLocale.toLanguageTag();
    if (Get.context != null) await Get.updateLocale(effectiveLocale);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.write(StorageKeys.theme, mode.name);
    if (Get.context != null) Get.changeThemeMode(mode);
    notifyListeners();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (_locale != null) return;
    Intl.defaultLocale = effectiveLocale.toLanguageTag();
    if (Get.context != null) Get.updateLocale(effectiveLocale);
    notifyListeners();
  }
}
