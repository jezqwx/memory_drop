import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/settings_providers.dart';
import '../widgets/adaptive_content.dart';

class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageAsync = ref.watch(languageProvider);
    final currentLanguage = languageAsync.value ?? 'ru';
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.language)),
      body: AdaptiveContent(
        maxWidth: 700,
        child: RadioGroup<String>(
          groupValue: currentLanguage,
          onChanged: (value) {
            if (value != null) {
              ref.read(languageProvider.notifier).setLanguage(value);
            }
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Card(
                child: RadioListTile<String>(
                  title: Text(strings.russian),
                  secondary: Icon(
                    Icons.translate_rounded,
                    color: colors.secondary,
                  ),
                  activeColor: colors.secondary,
                  value: 'ru',
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: RadioListTile<String>(
                  title: Text(strings.english),
                  secondary: Icon(
                    Icons.language_rounded,
                    color: colors.secondary,
                  ),
                  activeColor: colors.secondary,
                  value: 'en',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
