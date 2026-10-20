import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import 'adaptive_content.dart';

class AuthRequiredView extends StatelessWidget {
  const AuthRequiredView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return AdaptiveContent(
      maxWidth: 700,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 32),
          const Icon(Icons.lock_outline_rounded, size: 56),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Center(
            child: FilledButton(
              onPressed: () => context.go('/login'),
              child: Text(strings.signIn),
            ),
          ),
        ],
      ),
    );
  }
}
