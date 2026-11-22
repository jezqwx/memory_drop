import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';

import '../../core/config/gift_capsules_feature.dart';
import '../../domain/entities/memory_drop.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../providers/gift_capsule_providers.dart';
import '../providers/settings_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_error_message.dart';
import 'language_settings_screen.dart';
import 'theme_settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isSigningOut = false;
  String? _error;

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    final strings = AppLocalizations.of(context)!;
    setState(() {
      _isSigningOut = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signOut();
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(strings, error));
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final authState = ref.watch(authStateProvider);
    final dropsState = ref.watch(dropsProvider);
    final language =
        ref.watch(languageProvider).value ??
        Localizations.localeOf(context).languageCode;
    final themeMode = ref.watch(themeProvider).value ?? ThemeMode.system;
    final uid = authState.value?.uid;
    final editedName = uid == null
        ? null
        : ref.watch(profileNameOverrideProvider(uid));
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF070B19) : const Color(0xFFF7F8FF);
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: authState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : AdaptiveContent(
                maxWidth: 680,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                  children: [
                    _ProfileHeader(
                      title: strings.profileTitle,
                      editLabel: strings.editProfile,
                      onEdit: () => context.push('/edit-profile'),
                    ),
                    const SizedBox(height: 8),
                    _ProfileIdentity(
                      email: authState.value?.email,
                      displayName: editedName ?? authState.value?.displayName,
                      photoUrl: authState.value?.photoUrl,
                    ),
                    const SizedBox(height: 21),
                    _ProfileStats(dropsState: dropsState),
                    const SizedBox(height: 19),
                    if (uid != null &&
                        ref.watch(giftCapsulesEnabledProvider)) ...[
                      _MemoryDropIdSection(uid: uid),
                      const SizedBox(height: 19),
                    ],
                    _SettingsGroup(
                      language: language == 'en'
                          ? strings.english
                          : strings.russian,
                      theme: switch (themeMode) {
                        ThemeMode.light => strings.lightTheme,
                        ThemeMode.dark => strings.darkTheme,
                        ThemeMode.system => strings.systemTheme,
                      },
                      signingOut: _isSigningOut,
                      onSettings: () => context.push('/settings'),
                      onLanguage: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LanguageSettingsScreen(),
                        ),
                      ),
                      onTheme: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ThemeSettingsScreen(),
                        ),
                      ),
                      onHelp: () => context.push('/help'),
                      onSignOut: _signOut,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _MemoryDropIdSection extends ConsumerWidget {
  const _MemoryDropIdSection({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final profile = ref.watch(ownPublicProfileProvider(uid));
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.memoryDropId,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            profile.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => Row(
                children: [
                  Expanded(child: Text(strings.noConnection)),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(ownPublicProfileProvider(uid)),
                    child: Text(strings.retryAction),
                  ),
                ],
              ),
              data: (value) => value == null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.idSetupDescription,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('profile_create_memory_drop_id'),
                          onPressed: () =>
                              context.push('/profile/memory-drop-id'),
                          icon: const Icon(Icons.alternate_email_rounded),
                          label: Text(strings.createMemoryDropId),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '@${value.handle}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            IconButton(
                              key: const Key('profile_copy_memory_drop_id'),
                              tooltip: strings.copyId,
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: '@${value.handle}'),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(strings.copiedId)),
                                  );
                                }
                              },
                              icon: const Icon(Icons.copy_rounded),
                            ),
                          ],
                        ),
                        Text(
                          strings.idPublicNotice,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.title,
    required this.editLabel,
    required this.onEdit,
  });

  final String title;
  final String editLabel;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final foreground = Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ),
          IconButton(
            key: const Key('profile_edit_button'),
            tooltip: editLabel,
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, size: 21, color: foreground),
          ),
        ],
      ),
    );
  }
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity({
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String? email;
  final String? displayName;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final localPart = email?.split('@').first.trim();
    final simpleEmailName =
        localPart != null &&
        localPart.isNotEmpty &&
        localPart.length <= 18 &&
        !localPart.contains(RegExp(r'[0-9._-]'));
    final name = displayName?.trim().isNotEmpty == true
        ? displayName!.trim()
        : simpleEmailName
        ? '${localPart[0].toUpperCase()}${localPart.substring(1)}'
        : strings.appName;
    final initial = name.characters.first.toUpperCase();
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF8C78D4), Color(0xFF46426F)],
            ),
            border: Border.all(
              color: dark ? const Color(0xFF333957) : const Color(0xFFE2E3F2),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: photoUrl != null && photoUrl!.isNotEmpty
                ? Image.network(
                    photoUrl!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _AvatarInitial(initial: initial),
                  )
                : _AvatarInitial(initial: initial),
          ),
        ),
        const SizedBox(height: 11),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: foreground,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 13),
        ),
      ],
    );
  }
}

