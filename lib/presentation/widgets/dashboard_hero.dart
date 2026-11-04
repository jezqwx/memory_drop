import 'package:flutter/material.dart';

/// Artwork and copy for the Home dashboard. The scene fades into the page.
class DashboardHero extends StatelessWidget {
  const DashboardHero({
    super.key,
    required this.greeting,
    required this.title,
    required this.subtitle,
  });

  final String greeting;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final foreground = dark ? const Color(0xFFF7F7FB) : const Color(0xFF171D3B);
    final muted = dark ? const Color(0xFFB3B8CE) : const Color(0xFF525B7A);
    final tablet = MediaQuery.sizeOf(context).width >= 700;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tablet ? 290 : 230),
      child: Stack(
        children: [
          Positioned.fill(
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0, 0.38, 0.86, 1],
              ).createShader(bounds),
              blendMode: BlendMode.dstIn,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0, 0.18, 0.76, 1],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  dark
                      ? 'assets/images/dashboard_lake_dark.png'
                      : 'assets/images/dashboard_lake_light.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              tablet ? 22 : 4,
              tablet ? 40 : 20,
              8,
              10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 15),
                ),
                const SizedBox(height: 11),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: tablet ? 380 : 245),
                  child: Text(
                    title,
                    style: TextStyle(
                      color: foreground,
                      fontSize: tablet ? 38 : 32,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: tablet ? 340 : 220),
                  child: Text(
                    subtitle,
                    style: TextStyle(color: muted, fontSize: 15, height: 1.38),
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
