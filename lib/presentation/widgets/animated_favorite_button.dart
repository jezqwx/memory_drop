import 'package:flutter/material.dart';

class AnimatedFavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onPressed;
  final Color? inactiveColor;
  final Color? activeColor;

  const AnimatedFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.inactiveColor,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      icon: SizedBox(
        width: 30,
        height: 30,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 28,
              color: inactiveColor ?? colors.onSurfaceVariant,
            ),

            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: isFavorite ? 1 : 0),
              duration: const Duration(milliseconds: 250),
              curve: isFavorite ? Curves.easeOutBack : Curves.easeInBack,
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
              child: Icon(
                Icons.favorite,
                size: 28,
                color: activeColor ?? colors.tertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
