import 'package:flutter/material.dart';

import '../../domain/entities/memory_drop.dart';
import '../widgets/drop_photo.dart';

/// A local route so the viewer stays above the shell without a new app route.
class FullScreenImageView extends StatelessWidget {
  const FullScreenImageView({super.key, required this.drop});

  final MemoryDrop drop;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      children: [
        GestureDetector(
          key: const Key('fullscreen_image_close_area'),
          onTap: () => Navigator.of(context).pop(),
          child: Center(
            child: Hero(
              tag: 'memory-image-${drop.id}',
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: SizedBox.expand(
                  child: DropPhoto(drop: drop, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: IconButton.filledTonal(
              key: const Key('fullscreen_image_close'),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ),
      ],
    ),
  );
}
