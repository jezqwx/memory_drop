import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/memory_drop.dart';
import 'animated_favorite_button.dart';
import 'drop_photo.dart';

class MemoryCard extends StatelessWidget {
  const MemoryCard({
    super.key,
    required this.drop,
    required this.onTap,
    this.onFavoritePressed,
    this.compact = false,
  });

  final MemoryDrop drop;
  final VoidCallback onTap;
  final VoidCallback? onFavoritePressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurfaceVariant;
    final imageSize = compact ? 60.0 : 76.0;
    final date = drop.createdAt == null
        ? null
        : DateFormat(
            'd MMM yyyy',
            Localizations.localeOf(context).languageCode,
          ).format(drop.createdAt!.toLocal());

    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF141A2D) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: dark ? 0.35 : 0.45,
          ),
        ),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF5E5B9C).withValues(alpha: 0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: imageSize,
                    height: imageSize,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DropPhoto(drop: drop, alignment: Alignment.centerRight),
                        if (drop.locked)
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0xCC10162B),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(3),
                                child: Icon(
                                  Icons.lock_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        drop.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        drop.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                      if (date != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          date,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 2),
                if (onFavoritePressed != null)
                  AnimatedFavoriteButton(
                    isFavorite: drop.isFavorite,
                    onPressed: onFavoritePressed!,
                  )
                else
                  SizedBox(
                    width: 48,
                    child: Icon(
                      drop.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: drop.isFavorite ? const Color(0xFFFF5689) : muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
