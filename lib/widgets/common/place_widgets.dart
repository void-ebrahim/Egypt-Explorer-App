import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/place_service.dart';

/// White circle with a heart. Updates itself when the favorites change.
class HeartButton extends StatelessWidget {
  final int placeId;
  final double size;

  const HeartButton({super.key, required this.placeId, this.size = 30});

  @override
  Widget build(BuildContext context) {
    final service = PlaceService.instance;
    return ValueListenableBuilder<Set<int>>(
      valueListenable: service.favoriteIds,
      builder: (context, favorites, _) {
        final bool isFavorite = favorites.contains(placeId);
        return GestureDetector(
          onTap: () => service.toggleFavorite(placeId),
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
                color: AppColors.white, shape: BoxShape.circle),
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              size: size * 0.57,
              color: AppColors.navy,
            ),
          ),
        );
      },
    );
  }
}

/// Photo from assets/images with a beige box if the file is missing.
class AppImage extends StatelessWidget {
  final String path;
  final BoxFit fit;

  const AppImage(this.path, {super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      errorBuilder: (context, error, stack) => Container(
        color: AppColors.beige,
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: AppColors.textGrey),
      ),
    );
  }
}
