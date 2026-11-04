import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../screens/location_picker_screen.dart';

class MemoryMapPreview extends ConsumerWidget {
  const MemoryMapPreview({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final point = LatLng(latitude, longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        key: const Key('drop_map_preview'),
        height: 112,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: point,
                    initialZoom: 12,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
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
                          point: point,
                          width: 52,
                          height: 60,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7E5AF8)
                                      .withValues(alpha: 0.22),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const Icon(
                                Icons.location_on_rounded,
                                color: Color(0xFF805BFA),
                                size: 32,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 3,
              left: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xC8101729)
                      : const Color(0xDFFFFFFF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  child: Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(
                      fontSize: 9,
                      color: dark ? Colors.white70 : const Color(0xFF344064),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
