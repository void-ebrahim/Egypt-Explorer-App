import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import 'actions.dart';

/// Loading spinner in the middle of the screen.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
        child: CircularProgressIndicator(color: AppColors.gold));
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
            const Icon(Icons.wifi_off_rounded,
                size: 40, color: AppColors.textGrey),
            const SizedBox(height: 12),
            Text(message.tr(context),
                textAlign: TextAlign.center, style: AppTextStyles.subtitle),
            const SizedBox(height: 16),
            SizedBox(
                width: 160,
                child: SecondaryButton(label: 'Try again', onTap: onRetry)),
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

  const EmptyView(
      {super.key,
      required this.icon,
      required this.title,
      required this.message});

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
              decoration: BoxDecoration(
                  color: AppColors.beige,
                  borderRadius: BorderRadius.circular(18)),
              child: Icon(icon, size: 28, color: AppColors.gold),
            ),
            const SizedBox(height: 14),
            Text(title.tr(context), style: AppTextStyles.itemTitle),
            const SizedBox(height: 6),
            Text(message.tr(context),
                textAlign: TextAlign.center, style: AppTextStyles.subtitle),
          ],
        ),
      ),
    );
  }
}
