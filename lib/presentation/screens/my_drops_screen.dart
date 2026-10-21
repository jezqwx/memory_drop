import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/memory_card.dart';

class MyDropsScreen extends ConsumerStatefulWidget {
  const MyDropsScreen({super.key});

  @override
  ConsumerState<MyDropsScreen> createState() => _MyDropsScreenState();
}

class _MyDropsScreenState extends ConsumerState<MyDropsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() => _searchQuery = value.trim().toLowerCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final dropsAsync = ref.watch(dropsProvider);
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.myMemories)),
      body: auth.isLoading
          ? const Center(child: CircularProgressIndicator())
          : auth.value == null
          ? AuthRequiredView(message: strings.signInToViewDrops)
          : dropsAsync.when(
              skipLoadingOnRefresh: false,
              skipLoadingOnReload: false,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => AdaptiveContent(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.cloud_off_outlined,
                              size: 48,
                              color: colors.secondary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              strings.loadError,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () => ref.invalidate(dropsProvider),
                              icon: const Icon(Icons.refresh),
                              label: Text(strings.retry),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              data: (drops) {
                final filtered = drops.where((drop) {
                  if (_searchQuery.isEmpty) return true;
                  return drop.title.toLowerCase().contains(_searchQuery) ||
                      drop.location.toLowerCase().contains(_searchQuery);
                }).toList();

                return AdaptiveContent(
                  child: RefreshIndicator(
                    onRefresh: () =>
                        ref.read(dropsProvider.notifier).refreshDrops(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          decoration: InputDecoration(
                            hintText: strings.searchHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (filtered.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Column(
                                children: [
                                  Icon(
                                    drops.isEmpty
                                        ? Icons.auto_awesome_outlined
                                        : Icons.search_off_rounded,
                                    color: colors.secondary,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    drops.isEmpty
                                        ? strings.noMemories
                                        : strings.nothingFound,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          for (final drop in filtered)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: MemoryCard(
                                drop: drop,
                                onTap: () => context.push('/drops/${drop.id}'),
                                onFavoritePressed: () async {
                                  final saved = await ref
                                      .read(dropsProvider.notifier)
                                      .toggleFavorite(drop);
                                  if (!saved && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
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
                    ),
                  ),
                );
              },
            ),
    );
  }
}