class _AvatarInitial extends StatelessWidget {
  const _AvatarInitial({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) => Text(
    initial,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 31,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.dropsState});

  final AsyncValue<List<MemoryDrop>> dropsState;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final drops = dropsState.value;
    final values = [
      (drops?.length, strings.totalCount),
      (drops?.where((drop) => drop.isFavorite).length, strings.favoritesCount),
      (drops?.where((drop) => !drop.locked).length, strings.filterOpen),
    ];
    return Column(
      children: [
        Row(
          children: [
            for (var index = 0; index < values.length; index++) ...[
              if (index > 0) const SizedBox(width: 9),
              Expanded(
                child: _ProfileStatCard(
                  key: Key(
                    [
                      'profile_stat_total',
                      'profile_stat_favorites',
                      'profile_stat_open',
                    ][index],
                  ),
                  number: values[index].$1,
                  label: values[index].$2,
                ),
              ),
            ],
          ],
        ),
        if (dropsState.hasError) ...[
          const SizedBox(height: 8),
          Text(
            strings.loadError,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    super.key,
    required this.number,
    required this.label,
  });

  final int? number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      height: 83,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF141B30) : Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: dark ? const Color(0xFF242B43) : const Color(0xFFEDEDFC),
        ),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6872AE).withValues(alpha: 0.07),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number?.toString() ?? '–',
            style: TextStyle(
              color: foreground,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.language,
    required this.theme,
    required this.signingOut,
    required this.onSettings,
    required this.onLanguage,
    required this.onTheme,
    required this.onHelp,
    required this.onSignOut,
  });

  final String language;
  final String theme;
  final bool signingOut;
  final VoidCallback onSettings;
  final VoidCallback onLanguage;
  final VoidCallback onTheme;
  final VoidCallback onHelp;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final divider = dark
        ? Colors.white.withValues(alpha: 0.09)
        : const Color(0xFFE9EAF3);
    return Container(
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF141B30) : Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: dark ? const Color(0xFF242B43) : const Color(0xFFEDEDFC),
        ),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6872AE).withValues(alpha: 0.07),
                  blurRadius: 17,
                  offset: const Offset(0, 7),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            _ProfileMenuItem(
              key: const Key('profile_menu_settings'),
              icon: Icons.settings_outlined,
              iconColor: const Color(0xFF947AFF),
              label: strings.settings,
              onTap: onSettings,
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              endIndent: 16,
              color: divider,
            ),
            _ProfileMenuItem(
              key: const Key('profile_menu_language'),
              icon: Icons.language_rounded,
              iconColor: const Color(0xFF57BFD7),
              label: strings.language,
              value: language,
              onTap: onLanguage,
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              endIndent: 16,
              color: divider,
            ),
            _ProfileMenuItem(
              key: const Key('profile_menu_theme'),
              icon: Icons.dark_mode_outlined,
              iconColor: const Color(0xFFE99B72),
              label: strings.theme,
              value: theme,
              onTap: onTheme,
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              endIndent: 16,
              color: divider,
            ),
            _ProfileMenuItem(
              key: const Key('profile_menu_help'),
              icon: Icons.help_outline_rounded,
              iconColor: const Color(0xFF9EA4BF),
              label: strings.profileHelp,
              onTap: onHelp,
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              endIndent: 16,
              color: divider,
            ),
            _ProfileMenuItem(
              key: const Key('profile_menu_logout'),
              icon: Icons.logout_rounded,
              iconColor: const Color(0xFFFF5E73),
              label: strings.signOutOfAccount,
              labelColor: const Color(0xFFFF5E73),
              onTap: signingOut ? null : onSignOut,
              trailing: signingOut
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.value,
    this.labelColor,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? value;
  final Color? labelColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final foreground = Theme.of(context).colorScheme.onSurface;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: labelColor ?? foreground,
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
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                trailing ??
                    Icon(Icons.chevron_right_rounded, size: 20, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
