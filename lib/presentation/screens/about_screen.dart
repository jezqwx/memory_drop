import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/settings_info_card.dart';
import '../widgets/settings_page_layout.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SettingsPageLayout(
      title: strings.aboutApp,
      children: [
        Text(
          strings.aboutIntro,
          style: TextStyle(color: SettingsColors.muted(context), height: 1.45),
        ),
        const SizedBox(height: 20),
        SettingsInfoCard(
          icon: Icons.auto_awesome_rounded,
          title: strings.aboutMemoriesTitle,
          description: strings.aboutMemoriesBody,
        ),
        const SizedBox(height: 12),
        SettingsInfoCard(
          icon: Icons.cloud_done_outlined,
          title: strings.aboutSyncTitle,
          description: strings.aboutSyncBody,
          iconColor: const Color(0xFF57BFD7),
        ),
        const SizedBox(height: 12),
        SettingsInfoCard(
          icon: Icons.photo_outlined,
          title: strings.aboutPhotosTitle,
          description: strings.aboutPhotosBody,
          iconColor: const Color(0xFFE99B72),
        ),
      ],
    );
  }
}
