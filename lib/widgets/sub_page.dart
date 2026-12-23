import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'common.dart';

/// Layout shared by the extra pages (My trips, Favorites, Notifications):
///   (←)
///   OVERLINE
///   Title                      [trailing]
///   body...
class SubPage extends StatelessWidget {
  final String overline;
  final String title;
  final Widget body;
  final Widget? trailing;

  const SubPage(
      {super.key,
      required this.overline,
      required this.title,
      required this.body,
      this.trailing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: CircleIconButton(
                  icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
            ),
            ScreenHeader(overline: overline, title: title, trailing: trailing),
            const SizedBox(height: 16),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
