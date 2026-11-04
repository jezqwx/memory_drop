import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/settings_providers.dart';
import '../widgets/settings_page_layout.dart';

class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider).value ?? ThemeMode.system;
    final strings = AppLocalizations.of(context)!;

    Widget option(
      ThemeMode mode,
      IconData icon,
      String title,
      String subtitle,
    ) => _ThemeOptionCard(
      key: Key('theme_option_${mode.name}'),
      mode: mode,
      icon: icon,
      title: title,
      subtitle: subtitle,
      selected: currentTheme == mode,
      onTap: () => ref.read(themeProvider.notifier).setThemeMode(mode),
    );

    return SettingsPageLayout(
      title: strings.appThemeTitle,
      children: [
        option(
          ThemeMode.light,
          Icons.light_mode_outlined,
          strings.lightTheme,
          strings.themeLightSubtitle,
        ),
        const SizedBox(height: 14),
        option(
          ThemeMode.dark,
          Icons.dark_mode_rounded,
          strings.darkTheme,
          strings.themeDarkSubtitle,
        ),
        const SizedBox(height: 14),
        option(
          ThemeMode.system,
          Icons.desktop_windows_outlined,
          strings.systemTheme,
          strings.themeSystemSubtitle,
        ),
      ],
    );
  }
}

class _ThemeOptionCard extends StatelessWidget {
  const _ThemeOptionCard({
    super.key,
    required this.mode,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = SettingsColors.isDark(context);
    final foreground = Theme.of(context).colorScheme.onSurface;
    final muted = SettingsColors.muted(context);
    final selectedFill = dark
        ? const [Color(0xFF29203F), Color(0xFF211C37)]
        : const [Color(0xFFF5F1FF), Color(0xFFFAF8FF)];
    final neutralFill = SettingsColors.card(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        gradient: selected
            ? LinearGradient(
                colors: selectedFill,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(colors: [neutralFill, neutralFill]),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: selected
              ? SettingsColors.accent
              : SettingsColors.border(context),
          width: selected ? 1.6 : 1,
        ),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF7075AB).withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(21),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(21),
          child: SizedBox(
            height: 125,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 18, 14),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 29,
                        color: selected
                            ? SettingsColors.accent
                            : (dark
                                  ? const Color(0xFFC6CBE1)
                                  : const Color(0xFF7462DC)),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: foreground,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              subtitle,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: muted,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 9),
                      _PhonePreview(mode: mode),
                    ],
                  ),
                ),
                if (selected)
                  const Positioned(right: 9, top: 9, child: _SelectedMark()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedMark extends StatelessWidget {
  const _SelectedMark();

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: const BoxDecoration(
      color: SettingsColors.accent,
      shape: BoxShape.circle,
    ),
    child: const Icon(Icons.check_rounded, color: Colors.white, size: 17),
  );
}

class _PhonePreview extends StatelessWidget {
  const _PhonePreview({required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final previewDark = mode == ThemeMode.dark;
    final previewSystem = mode == ThemeMode.system;
    final background = previewDark
        ? const Color(0xFF11172C)
        : const Color(0xFFF6F7FF);
    final surface = previewDark || previewSystem
        ? const Color(0xFF747DAB)
        : const Color(0xFFE3E7F9);
    final accent = previewDark || previewSystem
        ? const Color(0xFF9A73FF)
        : const Color(0xFFFFCB82);

    return Container(
      width: 57,
      height: 92,
      padding: const EdgeInsets.fromLTRB(5, 8, 5, 5),
      decoration: BoxDecoration(
        color: previewSystem ? null : background,
        gradient: previewSystem
            ? const LinearGradient(
                colors: [Color(0xFFF2F3FB), Color(0xFF232B49)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : null,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: previewDark
              ? const Color(0xFF5A5F83)
              : const Color(0xFFD8DDEE),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 15,
              height: 3,
              decoration: BoxDecoration(
                color: previewDark
                    ? const Color(0xFF7380AA)
                    : const Color(0xFF8D96B9),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(height: 7),
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == 0 ? accent : surface,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
