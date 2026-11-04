import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../l10n/app_localizations.dart';
import '../models/location_selection.dart';
import '../services/location_service.dart';
import '../services/place_search_service.dart';

const _almaty = LatLng(43.238949, 76.889709);

/// Kept injectable so widget tests never request real OSM tiles.
final locationTileLayerProvider = Provider<Widget>(
  (ref) => TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'com.example.memory_drop',
  ),
);

class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({super.key, this.viewSelection});

  /// When supplied, the map displays this memory without changing its place.
  final LocationSelection? viewSelection;

  @override
  ConsumerState<LocationPickerScreen> createState() =>
      _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  LatLng _selected = _almaty;
  String? _displayName;
  List<PlaceSearchResult> _results = const [];
  bool _searching = false;
  String? _searchError;
  bool _mapReady = false;
  bool _locating = false;
  int _selectionVersion = 0;

  @override
  void initState() {
    super.initState();
    final selection = widget.viewSelection;
    if (selection != null) {
      _selected = LatLng(selection.latitude, selection.longitude);
      _displayName = selection.displayName;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _locate();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_searching) return;
    final query = _searchController.text.trim();
    final strings = AppLocalizations.of(context)!;
    if (query.length < 3) {
      setState(() => _searchError = strings.placeSearchTooShort);
      return;
    }
    _searchFocus.unfocus();
    setState(() {
      _searching = true;
      _searchError = null;
      _results = const [];
    });
    try {
      final results = await ref
          .read(placeSearchServiceProvider)
          .search(query, Localizations.localeOf(context).languageCode);
      if (!mounted) return;
      setState(() {
        _results = results;
        if (results.isEmpty) _searchError = strings.placeSearchEmpty;
      });
    } catch (_) {
      if (mounted) setState(() => _searchError = strings.placeSearchError);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _chooseResult(PlaceSearchResult result) {
    setState(() {
      _selectionVersion++;
      _selected = result.position;
      _displayName = result.name;
      _results = const [];
      _searchError = null;
    });
    _mapController.move(result.position, 15);
  }

  Future<void> _locate() async {
    if (_locating) return;
    final requestVersion = _selectionVersion;
    setState(() => _locating = true);
    try {
      final point = await ref
          .read(locationServiceProvider)
          .getCurrentPosition();
      if (!mounted) return;
      if (_selectionVersion != requestVersion) return;
      setState(() {
        _selected = point;
        _displayName = AppLocalizations.of(context)!.currentLocation;
      });
      if (_mapReady) _mapController.move(point, 14);
    } on LocationException catch (error) {
      if (!mounted) return;
      final strings = AppLocalizations.of(context)!;
      final message = switch (error.reason) {
        LocationFailure.serviceDisabled => strings.locationServiceDisabled,
        LocationFailure.denied => strings.locationPermissionDenied,
        LocationFailure.deniedForever =>
          strings.locationPermissionDeniedForever,
        LocationFailure.unavailable => strings.locationUnavailable,
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.locationUnavailable),
        ),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _select() {
    final strings = AppLocalizations.of(context)!;
    final result = LocationSelection(
      latitude: _selected.latitude,
      longitude: _selected.longitude,
      displayName:
          _displayName ?? (_selected == _almaty ? strings.almaty : null),
    );
    if (context.canPop()) {
      context.pop(result);
    } else {
      context.go('/create');
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.viewSelection == null ? '/create' : '/drops');
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? const Color(0xFFF5F3FF) : const Color(0xFF172143);
    final muted = dark ? const Color(0xFFA1A6C0) : const Color(0xFF8992B0);
    final surface = dark ? const Color(0xFF171D31) : const Color(0xFFF0F1FC);
    final selectedName =
        _displayName ??
        (_selected == _almaty ? strings.almaty : strings.selectedPoint);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF080D1E) : const Color(0xFFF6F7FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxHeight < 480 && constraints.maxWidth > 600;
            final panelWidth = compact ? 310.0 : constraints.maxWidth;
            return Column(
              children: [
                SizedBox(
                  height: 55,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          onPressed: _back,
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 19,
                            color: foreground,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.viewSelection == null
                                ? strings.chooseLocation
                                : strings.memoryLocationTitle,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: foreground,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
                if (widget.viewSelection == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                    child: TextField(
                      key: const Key('location_search'),
                      controller: _searchController,
                      focusNode: _searchFocus,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _search(),
                      onChanged: (_) {
                        if (_searchError != null || _results.isNotEmpty) {
                          setState(() {
                            _searchError = null;
                            _results = const [];
                          });
                        }
                      },
                      decoration: InputDecoration(
                        hintText: strings.searchPlace,
                        hintStyle: TextStyle(color: muted, fontSize: 14),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: muted,
                          size: 22,
                        ),
                        suffixIcon: _searching
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : IconButton(
                                key: const Key('search_place_button'),
                                tooltip: strings.searchPlace,
                                onPressed: _search,
                                icon: const Icon(Icons.arrow_forward_rounded),
                              ),
                        filled: true,
                        fillColor: surface,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                if (widget.viewSelection == null && _searchError != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _searchError!,
                        style: TextStyle(color: muted),
                      ),
                    ),
                  ),
                if (widget.viewSelection == null && _results.isNotEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: compact ? 52 : 195),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final result = _results[index];
                        return ListTile(
                          key: Key('place_result_$index'),
                          dense: true,
                          leading: const Icon(Icons.place_outlined),
                          title: Text(
                            result.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => _chooseResult(result),
                        );
                      },
                    ),
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _selected,
                          initialZoom: widget.viewSelection == null ? 13 : 12,
                          onMapReady: () {
                            _mapReady = true;
                            if (widget.viewSelection == null &&
                                _selected != _almaty) {
                              _mapController.move(_selected, 14);
                            }
                          },
                          onTap: widget.viewSelection == null
                              ? (_, point) => setState(() {
                                  _selectionVersion++;
                                  _selected = point;
                                  _displayName = null;
                                })
                              : null,
                        ),
                        children: [
                          ColorFiltered(
                            colorFilter: dark
                                ? const ColorFilter.matrix([
                                    -0.105,
                                    -0.2065,
                                    -0.0385,
                                    0,
                                    105,
                                    -0.090,
                                    -0.1770,
                                    -0.0330,
                                    0,
                                    110,
                                    -0.084,
                                    -0.1652,
                                    -0.0308,
                                    0,
                                    145,
                                    0,
                                    0,
                                    0,
                                    1,
                                    0,
                                  ])
                                : const ColorFilter.mode(
                                    Colors.transparent,
                                    BlendMode.dst,
                                  ),
                            child: ref.watch(locationTileLayerProvider),
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _selected,
                                width: 68,
                                height: 78,
                                child: _SelectedMarker(dark: dark),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (widget.viewSelection == null)
                        Positioned(
                          right: compact ? panelWidth + 22 : 20,
                          bottom: compact ? 18 : 165,
                          child: Material(
                            color: dark
                                ? const Color(0xFF10182A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            elevation: 5,
                            child: IconButton(
                              key: const Key('locate_me'),
                              tooltip: strings.currentLocation,
                              onPressed: _locating ? null : _locate,
                              icon: _locating
                                  ? const SizedBox(
                                      width: 21,
                                      height: 21,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      Icons.my_location_rounded,
                                      color: foreground,
                                    ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 12,
                        bottom: compact
                            ? 7
                            : widget.viewSelection == null
                            ? 155
                            : 105,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: dark
                                ? const Color(0xDC0B1223)
                                : const Color(0xEFFFFFFF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            child: Text(
                              '© OpenStreetMap contributors',
                              style: TextStyle(fontSize: 10, color: foreground),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: compact ? null : 8,
                        right: 8,
                        bottom: 8,
                        width: compact ? panelWidth - 16 : null,
                        child: _SelectionPanel(
                          dark: dark,
                          name: selectedName,
                          coordinates:
                              '${_selected.latitude.toStringAsFixed(5)}, ${_selected.longitude.toStringAsFixed(5)}',
                          buttonLabel: strings.selectThisLocation,
                          onSelect: widget.viewSelection == null
                              ? _select
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SelectedMarker extends StatelessWidget {
  const _SelectedMarker({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Container(
        width: 66,
        height: 66,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF865EF8).withValues(alpha: dark ? 0.17 : 0.13),
        ),
      ),
      Container(
        width: 49,
        height: 49,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF865EF8).withValues(alpha: 0.20),
        ),
      ),
      const Icon(Icons.location_on_rounded, size: 39, color: Color(0xFF7555F5)),
    ],
  );
}

class _SelectionPanel extends StatelessWidget {
  const _SelectionPanel({
    required this.dark,
    required this.name,
    required this.coordinates,
    required this.buttonLabel,
    required this.onSelect,
  });

  final bool dark;
  final String name;
  final String coordinates;
  final String buttonLabel;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : const Color(0xFF182042);
    final muted = dark ? const Color(0xFFA6ABC5) : const Color(0xFF8992B0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF101629) : Colors.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.25 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  dark
                      ? 'assets/images/dashboard_lake_dark.png'
                      : 'assets/images/dashboard_lake_light.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      coordinates,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (onSelect != null) ...[
            const SizedBox(height: 12),
            Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF765EFF), Color(0xFF684BF1)],
                ),
                borderRadius: BorderRadius.circular(17),
              ),
              child: FilledButton(
                key: const Key('select_location'),
                onPressed: onSelect,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                ),
                child: Text(
                  buttonLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
