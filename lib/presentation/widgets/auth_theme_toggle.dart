import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/settings_providers.dart';

class AuthThemeToggle extends ConsumerWidget {
  const AuthThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final strings = AppLocalizations.of(context)!;

    return IconButton(
      key: const Key('auth_theme_toggle'),
      tooltip: dark ? strings.lightTheme : strings.darkTheme,
      onPressed: () => ref
          .read(themeProvider.notifier)
          .setThemeMode(dark ? ThemeMode.light : ThemeMode.dark),
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}
