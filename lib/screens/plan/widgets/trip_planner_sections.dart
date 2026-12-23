import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../core/app_text_styles.dart';
import '../../../core/formatters.dart';
import '../../../widgets/common.dart';

/// Introductory heading for the trip planner.
class TripPlannerHeader extends StatelessWidget {
  const TripPlannerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.auto_awesome,
                  size: 22, color: AppColors.gold),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('POWERED BY AI'.tr(context),
                    style: AppTextStyles.overline),
                const SizedBox(height: 2),
                Text('Plan your trip'.tr(context),
                    style: AppTextStyles.pageTitle),
              ],
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 56, top: 6),
          child: Text(
              "Tell us what you love. We'll handle the details.".tr(context),
              style: AppTextStyles.small),
        ),
      ],
    );
  }
}

/// Destination, duration, budget, traveler, and starting-city inputs.
class TripPlannerForm extends StatelessWidget {
  final TextEditingController destinationController;
  final TextEditingController budgetController;
  final int days;
  final int travelers;
  final String startCity;
  final VoidCallback onDecreaseDays;
  final VoidCallback onIncreaseDays;
  final VoidCallback onDecreaseTravelers;
  final VoidCallback onIncreaseTravelers;
  final VoidCallback onPickStartCity;
  final ValueChanged<String> onBudgetChanged;

  const TripPlannerForm({
    super.key,
    required this.destinationController,
    required this.budgetController,
    required this.days,
    required this.travelers,
    required this.startCity,
    required this.onDecreaseDays,
    required this.onIncreaseDays,
    required this.onDecreaseTravelers,
    required this.onIncreaseTravelers,
    required this.onPickStartCity,
    required this.onBudgetChanged,
  });

  int get _budget =>
      int.tryParse(budgetController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
      0;

  @override
  Widget build(BuildContext context) {
    final perDay = days == 0 ? 0 : (_budget / days).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.beige, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Where do you want to go?'.tr(context),
              style: AppTextStyles.label),
          const SizedBox(height: 10),
          AppTextField(
            controller: destinationController,
            hint: 'Cairo & Luxor',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 18),
          Text('Trip duration'.tr(context), style: AppTextStyles.label),
          const SizedBox(height: 10),
          Row(
            children: [
              TripPlannerStepButton(
                  icon: Icons.remove, onTap: days > 1 ? onDecreaseDays : null),
              Expanded(
                child: Column(
                  children: [
                    Text(
                        AppStrings.text(
                            context, days == 1 ? '1 day' : '$days days'),
                        style: AppTextStyles.itemTitle),
                    const SizedBox(height: 2),
                    Text(
                        AppStrings.text(context,
                            days - 1 == 1 ? '1 night' : '${days - 1} nights'),
                        style: AppTextStyles.tiny),
                  ],
                ),
              ),
              TripPlannerStepButton(
                  icon: Icons.add, onTap: days < 14 ? onIncreaseDays : null),
            ],
          ),
          const SizedBox(height: 18),
          Text('Your total budget'.tr(context), style: AppTextStyles.label),
          const SizedBox(height: 10),
          AppTextField(
            controller: budgetController,
            hint: '15,000',
            icon: Icons.account_balance_wallet_outlined,
            keyboardType: TextInputType.number,
            onChanged: onBudgetChanged,
            suffix: const Text('EGP',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text('≈ ${Formatters.number(perDay)} EGP per day',
                style: AppTextStyles.tiny),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Travelers'.tr(context), style: AppTextStyles.label),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          TripPlannerStepButton(
                              icon: Icons.remove,
                              onTap:
                                  travelers > 1 ? onDecreaseTravelers : null),
                          const Spacer(),
                          const Icon(Icons.people_outline,
                              size: 18, color: AppColors.navy),
                          const SizedBox(width: 6),
                          Text('$travelers', style: AppTextStyles.itemTitle),
                          const Spacer(),
                          TripPlannerStepButton(
                              icon: Icons.add,
                              onTap:
                                  travelers < 20 ? onIncreaseTravelers : null),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Starting city'.tr(context),
                        style: AppTextStyles.label),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: onPickStartCity,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          children: [
                            const Icon(Icons.my_location,
                                size: 18, color: AppColors.gold),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(startCity.tr(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.input),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Multi-select interests for generated itineraries.
class TripPlannerInterestPicker extends StatelessWidget {
  final List<String> interests;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  const TripPlannerInterestPicker({
    super.key,
    required this.interests,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final interest in interests)
          GestureDetector(
            onTap: () => onToggle(interest),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected.contains(interest)
                    ? AppColors.navy
                    : AppColors.beige,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected.contains(interest)) ...[
                    const Icon(Icons.check, size: 14, color: AppColors.white),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    interest.tr(context),
                    style: AppTextStyles.chip.copyWith(
                      color: selected.contains(interest)
                          ? AppColors.white
                          : AppColors.chipText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Short explanation of how generated routes are planned.
class TripPlannerSmartPlanningInfo extends StatelessWidget {
  const TripPlannerSmartPlanningInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_outlined,
              size: 20, color: AppColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Smart planning'.tr(context),
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy)),
                const SizedBox(height: 2),
                Text(
                    'Your route adapts to opening hours, distance, and budget.'
                        .tr(context),
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.chipText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TripPlannerStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const TripPlannerStepButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap == null) return;
        HapticFeedback.selectionClick();
        onTap!();
      },
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
            color: AppColors.white, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon,
            size: 18, color: onTap == null ? AppColors.border : AppColors.navy),
      ),
    );
  }
}
