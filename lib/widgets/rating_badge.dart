import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Etiqueta reutilizable para mostrar la calificación de TMDB.
class RatingBadge extends StatelessWidget {
  final String rating;
  final bool showSource;

  const RatingBadge({super.key, required this.rating, this.showSource = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.acidLime,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 14, color: AppTheme.inkBlack),
          const SizedBox(width: 4),
          Text(
            showSource ? '$rating TMDB' : rating,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.inkBlack,
            ),
          ),
        ],
      ),
    );
  }
}
