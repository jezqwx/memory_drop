import 'package:flutter/material.dart';

import '../../domain/entities/memory_drop.dart';
import 'animated_favorite_button.dart';
import 'drop_photo.dart';

/// Dashboard-only presentation; drops without photos use the same local scene.
class DashboardMemoryCard extends StatelessWidget {
  const DashboardMemoryCard({
    super.key,
    required this.drop,
    required this.onTap,
    required this.onFavoritePressed,
  });

  final MemoryDrop drop;
  final VoidCallback onTap;
  final VoidCallback onFavoritePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurfaceVariant;
    final date = drop.createdAt == null
        ? null
        : MaterialLocalizations.of(context)
              .formatMediumDate(drop.createdAt!.toLocal());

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
                    width: 82,
                    height: 82,
                    child: DropPhoto(
                      drop: drop,
                      alignment: Alignment.centerRight,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        drop.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _Metadata(
                        icon: Icons.place_outlined,
                        text: drop.location,
                        color: muted,
                      ),
                      if (date != null) ...[
                        const SizedBox(height: 5),
                        _Metadata(
                          icon: Icons.calendar_today_outlined,
                          text: date,
                          color: muted,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 2),
                AnimatedFavoriteButton(
                  isFavorite: drop.isFavorite,
                  onPressed: onFavoritePressed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Metadata extends StatelessWidget {
  const _Metadata({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontSize: 12),
        ),
      ),
    ],
  );
}
