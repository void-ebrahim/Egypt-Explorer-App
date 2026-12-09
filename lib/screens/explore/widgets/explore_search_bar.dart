import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_text_styles.dart';

/// Beige search field with a search icon (left) and a filter icon (right).
/// The filter icon turns gold when a category filter is active.
class ExploreSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged; // called on every letter typed
  final VoidCallback onFilterTap;
  final bool isFilterActive;

  const ExploreSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilterTap,
    this.isFilterActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.beige,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20, color: AppColors.textGrey),
            const SizedBox(width: 10),

            // Text field takes all the remaining space
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: const TextStyle(fontSize: 14, color: AppColors.navy),
                cursorColor: AppColors.navy,
                decoration: const InputDecoration(
                  hintText: 'Search destinations',
                  hintStyle: AppTextStyles.searchHint,
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),

            GestureDetector(
              onTap: onFilterTap,
              child: Icon(
                Icons.tune,
                size: 20,
                color: isFilterActive ? AppColors.gold : AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
