import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A quiet gradient accent shared by the home and details screens.
class MemoryHero extends StatelessWidget {
  const MemoryHero({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = dark
        ? const [Color(0xFF25264F), Color(0xFF40366F), Color(0xFF282B55)]
        : const [Color(0xFFE6E2FF), Color(0xFFD0C6FF), Color(0xFFE9E5FF)];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppTheme.secondary.withValues(alpha: dark ? 0.28 : 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: dark ? 0.10 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -46,
              child: _Orb(
                size: 210,
                color: AppTheme.secondary.withValues(alpha: dark ? 0.13 : 0.17),
              ),
            ),
            Positioned(
              bottom: -100,
              right: 70,
              child: _Orb(
                size: 180,
                color: Colors.white.withValues(alpha: dark ? 0.04 : 0.20),
              ),
            ),
            Padding(padding: const EdgeInsets.all(24), child: child),
          ],
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
