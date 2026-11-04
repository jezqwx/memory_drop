import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/settings_page_layout.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final muted = SettingsColors.muted(context);
    return SettingsPageLayout(
      title: strings.helpAndSupport,
      children: [
        Text(
          strings.helpIntro,
          style: TextStyle(color: muted, fontSize: 14, height: 1.45),
        ),
        const SizedBox(height: 19),
        _HelpCard(
          icon: Icons.add_circle_outline_rounded,
          color: const Color(0xFF9378FF),
          title: strings.helpCreateTitle,
          description: strings.helpCreateBody,
        ),
        const SizedBox(height: 12),
        _HelpCard(
          icon: Icons.place_outlined,
          color: const Color(0xFF57BFD7),
          title: strings.helpMapTitle,
          description: strings.helpMapBody,
        ),
        const SizedBox(height: 12),
        _HelpCard(
          icon: Icons.favorite_border_rounded,
          color: const Color(0xFFFF6B97),
          title: strings.helpFavoritesTitle,
          description: strings.helpFavoritesBody,
        ),
        const SizedBox(height: 12),
        _HelpCard(
          icon: Icons.photo_outlined,
          color: const Color(0xFFE99B72),
          title: strings.helpPhotosTitle,
          description: strings.helpPhotosBody,
        ),
        const SizedBox(height: 12),
        _HelpCard(
          icon: Icons.person_outline_rounded,
          color: const Color(0xFF9EA4BF),
          title: strings.helpAccountTitle,
          description: strings.helpAccountBody,
        ),
        const SizedBox(height: 12),
        _HelpCard(
          icon: Icons.wifi_off_rounded,
          color: const Color(0xFF57BFD7),
          title: strings.helpConnectionTitle,
          description: strings.helpConnectionBody,
        ),
        const SizedBox(height: 12),
        _HelpCard(
          icon: Icons.sync_rounded,
          color: const Color(0xFF9378FF),
          title: strings.helpSyncTitle,
          description: strings.helpSyncBody,
        ),
      ],
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final dark = SettingsColors.isDark(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SettingsColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SettingsColors.border(context)),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF7075AB).withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: SettingsColors.muted(context),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
