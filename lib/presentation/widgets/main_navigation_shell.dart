import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import 'adaptive_content.dart';

class MainNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= tabletBreakpoint;
        final railDestinations = [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: strings.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2_rounded),
            label: strings.myMemories,
            tooltip: strings.myMemories,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            selectedIcon: const Icon(Icons.add_circle),
            label: strings.create,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: strings.profile,
          ),
        ];

        if (isTablet) {
          return Scaffold(
            body: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    child: NavigationRail(
                      selectedIndex: navigationShell.currentIndex,
                      onDestinationSelected: navigationShell.goBranch,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final destination in railDestinations)
                          NavigationRailDestination(
                            icon: destination.icon,
                            selectedIcon: destination.selectedIcon,
                            label: Text(destination.label),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        final dark = Theme.of(context).brightness == Brightness.dark;
        final primary = Theme.of(context).colorScheme.primary;
        final muted = Theme.of(context).colorScheme.onSurfaceVariant;
        final compactSettings =
            constraints.maxWidth < 500 ||
            MediaQuery.textScalerOf(context).scale(1) > 1;
        final destinations = [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: strings.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2_rounded),
            label: _fittingMemoriesLabel(
              context,
              constraints.maxWidth,
              strings,
            ),
            tooltip: strings.myMemories,
          ),
          NavigationDestination(
            icon: const SizedBox(width: 52, height: 45),
            selectedIcon: const SizedBox(width: 52, height: 45),
            label: '',
            tooltip: strings.createDrop,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: strings.profile,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: compactSettings
                ? strings.navigationSettingsCompact
                : strings.settings,
            tooltip: strings.settings,
          ),
        ];
        const baseFontSize = 10.0;
        final selectedStyle = const TextStyle(
          fontSize: baseFontSize,
          fontWeight: FontWeight.w700,
        );
        // Leave room for font metrics and accessibility scaling on narrow phones.
        final availableLabelWidth = (constraints.maxWidth - 24) / 5 - 8;
        final widestLabel = destinations.fold<double>(0, (widest, destination) {
          final width = _labelWidth(context, destination.label, selectedStyle);
          return width > widest ? width : widest;
        });
        final fittedFontSize = widestLabel > availableLabelWidth
            ? (baseFontSize * availableLabelWidth / widestLabel)
                  .clamp(7.5, baseFontSize)
                  .toDouble()
            : baseFontSize;

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 5),
              child: Container(
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xEE111629)
                      : const Color(0xF2FFFFFF),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  border: Border.all(
                    color: dark
                        ? Colors.white.withValues(alpha: 0.10)
                        : const Color(0xFFD7D9EE),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? 0.18 : 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                      child: NavigationBar(
                        height: 70,
                        backgroundColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        indicatorColor: Colors.transparent,
                        selectedIndex: navigationShell.currentIndex,
                        onDestinationSelected: (index) {
                          if (index == 4) {
                            context.push('/settings');
                          } else {
                            navigationShell.goBranch(index);
                          }
                        },
                        labelTextStyle: WidgetStateProperty.resolveWith(
                          (states) => TextStyle(
                            fontSize: fittedFontSize,
                            fontWeight: states.contains(WidgetState.selected)
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: states.contains(WidgetState.selected)
                                ? primary
                                : muted,
                          ),
                        ),
                        destinations: destinations,
                      ),
                    ),
                    Positioned(
                      top: -10,
                      child: _CreateNavigationButton(
                        selected: navigationShell.currentIndex == 2,
                        tooltip: strings.createDrop,
                        onTap: () => navigationShell.goBranch(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _fittingMemoriesLabel(
    BuildContext context,
    double screenWidth,
    AppLocalizations strings,
  ) {
    // The phone bar has five equal destinations and 12 px outer padding.
    final labelWidth = (screenWidth - 24) / 5 - 2;
    final style =
        NavigationBarTheme.of(context).labelTextStyle
            ?.resolve({WidgetState.selected}) ??
        Theme.of(context).textTheme.labelMedium!;

    bool fits(String label) {
      return _labelWidth(context, label, style) <= labelWidth;
    }

    for (final label in [strings.myMemories, strings.navigationMemories]) {
      if (fits(label)) return label;
    }
    return strings.navigationMemoriesCompact;
  }

  double _labelWidth(BuildContext context, String label, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

class _CreateNavigationButton extends StatelessWidget {
  const _CreateNavigationButton({
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9B79FF), Color(0xFF634CF2)],
        ),
        border: selected
            ? Border.all(color: Colors.white.withValues(alpha: 0.45))
            : null,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7059F9).withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('create-navigation-button'),
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 54,
            height: 54,
            child: Icon(Icons.add_rounded, color: Colors.white, size: 29),
          ),
        ),
      ),
    ),
  );
}
