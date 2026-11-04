import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_panel.dart';
import '../widgets/auth_theme_toggle.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    if (auth.isLoading || auth.value != null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? Colors.white : const Color(0xFF101938);
    final muted = dark ? const Color(0xFFE1DDEC) : const Color(0xFF596486);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF080B1C) : const Color(0xFFF6F3FF),
      body: LayoutBuilder(
        builder: (context, viewport) {
          final portrait = viewport.maxHeight >= viewport.maxWidth;
          final artwork = portrait
              ? (dark
                    ? 'assets/images/welcome_dark.png'
                    : 'assets/images/welcome_light.png')
              : (dark
                    ? 'assets/images/dashboard_lake_dark.png'
                    : 'assets/images/dashboard_lake_light.png');

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(artwork, fit: BoxFit.cover),
              if (!portrait)
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: dark
                          ? const [Color(0x88090D23), Color(0xCC090D23)]
                          : const [Color(0xCCF5F2FF), Color(0xB8F5F2FF)],
                    ),
                  ),
                ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, available) {
                    final contentHeight = math.max(
                      available.maxHeight,
                      portrait ? 640.0 : 610.0,
                    );
                    final topSpace = portrait
                        ? contentHeight * (dark ? 0.22 : 0.11)
                        : 32.0;

                    return SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 470),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: SizedBox(
                              width: double.infinity,
                              height: contentHeight,
                              child: Column(
                                children: [
                                  SizedBox(height: topSpace),
                                  const AuthLogo(size: 78),
                                  const SizedBox(height: 14),
                                  Text(
                                    'Memory Drop',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: foreground,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.7,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 280,
                                    ),
                                    child: Text(
                                      strings.welcomeSubtitle.replaceFirst(
                                        ', ',
                                        ',\n',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 15,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (!dark) const _PageDots(),
                                  _WelcomeButton(
                                    label: strings.getStarted,
                                    dark: dark,
                                    onTap: () => context.go('/register'),
                                  ),
                                  const SizedBox(height: 13),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        strings.alreadyHaveAccount,
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () => context.go('/login'),
                                        style: TextButton.styleFrom(
                                          foregroundColor: dark
                                              ? const Color(0xFFE3A5F3)
                                              : const Color(0xFF6555E9),
                                          padding: const EdgeInsets.only(
                                            left: 4,
                                          ),
                                          minimumSize: const Size(0, 40),
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          strings.signIn,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, right: 20),
                    child: const AuthThemeToggle(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 25),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < 3; index++)
          Container(
            width: 9,
            height: 9,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: index == 0 ? const Color(0xFF715AF0) : Colors.white,
              shape: BoxShape.circle,
            ),
          ),
      ],
    ),
  );
}

class _WelcomeButton extends StatelessWidget {
  const _WelcomeButton({
    required this.label,
    required this.dark,
    required this.onTap,
  });

  final String label;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: 56,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: LinearGradient(
        colors: dark
            ? const [Color(0xFF6958F6), Color(0xFFCC5BCD)]
            : const [Color(0xFF6657F6), Color(0xFF9857F1)],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF715AF0).withValues(alpha: dark ? 0.18 : 0.24),
          blurRadius: 19,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Positioned(
              right: 20,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
