import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../core/app_text_styles.dart';

/// "18 experiences" on the left, sort button ("Recommended >") on the right.
class ResultsHeader extends StatelessWidget {
  final int count; // number of cards currently visible
  final String sortLabel; // "Recommended", "Top rated", "Lowest price"
  final VoidCallback onSortTap;

  const ResultsHeader({
    super.key,
    required this.count,
    required this.sortLabel,
    required this.onSortTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppStrings.text(
                context, count == 1 ? '1 experience' : '$count experiences'),
            style: AppTextStyles.sectionTitleSmall,
          ),
          GestureDetector(
            onTap: onSortTap,
            child: Row(
              children: [
                Text(sortLabel.tr(context), style: AppTextStyles.link),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right,
                    size: 16, color: AppColors.textGrey),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
