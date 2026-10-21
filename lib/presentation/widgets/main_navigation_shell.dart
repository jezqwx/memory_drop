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
        final memoriesLabel = isTablet
            ? strings.myMemories
            : _fittingMemoriesLabel(context, constraints.maxWidth, strings);
        final destinations = [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: strings.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2_rounded),
            label: memoriesLabel,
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
                        for (final destination in destinations)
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

        final barTheme = NavigationBarTheme.of(context);
        final selectedStyle =
            barTheme.labelTextStyle?.resolve({WidgetState.selected}) ??
            Theme.of(context).textTheme.labelMedium!;
        final availableLabelWidth = (constraints.maxWidth - 24) / 4 - 4;
        final widestLabel = destinations.fold<double>(0, (widest, destination) {
          final width = _labelWidth(context, destination.label, selectedStyle);
          return width > widest ? width : widest;
        });
        final baseFontSize = selectedStyle.fontSize ?? 11;
        final fittedFontSize = widestLabel > availableLabelWidth
            ? (baseFontSize * availableLabelWidth / widestLabel)
                  .clamp(9.0, baseFontSize)
                  .toDouble()
            : baseFontSize;

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                child: NavigationBar(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: navigationShell.goBranch,
                  labelTextStyle: fittedFontSize < baseFontSize
                      ? WidgetStateProperty.resolveWith((states) {
                          final style =
                              barTheme.labelTextStyle?.resolve(states) ??
                              selectedStyle;
                          return style.copyWith(fontSize: fittedFontSize);
                        })
                      : null,
                  destinations: destinations,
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
    // The phone bar has four equal destinations and 12 px outer padding.
    final labelWidth = (screenWidth - 24) / 4 - 8;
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
