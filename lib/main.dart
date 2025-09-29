import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'screens/countdown_list_screen.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final themeModeOption = ref.watch(themeProvider);

    final lightTheme = ThemeData(
      colorSchemeSeed: Colors.deepPurple,
      useMaterial3: true,
      brightness: Brightness.light,
      textTheme: GoogleFonts.latoTextTheme(ThemeData.light().textTheme),
    );

    final darkTheme = ThemeData(
      colorSchemeSeed: Colors.deepPurple,
      useMaterial3: true,
      brightness: Brightness.dark,
      textTheme: GoogleFonts.latoTextTheme(ThemeData.dark().textTheme),
    );

    ThemeMode _getThemeMode(ThemeModeOption option) {
      switch (option) {
        case ThemeModeOption.light:
          return ThemeMode.light;
        case ThemeModeOption.dark:
          return ThemeMode.dark;
        case ThemeModeOption.system:
        default:
          return ThemeMode.system;
      }
    }

    return MaterialApp(
      title: 'Material 3 Countdown',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _getThemeMode(themeModeOption),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CountdownListScreen(),
    );
  }
}
