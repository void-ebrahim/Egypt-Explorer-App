import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../core/app_text_styles.dart';

/// "DISCOVER EGYPT" + "Explore" on the left, round map button on the right.
class ExploreHeader extends StatelessWidget {
  final VoidCallback onMapTap;

  const ExploreHeader({super.key, required this.onMapTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Texts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DISCOVER EGYPT'.tr(context),
                    style: AppTextStyles.overline),
                const SizedBox(height: 4),
                Text('Explore'.tr(context), style: AppTextStyles.pageTitle),
              ],
            ),
          ),

          // Map button
          GestureDetector(
            onTap: onMapTap,
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.beige,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.map_outlined,
                  size: 20, color: AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
