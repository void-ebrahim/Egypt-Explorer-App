import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

/// Shared bottom navigation bar.
///
/// Index:  0 Home | 1 Explore | 2 Plan Trip | 3 AI Assistant | 4 Profile
/// "Plan Trip" is special: a gold circle in the middle.
/// The selected item is dark and has a small gold line above it.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              _buildItem(context, 0, Icons.home_outlined, 'Home'),
              _buildItem(context, 1, Icons.explore_outlined, 'Explore'),
              _buildCenterItem(context),
              _buildItem(context, 3, Icons.chat_bubble_outline, 'AI Assistant'),
              _buildItem(context, 4, Icons.person_outline, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  /// Small gold line above the selected item.
  Widget _indicator(bool visible) {
    return Container(
      width: 22,
      height: 3,
      decoration: BoxDecoration(
        color: visible ? AppColors.gold : Colors.transparent,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  /// A normal item: icon + label. Dark when selected, grey otherwise.
  Widget _buildItem(
      BuildContext context, int index, IconData icon, String label) {
    final bool isSelected = index == currentIndex;
    final Color color = isSelected ? AppColors.navy : AppColors.textGrey;

    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque, // whole area is tappable
        child: Column(
          children: [
            _indicator(isSelected),
            const Spacer(),
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label.tr(context),
              style: AppTextStyles.navLabel.copyWith(
                color: color,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  /// The middle "Plan Trip" item with the gold circle.
  Widget _buildCenterItem(BuildContext context) {
    final bool isSelected = currentIndex == 2;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(2),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Color(0x40D9A13B),
                      blurRadius: 8,
                      offset: Offset(0, 3)),
                ],
              ),
              child: const Icon(Icons.auto_awesome,
                  size: 20, color: AppColors.navy),
            ),
            const SizedBox(height: 3),
            Text(
              'Plan Trip'.tr(context),
              style: AppTextStyles.navLabel.copyWith(
                color: isSelected ? AppColors.navy : AppColors.textGrey,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
