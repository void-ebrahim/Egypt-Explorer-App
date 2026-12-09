import 'package:flutter/material.dart';

import 'app_colors.dart';

/// All text styles used in the app.
/// The font family (Manrope) is set once in main.dart.
class AppTextStyles {
  AppTextStyles._();

  /// Small gold capital text above titles: "DISCOVER EGYPT", "YOUR ACCOUNT"...
  static const TextStyle overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: AppColors.gold,
  );

  /// Big screen title: "Explore", "Profile"...
  static const TextStyle pageTitle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: AppColors.navy,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textGrey,
  );

  static const TextStyle searchHint = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textGrey,
  );

  static const TextStyle input = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
  );

  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );

  static const TextStyle chip = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
  );

  /// Section titles: "Categories", "Popular places"...
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    color: AppColors.navy,
  );

  /// Smaller section title used in Explore ("18 experiences").
  static const TextStyle sectionTitleSmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );

  /// Grey capital labels inside lists: "TRAVEL", "VISITING ORDER"...
  static const TextStyle listHeader = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: AppColors.textGrey,
  );

  static const TextStyle link = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textGrey,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );

  static const TextStyle itemTitle = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.5,
    color: AppColors.navy,
  );

  static const TextStyle small = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textGrey,
  );

  static const TextStyle price = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.navy,
  );

  static const TextStyle tiny = TextStyle(
    fontSize: 9,
    fontWeight: FontWeight.w500,
    color: AppColors.textGrey,
  );

  static const TextStyle badge = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );

  static const TextStyle navLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
  );
}
