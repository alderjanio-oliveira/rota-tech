import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/config/app_identity.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/app_preferences.dart';
import 'package:app_tracking/ui/branding/brand_mark.dart';
import 'package:app_tracking/ui/components/status_legend.dart';
import 'package:app_tracking/ui/pages/settings/components_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppPreferences.instance,
    builder: (context, _) {
      final preferences = AppPreferences.instance;
      return Scaffold(
        appBar: AppBar(title: Text(AppCopy.current.preferences)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                const BrandMark(),
                const SizedBox(height: AppSpacing.sm),
                Text(AppIdentity.name, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xxl),
                Text(AppCopy.current.language, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      for (final item in <(Locale?, String)>[
                        (null, AppCopy.current.system),
                        (const Locale('pt', 'BR'), 'Português'),
                        (const Locale('en', 'US'), 'English'),
                        (const Locale('es', 'ES'), 'Español'),
                      ])
                        ListTile(
                          title: Text(item.$2),
                          leading: const Icon(Icons.translate),
                          trailing: preferences.locale == item.$1
                              ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                              : null,
                          selected: preferences.locale == item.$1,
                          onTap: () => preferences.setLocale(item.$1),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(AppCopy.current.appearance, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      for (final item in [
                        (ThemeMode.system, AppCopy.current.system, Icons.brightness_auto_outlined),
                        (ThemeMode.light, AppCopy.current.light, Icons.light_mode_outlined),
                        (ThemeMode.dark, AppCopy.current.dark, Icons.dark_mode_outlined),
                      ])
                        ListTile(
                          title: Text(item.$2),
                          leading: Icon(item.$3),
                          selected: preferences.themeMode == item.$1,
                          trailing: preferences.themeMode == item.$1
                              ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                              : null,
                          onTap: () => preferences.setThemeMode(item.$1),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Card(
                  child: ListTile(
                    title: Text(AppCopy.current.statusLegend),
                    leading: const Icon(Icons.palette_outlined),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showStatusLegend(context),
                  ),
                ),
                if (kDebugMode)
                  Card(
                    child: ListTile(
                      title: Text(AppCopy.current.visualComponents),
                      leading: const Icon(Icons.widgets_outlined),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ComponentsPage())),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
