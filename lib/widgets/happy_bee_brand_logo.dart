import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Muestra el logotipo oficial PNG (`assets/brand/happybee_logo.png`) si está
/// disponible, o un emblema de marca HappyBee como respaldo automático.
class HappyBeeBrandLogo extends StatelessWidget {
  final double size;

  const HappyBeeBrandLogo({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HappyBeeColors.warmHoneyCream,
        shape: BoxShape.circle,
        border: Border.all(
          color: HappyBeeColors.logoYellow,
          width: 3,
        ),
      ),
      child: Image.asset(
        'assets/brand/happybee_logo.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Icon(
          Icons.emoji_nature,
          size: size * 0.56,
          color: HappyBeeColors.logoCharcoal,
        ),
      ),
    );
  }
}
