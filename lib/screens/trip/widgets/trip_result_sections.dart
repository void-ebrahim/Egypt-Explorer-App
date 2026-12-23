import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_text_styles.dart';
import '../../../core/formatters.dart';
import '../../../core/place_localizations.dart';
import '../../../models/trip.dart';
import '../../../widgets/common.dart';

/// Summary card at the top of a generated or saved trip.
class TripHeroCard extends StatelessWidget {
  final Trip trip;

  const TripHeroCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 165,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(trip.coverImage),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xDD0B1520), Color(0x330B1520)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, size: 13, color: AppColors.gold),
                    SizedBox(width: 6),
                    Text('MADE FOR YOU',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: AppColors.gold)),
                  ],
                ),
                const SizedBox(height: 14),
                Text(trip.title,
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined,
                        size: 14, color: AppColors.white),
                    const SizedBox(width: 6),
                    Text(
                      '${trip.days} ${trip.days == 1 ? 'day' : 'days'} · '
                      '${trip.travelers} ${trip.travelers == 1 ? 'traveler' : 'travelers'}',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EST. TOTAL',
                      style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGrey)),
                  const SizedBox(height: 2),
                  Text(Formatters.money(trip.totalCost),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal day selector for the trip itinerary.
class TripDayTabs extends StatelessWidget {
  final List<TripDay> days;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const TripDayTabs({
    super.key,
    required this.days,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = days[index];
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              width: 86,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFBF5EA) : AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: isSelected ? AppColors.gold : AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DAY ${day.dayNumber}',
                      style: AppTextStyles.tiny.copyWith(fontSize: 8)),
                  const SizedBox(height: 2),
                  Text(day.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Day title, route shortcut, timeline, and budget estimate.
class TripDayContent extends StatelessWidget {
  final Trip trip;
  final TripDay day;
  final VoidCallback onOpenRoute;
  final ValueChanged<TripStop> onSelectStop;

  const TripDayContent({
    super.key,
    required this.trip,
    required this.day,
    required this.onOpenRoute,
    required this.onSelectStop,
  });

  @override
  Widget build(BuildContext context) {
    final date = trip.startDate.add(Duration(days: day.dayNumber - 1));
    final withinBudget = day.totalCost <= trip.budgetPerDay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DAY ${day.dayNumber} · ${Formatters.shortDate(date)}',
            style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFFB07A1E))),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
                child: Text(day.title,
                    style: AppTextStyles.pageTitle.copyWith(fontSize: 20))),
            GestureDetector(
              onTap: onOpenRoute,
              child: const Row(
                children: [
                  Icon(Icons.map_outlined, size: 16, color: Color(0xFFB07A1E)),
                  SizedBox(width: 4),
                  Text('Route',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB07A1E))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (int index = 0; index < day.stops.length; index++)
          _TimelineRow(
            stop: day.stops[index],
            number: index + 1,
            isLast: index == day.stops.length - 1,
            onTap: () => onSelectStop(day.stops[index]),
          ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
              color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Icon(Icons.attach_money_rounded,
                  size: 22, color: AppColors.gold),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DAY ${day.dayNumber} ESTIMATE',
                      style: AppTextStyles.tiny.copyWith(fontSize: 8)),
                  const SizedBox(height: 2),
                  Text(Formatters.money(day.totalCost),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy)),
                ],
              ),
              const Spacer(),
              Text(withinBudget ? 'Within budget' : 'Over budget',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color:
                          withinBudget ? AppColors.chipText : AppColors.red)),
              const SizedBox(width: 6),
              Icon(
                  withinBudget
                      ? Icons.check_rounded
                      : Icons.warning_amber_rounded,
                  size: 15,
                  color: withinBudget ? AppColors.chipText : AppColors.red),
            ],
          ),
        ),
      ],
    );
  }
}

/// Edit and save actions displayed below the selected itinerary day.
class TripResultActions extends StatelessWidget {
  final bool isSaved;
  final bool isSaving;
  final VoidCallback onEdit;
  final VoidCallback onToggleSave;

  const TripResultActions({
    super.key,
    required this.isSaved,
    required this.isSaving,
    required this.onEdit,
    required this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          Expanded(
              child: SecondaryButton(
                  label: 'Edit trip',
                  icon: Icons.edit_outlined,
                  onTap: onEdit)),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: isSaved ? 'Saved' : 'Save trip',
              icon: isSaved ? Icons.favorite : Icons.favorite_border,
              isLoading: isSaving,
              onTap: onToggleSave,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final TripStop stop;
  final int number;
  final bool isLast;
  final VoidCallback onTap;

  const _TimelineRow({
    required this.stop,
    required this.number,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 84,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 46,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(Formatters.time(stop.startTime),
                    style: AppTextStyles.tiny),
              ),
            ),
            SizedBox(
              width: 14,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: 0,
                    bottom: isLast ? 30 : 0,
                    child: Container(width: 1, color: AppColors.border),
                  ),
                  Positioned(
                    top: 34,
                    child: Container(
                      width: 14,
                      height: 14,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                          color: AppColors.navy, shape: BoxShape.circle),
                      child: Text('$number',
                          style: const TextStyle(
                              fontSize: 7.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                  width: 52, height: 52, child: AppImage(stop.place.imagePath)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(stop.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.itemTitle.copyWith(fontSize: 12.5)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: Color(0xFFB07A1E)),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                            PlaceLocalizations.location(
                              stop.place,
                              arabic: Localizations.localeOf(context)
                                      .languageCode ==
                                  'ar',
                            ).split(RegExp(r'[,،]')).first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFFB07A1E),
                                fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${Formatters.hours(stop.durationHours)} · '
                    '${stop.place.price == 0 ? 'Free' : Formatters.money(stop.place.price)}',
                    style: AppTextStyles.tiny,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 18),
              child: Icon(Icons.chevron_right, size: 20, color: AppColors.navy),
            ),
          ],
        ),
      ),
    );
  }
}
