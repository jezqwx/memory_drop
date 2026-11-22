import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/memory_drop.dart';
import '../../l10n/app_localizations.dart';
import '../../core/config/gift_capsules_feature.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../providers/notification_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/memory_card.dart';

enum _DropFilter { all, favorites, open, locked }

class MyDropsScreen extends ConsumerStatefulWidget {
  const MyDropsScreen({super.key});

  @override
  ConsumerState<MyDropsScreen> createState() => _MyDropsScreenState();
}

class _MyDropsScreenState extends ConsumerState<MyDropsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';
  _DropFilter _filter = _DropFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _searchQuery = value.trim().toLowerCase());
    });
  }

  bool _matchesFilter(MemoryDrop drop) => switch (_filter) {
    _DropFilter.all => true,
    _DropFilter.favorites => drop.isFavorite,
    _DropFilter.open => !drop.locked,
    _DropFilter.locked => drop.locked,
  };

  String _filterLabel(_DropFilter filter, AppLocalizations strings) =>
      switch (filter) {
        _DropFilter.all => strings.filterAll,
        _DropFilter.favorites => strings.filterFavorites,
        _DropFilter.open => strings.filterOpen,
        _DropFilter.locked => strings.filterLocked,
      };

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final dropsAsync = ref.watch(dropsProvider);
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF070B19) : const Color(0xFFF7F8FF);

    return Scaffold(
      backgroundColor: background,
      body: ColoredBox(
        color: background,
        child: SafeArea(
          bottom: false,
          child: auth.isLoading
              ? const Center(child: CircularProgressIndicator())
              : auth.value == null
              ? AuthRequiredView(message: strings.signInToViewDrops)
              : AdaptiveContent(
                  child: RefreshIndicator(
                    onRefresh: () =>
                        ref.read(dropsProvider.notifier).refreshDrops(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                      children: [
                        _DropsHeader(title: strings.myMemories),
                        const SizedBox(height: 18),
                        if (ref.watch(giftCapsulesEnabledProvider)) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                key: const Key('gift_create_entry'),
                                onPressed: () =>
                                    context.push('/gift-capsules/create'),
                                icon: const Icon(
                                  Icons.card_giftcard_rounded,
                                  size: 19,
                                ),
                                label: Text(strings.giftCreateAction),
                              ),
                              TextButton(
                                key: const Key('gift_list_entry'),
                                onPressed: () => context.push('/gift-capsules'),
                                child: Text(strings.giftMyCapsules),
                              ),
                              TextButton.icon(
                                key: const Key('gift_inbox_entry'),
                                onPressed: () =>
                                    context.push('/gift-capsules/inbox'),
                                icon: const Icon(
                                  Icons.card_giftcard_outlined,
                                  size: 19,
                                ),
                                label: Text(strings.giftReceived),
                              ),
                              TextButton.icon(
                                key: const Key('gift_sent_entry'),
                                onPressed: () =>
                                    context.push('/gift-capsules/sent'),
                                icon: const Icon(
                                  Icons.outbox_outlined,
                                  size: 19,
                                ),
                                label: Text(strings.giftSent),
                              ),
                              TextButton.icon(
                                key: const Key('gift_claim_entry'),
                                onPressed: () => context.push('/gift/enter'),
                                icon: const Icon(
                                  Icons.redeem_rounded,
                                  size: 19,
                                ),
                                label: Text(strings.giftClaimMemory),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 50,
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: _onSearchChanged,
                                  textAlignVertical: TextAlignVertical.center,
                                  style: const TextStyle(fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: strings.searchPlaceholder,
                                    hintStyle: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      fontSize: 14,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      size: 21,
                                    ),
                                    suffixIcon: _searchController.text.isEmpty
                                        ? null
                                        : IconButton(
                                            onPressed: () {
                                              _debounce?.cancel();
                                              _searchController.clear();
                                              setState(() => _searchQuery = '');
                                            },
                                            icon: const Icon(
                                              Icons.close_rounded,
                                            ),
                                          ),
                                    filled: true,
                                    fillColor: dark
                                        ? const Color(0xFF161C31)
                                        : const Color(0xFFECEEFF),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    border: _searchBorder,
                                    enabledBorder: _searchBorder,
                                    focusedBorder: _searchBorder.copyWith(
                                      borderSide: const BorderSide(
                                        color: Color(0xFF8166FC),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            _FilterMenu(
                              label: strings.filterMemories,
                              selected: _filter,
                              labels: {
                                for (final filter in _DropFilter.values)
                                  filter: _filterLabel(filter, strings),
                              },
                              onSelected: (filter) =>
                                  setState(() => _filter = filter),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final filter in _DropFilter.values) ...[
                                _FilterChip(
                                  label: _filterLabel(filter, strings),
                                  selected: _filter == filter,
                                  onTap: () => setState(() => _filter = filter),
                                ),
                                if (filter != _DropFilter.locked)
                                  const SizedBox(width: 5),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        dropsAsync.when(
                          skipLoadingOnRefresh: false,
                          skipLoadingOnReload: false,
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          error: (_, _) => _DropsState(
                            icon: Icons.cloud_off_outlined,
                            message: strings.loadError,
                            action: strings.retry,
                            onAction: () => ref.invalidate(dropsProvider),
                          ),
                          data: (drops) {
                            final filtered = drops.where((drop) {
                              final matchesSearch =
                                  _searchQuery.isEmpty ||
                                  drop.title.toLowerCase().contains(
                                    _searchQuery,
                                  ) ||
                                  drop.location.toLowerCase().contains(
                                    _searchQuery,
                                  );
                              return matchesSearch && _matchesFilter(drop);
                            });
                            if (filtered.isEmpty) {
                              return _DropsState(
                                icon: drops.isEmpty
                                    ? Icons.auto_awesome_outlined
                                    : Icons.search_off_rounded,
                                message: drops.isEmpty
                                    ? strings.noMemories
                                    : strings.nothingFound,
                              );
                            }
                            return Column(
                              children: [
                                for (final drop in filtered)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 11),
                                    child: MemoryCard(
                                      drop: drop,
                                      onTap: () =>
                                          context.push('/drops/${drop.id}'),
                                      onFavoritePressed: () async {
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
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  static final _searchBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide.none,
  );
}

class _DropsHeader extends ConsumerWidget {
  const _DropsHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? Colors.white : const Color(0xFF171D3B);
    final uid = ref.watch(authStateProvider).value?.uid;
    final unread = uid == null
        ? 0
        : ref
                  .watch(appNotificationsProvider(uid))
                  .value
                  ?.where((notice) => !notice.isRead)
                  .length ??
              0;
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9D80FF), Color(0xFF5E48F5)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Stack(
            children: [
              IconButton(
                key: const Key('drops_notifications'),
                tooltip: AppLocalizations.of(context)!.notifications,
                onPressed: () => context.push('/notifications'),
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: foreground,
                  size: 26,
                ),
              ),
              if (unread > 0)
                const Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: Color(0xFFFF6B97),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({
    required this.label,
    required this.selected,
    required this.labels,
    required this.onSelected,
  });

  final String label;
  final _DropFilter selected;
  final Map<_DropFilter, String> labels;
  final ValueChanged<_DropFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF161C31) : const Color(0xFFECEEFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: PopupMenuButton<_DropFilter>(
        tooltip: label,
        onSelected: onSelected,
        icon: const Icon(Icons.filter_alt_outlined, size: 22),
        itemBuilder: (context) => [
          for (final filter in _DropFilter.values)
            PopupMenuItem(
              value: filter,
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: filter == selected
                        ? const Icon(Icons.check_rounded, size: 18)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Text(labels[filter]!),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: selected
            ? const LinearGradient(
                colors: [Color(0xFF6551F6), Color(0xFF9365FC)],
              )
            : null,
        color: selected
            ? null
            : dark
            ? const Color(0xFF171C31)
            : const Color(0xFFECEEFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : dark
                    ? const Color(0xFFADB4CC)
                    : const Color(0xFF5E6685),
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DropsState extends StatelessWidget {
  const _DropsState({
    required this.icon,
    required this.message,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF141A2D) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          if (action != null && onAction != null) ...[
            const SizedBox(height: 10),
            TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}
