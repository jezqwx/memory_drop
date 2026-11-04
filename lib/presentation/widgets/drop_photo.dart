import 'package:flutter/material.dart';

import '../../domain/entities/memory_drop.dart';

class DropPhoto extends StatelessWidget {
  const DropPhoto({
    super.key,
    required this.drop,
    this.alignment = Alignment.center,
    this.fit = BoxFit.cover,
  });

  final MemoryDrop drop;
  final Alignment alignment;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final bytes = drop.photoBytes;
    if (bytes != null) {
      return Image.memory(bytes, fit: fit, alignment: alignment);
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark
          ? 'assets/images/dashboard_lake_dark.png'
          : 'assets/images/dashboard_lake_light.png',
      fit: fit,
      alignment: alignment,
    );
  }
}
