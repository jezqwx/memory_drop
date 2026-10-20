import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_error_message.dart';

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

    return Scaffold(
      appBar: AppBar(title: Text(strings.profileTitle)),
      // Never show protected content while Firebase restores its session.
      body: authState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(strings, authState.value?.email),
    );
  }

  Widget _buildContent(AppLocalizations strings, String? email) {
    return AdaptiveContent(
      maxWidth: 700,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 45)),
          const SizedBox(height: 16),
          Text(
            email ?? strings.profileTitle,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 20,
              children:
                  [
                        _ProfileStat(number: '3', label: strings.memoriesCount),
                        _ProfileStat(number: '1', label: strings.openedCount),
                        _ProfileStat(number: '2', label: strings.lockedCount),
                      ]
                      .map(
                        (stat) => SizedBox(
                          width: constraints.maxWidth >= 420
                              ? (constraints.maxWidth - 32) / 3
                              : 128,
                          child: stat,
                        ),
                      )
                      .toList(),
            ),
          ),
          const SizedBox(height: 32),
          if (_error != null) ...[
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 12),
          ],
          Center(
            child: OutlinedButton.icon(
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
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String number;
  final String label;

  const _ProfileStat({required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(label, textAlign: TextAlign.center),
      ],
    );
  }
}
