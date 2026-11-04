import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/memory_drop.dart';
import '../../l10n/app_localizations.dart';
import '../models/location_selection.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../widgets/animated_favorite_button.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/drop_photo.dart';
import '../widgets/memory_map_preview.dart';
import 'fullscreen_image_view.dart';

class DropDetailsScreen extends ConsumerWidget {
  const DropDetailsScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final auth = ref.watch(authStateProvider);
    final Widget body = auth.isLoading
        ? const Center(child: CircularProgressIndicator())
        : auth.value == null
        ? AuthRequiredView(message: strings.signInToViewDrops)
        : id.isEmpty
        ? _NotFoundState(message: strings.dropNotFound)
        : ref
              .watch(dropsProvider)
              .when(
                skipLoadingOnRefresh: false,
                skipLoadingOnReload: false,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_outlined, size: 48),
                        const SizedBox(height: 16),
                        Text(strings.loadError, textAlign: TextAlign.center),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => ref.invalidate(dropsProvider),
                          icon: const Icon(Icons.refresh),
                          label: Text(strings.retry),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (drops) {
                  for (final drop in drops) {
                    if (drop.id == id) return _DropContent(drop: drop);
                  }
                  return _NotFoundState(message: strings.dropNotFound);
                },
              );

    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? const Color(0xFF0B1021) : const Color(0xFFFDFDFF),
      appBar: body is _DropContent ? null : AppBar(),
      body: body,
    );
  }
}

class _NotFoundState extends StatelessWidget {
  const _NotFoundState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.search_off_rounded, size: 56),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

class _DropContent extends ConsumerWidget {
  const _DropContent({required this.drop});

  final MemoryDrop drop;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/drops');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? const Color(0xFFF7F5FF) : const Color(0xFF17203C);
    final muted = dark ? const Color(0xFFAAAEC6) : const Color(0xFF606A87);
    final date = drop.createdAt == null
        ? null
        : MaterialLocalizations.of(context)
              .formatMediumDate(drop.createdAt!.toLocal());
    final hasCoordinates =
        drop.latitude != null &&
        drop.longitude != null &&
        drop.latitude!.isFinite &&
        drop.longitude!.isFinite &&
        drop.latitude!.abs() <= 90 &&
        drop.longitude!.abs() <= 180;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final landscape =
              constraints.maxHeight < 500 &&
              constraints.maxWidth > constraints.maxHeight;
          final heroHeight = landscape
              ? 220.0
              : constraints.maxWidth >= 700
              ? 320.0
              : 280.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(
                    height: heroHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          key: const Key('drop_hero_image'),
                          onTap: () =>
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute<void>(
                                  fullscreenDialog: true,
                                  builder: (_) =>
                                      FullScreenImageView(drop: drop),
                                ),
                              ),
                          child: Hero(
                            tag: 'memory-image-${drop.id}',
                            child: DropPhoto(drop: drop),
                          ),
                        ),
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.35),
                                  Colors.transparent,
                                  dark
                                      ? const Color(0xFF0B1021)
                                      : Colors.white.withValues(alpha: 0.18),
                                ],
                                stops: const [0, 0.45, 1],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 14,
                          right: 14,
                          child: SafeArea(
                            bottom: false,
                            child: Row(
                              children: [
                                _HeroControl(
                                  dark: dark,
                                  tooltip: MaterialLocalizations.of(context)
                                      .backButtonTooltip,
                                  onPressed: () => _back(context),
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 19,
                                    color: dark
                                        ? Colors.white
                                        : const Color(0xFF17203C),
                                  ),
                                ),
                                const Spacer(),
                                _HeroControl(
                                  dark: dark,
                                  tooltip: strings.filterFavorites,
                                  onPressed: null,
                                  child: AnimatedFavoriteButton(
                                    isFavorite: drop.isFavorite,
                                    inactiveColor: dark
                                        ? Colors.white
                                        : const Color(0xFF17203C),
                                    activeColor: const Color(0xFFFF5F94),
                                    onPressed: () async {
                                      final saved = await ref
                                          .read(dropsProvider.notifier)
                                          .toggleFavorite(drop);
                                      if (!saved && context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  strings.favoriteUpdateError,
                                                ),
                                              ),
                                            );
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _HeroControl(
                                  dark: dark,
                                  tooltip: strings.moreOptions,
                                  onPressed: null,
                                  child: Icon(
                                    Icons.more_horiz_rounded,
                                    color: dark
                                        ? Colors.white
                                        : const Color(0xFF17203C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -22),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(24, 23, 24, 30),
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color(0xFF0B1021)
                            : const Color(0xFFFDFDFF),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(27),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            drop.title,
                            style: TextStyle(
                              fontSize: 27,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: foreground,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 19,
                                color: Color(0xFFFF837A),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  drop.location,
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 14,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 16,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              if (date != null)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.event_outlined,
                                      size: 18,
                                      color: muted,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      date,
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              _StatusChip(
                                locked: drop.locked,
                                label: drop.locked
                                    ? strings.locked
                                    : strings.dropStatusOpen,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            drop.locked
                                ? strings.dropLockedText
                                : drop.message.isEmpty
                                ? strings.dropAvailableText
                                : drop.message,
                            style: TextStyle(
                              color: muted,
                              fontSize: 16,
                              height: 1.48,
                            ),
                          ),
                          if (hasCoordinates) ...[
                            const SizedBox(height: 24),
                            MemoryMapPreview(
                              latitude: drop.latitude!,
                              longitude: drop.longitude!,
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: OutlinedButton(
                                key: const Key('show_on_map'),
                                onPressed: () => context.push(
                                  '/location-picker',
                                  extra: LocationSelection(
                                    latitude: drop.latitude!,
                                    longitude: drop.longitude!,
                                    displayName: drop.location,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: dark
                                      ? const Color(0xFFC39BFF)
                                      : const Color(0xFF7356F2),
                                  side: const BorderSide(
                                    color: Color(0xFFA47DFB),
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                ),
                                child: Text(
                                  strings.showOnMap,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeroControl extends StatelessWidget {
  const _HeroControl({
    required this.dark,
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });

  final bool dark;
  final String tooltip;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: dark ? const Color(0xAA13172B) : const Color(0xE8FFFFFF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: onPressed == null
          ? child
          : IconButton(onPressed: onPressed, icon: child),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.locked, required this.label});

  final bool locked;
  final String label;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: locked
            ? (dark ? const Color(0xFF2E294B) : const Color(0xFFECE6FC))
            : (dark ? const Color(0xFF15423F) : const Color(0xFFCFF0E8)),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Text(
          label,
          style: TextStyle(
            color: locked
                ? (dark ? const Color(0xFFC6B4F5) : const Color(0xFF69568E))
                : (dark ? const Color(0xFF9ADBD0) : const Color(0xFF386C68)),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
