import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/settings_info_card.dart';
import '../widgets/settings_page_layout.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SettingsPageLayout(
      title: strings.privacy,
      children: [
        Text(
          strings.privacyIntro,
          style: TextStyle(color: SettingsColors.muted(context), height: 1.45),
        ),
        const SizedBox(height: 20),
        SettingsInfoCard(
          icon: Icons.person_outline_rounded,
          title: strings.privacyAccountTitle,
          description: strings.privacyAccountBody,
        ),
        const SizedBox(height: 12),
        SettingsInfoCard(
          icon: Icons.lock_outline_rounded,
          title: strings.privacyCloudTitle,
          description: strings.privacyCloudBody,
          iconColor: const Color(0xFF57BFD7),
        ),
        const SizedBox(height: 12),
        SettingsInfoCard(
          icon: Icons.phone_android_rounded,
          title: strings.privacyDeviceTitle,
          description: strings.privacyDeviceBody,
          iconColor: const Color(0xFFE99B72),
        ),
        const SizedBox(height: 12),
        SettingsInfoCard(
          icon: Icons.map_outlined,
          title: strings.privacyMapsTitle,
          description: strings.privacyMapsBody,
          iconColor: const Color(0xFF9EA4BF),
        ),
      ],
    );
  }
}
