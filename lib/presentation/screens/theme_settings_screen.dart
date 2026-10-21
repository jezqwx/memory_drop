import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/settings_providers.dart';
import '../widgets/adaptive_content.dart';

class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeAsync = ref.watch(themeProvider);
    final currentTheme = themeAsync.value ?? ThemeMode.system;
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.theme)),
      body: AdaptiveContent(
        maxWidth: 700,
        child: RadioGroup<ThemeMode>(
          groupValue: currentTheme,
          onChanged: (value) {
            if (value != null) {
              ref.read(themeProvider.notifier).setThemeMode(value);
            }
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Card(
                child: RadioListTile<ThemeMode>(
                  title: Text(strings.systemTheme),
                  subtitle: Text(strings.themeSystemSubtitle),
                  secondary: Icon(
                    Icons.brightness_auto_outlined,
                    color: colors.secondary,
                  ),
                  activeColor: colors.secondary,
                  value: ThemeMode.system,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: RadioListTile<ThemeMode>(
                  title: Text(strings.lightTheme),
                  secondary: Icon(
                    Icons.light_mode_outlined,
                    color: colors.secondary,
                  ),
                  activeColor: colors.secondary,
                  value: ThemeMode.light,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: RadioListTile<ThemeMode>(
                  title: Text(strings.darkTheme),
                  secondary: Icon(
                    Icons.dark_mode_outlined,
                    color: colors.secondary,
                  ),
                  activeColor: colors.secondary,
                  value: ThemeMode.dark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
