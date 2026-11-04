import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/settings_providers.dart';
import '../widgets/settings_page_layout.dart';
import 'language_settings_screen.dart';
import 'theme_settings_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final language =
        ref.watch(languageProvider).value ??
        Localizations.localeOf(context).languageCode;
    final theme = ref.watch(themeProvider).value ?? ThemeMode.system;

    return SettingsPageLayout(
      title: strings.settings,
      children: [
        _SettingsGroup(
          children: [
            _SettingsTile(
              icon: Icons.notifications_rounded,
              iconColor: const Color(0xFF9786EC),
              title: strings.notifications,
              onTap: () => context.push('/notifications'),
            ),
            _SettingsTile(
              icon: Icons.language_rounded,
              iconColor: const Color(0xFF57BFD7),
              title: strings.language,
              value: language == 'en' ? strings.english : strings.russian,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LanguageSettingsScreen(),
                ),
              ),
            ),
            _SettingsTile(
              icon: Icons.dark_mode_outlined,
              iconColor: const Color(0xFFE99B72),
              title: strings.theme,
              value: switch (theme) {
                ThemeMode.light => strings.lightTheme,
                ThemeMode.dark => strings.darkTheme,
                ThemeMode.system => strings.systemTheme,
              },
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ThemeSettingsScreen(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 17),
        _SettingsGroup(
          children: [
            _SettingsTile(
              icon: Icons.info_rounded,
              iconColor: const Color(0xFF9EA4BF),
              title: strings.aboutApp,
              onTap: () => context.push('/about'),
            ),
            _SettingsTile(
              icon: Icons.help_rounded,
              iconColor: const Color(0xFF9EA4BF),
              title: strings.helpAndSupport,
              onTap: () => context.push('/help'),
            ),
            _SettingsTile(
              icon: Icons.lock_rounded,
              iconColor: const Color(0xFF9EA4BF),
              title: strings.privacy,
              onTap: () => context.push('/privacy'),
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final dark = SettingsColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        color: SettingsColors.card(context),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: SettingsColors.border(context)),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF7075AB).withValues(alpha: 0.07),
                  blurRadius: 17,
                  offset: const Offset(0, 7),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              if (index > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 17,
                  endIndent: 17,
                  color: SettingsColors.border(context),
                ),
              children[index],
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = SettingsColors.muted(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 63),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 125),
                    child: Text(
                      value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(width: 5),
                Icon(Icons.chevron_right_rounded, color: muted, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
