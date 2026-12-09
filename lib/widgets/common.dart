import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../services/place_service.dart';

// =============================================================================
// Small reusable widgets used by many screens.
// =============================================================================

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

  const ScreenHeader({super.key, required this.overline, required this.title, this.trailing});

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
                Text(overline.toUpperCase(), style: AppTextStyles.overline),
                const SizedBox(height: 6),
                Text(title, style: AppTextStyles.pageTitle),
              ],
            ),
          ),
          if (trailing != null) Padding(padding: const EdgeInsets.only(bottom: 4), child: trailing!),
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

  const PrimaryButton({super.key, required this.label, this.icon, this.onTap, this.isLoading = false});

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

  const SecondaryButton({super.key, required this.label, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return _BaseButton(label: label, icon: icon, onTap: onTap, background: AppColors.beige);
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
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.navy),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19, color: AppColors.navy),
                    const SizedBox(width: 10),
                  ],
                  Text(label, style: AppTextStyles.button),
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
      decoration: BoxDecoration(color: fillColor, borderRadius: BorderRadius.circular(14)),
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
                hintText: hint,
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
            decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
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

/// Loading spinner in the middle of the screen.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(color: AppColors.gold));
  }
}

/// Message + "Try again" button (shown when loading fails).
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 40, color: AppColors.textGrey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: AppTextStyles.subtitle),
            const SizedBox(height: 16),
            SizedBox(width: 160, child: SecondaryButton(label: 'Try again', onTap: onRetry)),
          ],
        ),
      ),
    );
  }
}

/// Empty state: icon + title + text.
class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmptyView({super.key, required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(18)),
              child: Icon(icon, size: 28, color: AppColors.gold),
            ),
            const SizedBox(height: 14),
            Text(title, style: AppTextStyles.itemTitle),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: AppTextStyles.subtitle),
          ],
        ),
      ),
    );
  }
}

/// Shows a short message at the bottom of the screen.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: AppColors.navy,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
}

/// Bottom sheet with a list of options; returns the chosen one (or null).
/// Used for Language, Currency and Starting city.
Future<String?> showOptionsSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
  required String selected,
  Map<String, String> subtitles = const {},
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            const SizedBox(height: 16),
            Text(title, style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            for (final option in options)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(option, style: AppTextStyles.itemTitle),
                subtitle: subtitles[option] == null ? null : Text(subtitles[option]!, style: AppTextStyles.small),
                trailing: option == selected ? const Icon(Icons.check_rounded, color: AppColors.gold) : null,
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    ),
  );
}

/// The small grey bar at the top of bottom sheets.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
      ),
    );
  }
}
