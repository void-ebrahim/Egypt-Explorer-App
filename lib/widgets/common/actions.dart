import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';

/// Round beige button with an icon (back, menu, bell, settings, map...).
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color background;
  final Color iconColor;
  final bool showDot; // small gold dot (unread notifications)

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 42,
    this.background = AppColors.beige,
    this.iconColor = AppColors.navy,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: size * 0.48, color: iconColor),
            if (showDot)
              Positioned(
                top: size * 0.24,
                right: size * 0.26,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: background, width: 1.2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Overline + big title (+ optional button on the right).
///   HELLO, AHMED
///   Explore Egypt                 (🔔)
class ScreenHeader extends StatelessWidget {
  final String overline;
  final String title;
  final Widget? trailing;

  const ScreenHeader(
      {super.key, required this.overline, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(overline.tr(context).toUpperCase(),
                    style: AppTextStyles.overline),
                const SizedBox(height: 6),
                Text(title.tr(context), style: AppTextStyles.pageTitle),
              ],
            ),
          ),
          if (trailing != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 4), child: trailing!),
        ],
      ),
    );
  }
}

/// Main gold button ("Generate my trip", "Sign in"...). Shows a spinner while [isLoading].
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isLoading;

  const PrimaryButton(
      {super.key,
      required this.label,
      this.icon,
      this.onTap,
      this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return _BaseButton(
      label: label,
      icon: icon,
      onTap: isLoading ? null : onTap,
      isLoading: isLoading,
      background: AppColors.gold,
    );
  }
}

/// Beige button ("Edit trip", "Sign in to another account"...).
class SecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  const SecondaryButton(
      {super.key, required this.label, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return _BaseButton(
        label: label, icon: icon, onTap: onTap, background: AppColors.beige);
  }
}

class _BaseButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color background;

  const _BaseButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.background,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: background, borderRadius: BorderRadius.circular(14)),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.4, color: AppColors.navy),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19, color: AppColors.navy),
                    const SizedBox(width: 10),
                  ],
                  Text(label.tr(context), style: AppTextStyles.button),
                ],
              ),
      ),
    );
  }
}

/// White (or beige) rounded text field with an icon on the left.
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType keyboardType;
  final Color fillColor;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.fillColor = AppColors.white,
    this.suffix,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
          color: fillColor, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              keyboardType: keyboardType,
              onChanged: onChanged,
              style: AppTextStyles.input,
              cursorColor: AppColors.gold,
              decoration: InputDecoration(
                hintText: hint.tr(context),
                hintStyle: AppTextStyles.searchHint,
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (suffix != null) suffix!,
        ],
      ),
    );
  }
}
