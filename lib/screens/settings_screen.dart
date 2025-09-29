import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final currentTheme = ref.watch(themeProvider);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.settings),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.language,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            RadioListTile<Locale>(
              title: Text(localizations.english),
              value: const Locale('en'),
              groupValue: currentLocale,
              onChanged: (Locale? value) {
                if (value != null) {
                  ref.read(localeProvider.notifier).setLocale(value);
                }
              },
            ),
            RadioListTile<Locale>(
              title: Text(localizations.chinese),
              value: const Locale('zh', 'CN'),
              groupValue: currentLocale,
              onChanged: (Locale? value) {
                if (value != null) {
                  ref.read(localeProvider.notifier).setLocale(value);
                }
              },
            ),
            RadioListTile<Locale>(
              title: Text(localizations.taiwaneseMandarin),
              value: const Locale('zh', 'TW'),
              groupValue: currentLocale,
              onChanged: (Locale? value) {
                if (value != null) {
                  ref.read(localeProvider.notifier).setLocale(value);
                }
              },
            ),
            const Divider(height: 32),
            Text(
              localizations.appearance,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            RadioListTile<ThemeModeOption>(
              title: Text(localizations.themeSystem),
              value: ThemeModeOption.system,
              groupValue: currentTheme,
              onChanged: (ThemeModeOption? value) {
                if (value != null) {
                  ref.read(themeProvider.notifier).setTheme(value);
                }
              },
            ),
            RadioListTile<ThemeModeOption>(
              title: Text(localizations.themeLight),
              value: ThemeModeOption.light,
              groupValue: currentTheme,
              onChanged: (ThemeModeOption? value) {
                if (value != null) {
                  ref.read(themeProvider.notifier).setTheme(value);
                }
              },
            ),
            RadioListTile<ThemeModeOption>(
              title: Text(localizations.themeDark),
              value: ThemeModeOption.dark,
              groupValue: currentTheme,
              onChanged: (ThemeModeOption? value) {
                if (value != null) {
                  ref.read(themeProvider.notifier).setTheme(value);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
