import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/memory_drop.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/memory_hero.dart';
import '../widgets/section_header.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(strings.profileTitle)),
      body: authState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(strings, authState.value?.email, dropsState),
    );
  }

  Widget _buildContent(
    AppLocalizations strings,
    String? email,
    AsyncValue<List<MemoryDrop>> dropsState,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final heroForeground = theme.brightness == Brightness.dark
        ? Colors.white
        : colors.onSurface;
    final initial = email == null || email.isEmpty
        ? null
        : email[0].toUpperCase();

    return AdaptiveContent(
      maxWidth: 760,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          MemoryHero(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  child: Text(
                    initial ?? '•',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: heroForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.profileTitle,
                        style: TextStyle(
                          color: heroForeground.withValues(alpha: 0.76),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email ?? strings.profileTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: heroForeground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SectionHeader(title: strings.profileStats),
          const SizedBox(height: 12),
          dropsState.when(
            skipLoadingOnReload: false,
            skipLoadingOnRefresh: false,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(strings.loadError),
              ),
            ),
            data: (drops) => LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _ProfileStatCard(
                      width: width,
                      number: drops.length,
                      label: strings.memoriesCount,
                      icon: Icons.auto_awesome_outlined,
                    ),
                    _ProfileStatCard(
                      width: width,
                      number: drops.where((drop) => drop.isFavorite).length,
                      label: strings.favoritesCount,
                      icon: Icons.favorite_border_rounded,
                    ),
                    _ProfileStatCard(
                      width: width,
                      number: drops.where((drop) => !drop.locked).length,
                      label: strings.openedCount,
                      icon: Icons.lock_open_outlined,
                    ),
                    _ProfileStatCard(
                      width: width,
                      number: drops.where((drop) => drop.locked).length,
                      label: strings.lockedCount,
                      icon: Icons.lock_outline_rounded,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 28),
          SectionHeader(title: strings.settings),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _ProfileLink(
                  icon: Icons.settings_outlined,
                  label: strings.settings,
                  onTap: () => context.push('/settings'),
                ),
                const Divider(height: 1, indent: 18, endIndent: 18),
                _ProfileLink(
                  icon: Icons.palette_outlined,
                  label: strings.theme,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ThemeSettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 18, endIndent: 18),
                _ProfileLink(
                  icon: Icons.language_outlined,
                  label: strings.language,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LanguageSettingsScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: colors.error)),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _isSigningOut ? null : _signOut,
            icon: _isSigningOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout_rounded),
            label: Text(strings.signOut),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.width,
    required this.number,
    required this.label,
    required this.icon,
  });

  final double width;
  final int number;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: colors.secondary),
              const SizedBox(height: 16),
              Text(
                '$number',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: Theme.of(context).colorScheme.secondary),
    title: Text(label),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
