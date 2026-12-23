import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/formatters.dart';
import '../core/place_localizations.dart';
import '../models/place.dart';
import 'common.dart';

/// One destination card (Explore & Favorites).
///
///  ┌───────────────────────────────┐
///  │ IMAGE                    (♡)  │  <- _buildImage()
///  │ [History]                     │
///  ├───────────────────────────────┤
///  │ Title               ★ 4.9     │  <- _buildDetails()
///  │ 📍 Location        540 EGP    │
///  │                    estimated  │
///  └───────────────────────────────┘
class PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;

  const PlaceCard({super.key, required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        // clipBehavior makes the image follow the rounded corners
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _buildImage(context),
            _buildDetails(context),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top part: photo + category badge + heart button
  // ---------------------------------------------------------------------------
  Widget _buildImage(BuildContext context) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return SizedBox(
      height: 134,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(place.imagePath),

          // Category badge (bottom-left)
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.badgeBackground,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(PlaceLocalizations.category(place, arabic: arabic),
                  style: AppTextStyles.badge),
            ),
          ),

          // Heart button (top-right) - saves to the "favorites" table
          Positioned(top: 10, right: 10, child: HeartButton(placeId: place.id)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom part: title, location, rating, price
  // ---------------------------------------------------------------------------
  Widget _buildDetails(BuildContext context) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column: title + location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PlaceLocalizations.name(place, arabic: arabic),
                  style: AppTextStyles.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: AppColors.textGrey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        PlaceLocalizations.location(place, arabic: arabic),
                        style: AppTextStyles.small,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Right column: rating + price + "estimated"
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      size: 16, color: AppColors.gold),
                  const SizedBox(width: 2),
                  Text(place.rating.toString(), style: AppTextStyles.small),
                ],
              ),
              const SizedBox(height: 4),
              Text(place.price == 0 ? 'Free' : Formatters.money(place.price),
                  style: AppTextStyles.price),
              const SizedBox(height: 2),
              Text('estimated'.tr(context), style: AppTextStyles.tiny),
            ],
          ),
        ],
      ),
    );
  }
}
