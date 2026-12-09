import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_navigation.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/trip.dart';
import '../../services/trip_service.dart';
import '../../widgets/common.dart';
import '../place/place_details_screen.dart';
import '../route/route_map_screen.dart';

/// Shows a generated (or saved) trip.
///
///   Hero card (title, days, travelers, total)
///   Day tabs  (DAY 1 Cairo | DAY 2 ... )
///   Timeline of the selected day + "Route" link
///   Day estimate + budget check
///   [Edit trip]  [Save trip]
class TripResultScreen extends StatefulWidget {
  final Trip trip;

  const TripResultScreen({super.key, required this.trip});

  @override
  State<TripResultScreen> createState() => _TripResultScreenState();
}

class _TripResultScreenState extends State<TripResultScreen> {
  int _selectedDay = 0; // index in trip.tripDays
  bool _isSaving = false;

  Trip get _trip => widget.trip;

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// Save / unsave the trip (it then appears in Profile > My trips).
  Future<void> _toggleSave() async {
    setState(() => _isSaving = true);
    try {
      await TripService.instance.setSaved(_trip, !_trip.isSaved);
      if (mounted) showMessage(context, _trip.isSaved ? 'Trip saved to My trips' : 'Trip removed from My trips');
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save the trip. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// Goes back to the Plan Trip form, filled with this trip's values.
  void _editTrip() {
    AppNavigation.tripToEdit.value = _trip;
    AppNavigation.goToTab(context, AppNavigation.planTab);
  }

  void _openRoute(TripDay day) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => RouteMapScreen(day: day)))
        .then((_) => setState(() {})); // the order may have changed
  }

  Future<void> _showMenu() async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.map_outlined, color: AppColors.navy),
                title: const Text('View today\'s route', style: AppTextStyles.itemTitle),
                onTap: () => Navigator.pop(context, 'route'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.red),
                title: Text('Delete trip', style: AppTextStyles.itemTitle.copyWith(color: AppColors.red)),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (action == 'route' && _trip.tripDays.isNotEmpty) _openRoute(_trip.tripDays[_selectedDay]);
    if (action == 'delete') {
      await TripService.instance.deleteTrip(_trip.id);
      if (mounted) Navigator.pop(context, true); // true = "something changed"
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _trip.tripDays.isEmpty
                  ? const EmptyView(
                      icon: Icons.event_busy_outlined,
                      title: 'No stops found',
                      message: 'Try a bigger budget or another destination.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      children: [
                        _buildHeroCard(),
                        const SizedBox(height: 16),
                        _buildDayTabs(),
                        const SizedBox(height: 20),
                        _buildDayContent(_trip.tripDays[_selectedDay]),
                      ],
                    ),
            ),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleIconButton(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
          CircleIconButton(icon: Icons.menu_rounded, onTap: _showMenu),
        ],
      ),
    );
  }

  /// Photo card: MADE FOR YOU / Cairo to Luxor / 3 days · 2 travelers / EST. TOTAL.
  Widget _buildHeroCard() {
    return Container(
      height: 165,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(_trip.coverImage),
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
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.gold)),
                  ],
                ),
                const SizedBox(height: 14),
                Text(_trip.title,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.white)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined, size: 14, color: AppColors.white),
                    const SizedBox(width: 6),
                    Text(
                      '${_trip.days} ${_trip.days == 1 ? 'day' : 'days'} · '
                      '${_trip.travelers} ${_trip.travelers == 1 ? 'traveler' : 'travelers'}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.white),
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
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EST. TOTAL', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: AppColors.textGrey)),
                  const SizedBox(height: 2),
                  Text(Formatters.money(_trip.totalCost),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.navy)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// DAY 1 Cairo | DAY 2 Old Cairo | DAY 3 Luxor
  Widget _buildDayTabs() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _trip.tripDays.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final TripDay day = _trip.tripDays[index];
          final bool isSelected = index == _selectedDay;
          return GestureDetector(
            onTap: () => setState(() => _selectedDay = index),
            child: Container(
              width: 86,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFBF5EA) : AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? AppColors.gold : AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DAY ${day.dayNumber}', style: AppTextStyles.tiny.copyWith(fontSize: 8)),
                  const SizedBox(height: 2),
                  Text(day.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.navy)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDayContent(TripDay day) {
    final DateTime date = _trip.startDate.add(Duration(days: day.dayNumber - 1));
    final bool withinBudget = day.totalCost <= _trip.budgetPerDay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DAY ${day.dayNumber} · ${Formatters.shortDate(date)}',
            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFFB07A1E))),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: Text(day.title, style: AppTextStyles.pageTitle.copyWith(fontSize: 20))),
            GestureDetector(
              onTap: () => _openRoute(day),
              child: const Row(
                children: [
                  Icon(Icons.map_outlined, size: 16, color: Color(0xFFB07A1E)),
                  SizedBox(width: 4),
                  Text('Route', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFB07A1E))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Timeline
        for (int i = 0; i < day.stops.length; i++)
          _TimelineRow(
            stop: day.stops[i],
            number: i + 1,
            isLast: i == day.stops.length - 1,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: day.stops[i].place))),
          ),
        const SizedBox(height: 14),

        // Day estimate
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Icon(Icons.attach_money_rounded, size: 22, color: AppColors.gold),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DAY ${day.dayNumber} ESTIMATE', style: AppTextStyles.tiny.copyWith(fontSize: 8)),
                  const SizedBox(height: 2),
                  Text(Formatters.money(day.totalCost),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.navy)),
                ],
              ),
              const Spacer(),
              Text(withinBudget ? 'Within budget' : 'Over budget',
                  style: TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w600, color: withinBudget ? AppColors.chipText : AppColors.red)),
              const SizedBox(width: 6),
              Icon(withinBudget ? Icons.check_rounded : Icons.warning_amber_rounded,
                  size: 15, color: withinBudget ? AppColors.chipText : AppColors.red),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          Expanded(child: SecondaryButton(label: 'Edit trip', icon: Icons.edit_outlined, onTap: _editTrip)),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: _trip.isSaved ? 'Saved' : 'Save trip',
              icon: _trip.isSaved ? Icons.favorite : Icons.favorite_border,
              isLoading: _isSaving,
              onTap: _toggleSave,
            ),
          ),
        ],
      ),
    );
  }
}

/// One row of the timeline:  time | (1) | photo | name / location / hrs · price | >
class _TimelineRow extends StatelessWidget {
  final TripStop stop;
  final int number;
  final bool isLast;
  final VoidCallback onTap;

  const _TimelineRow({required this.stop, required this.number, required this.isLast, required this.onTap});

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
            // Time
            SizedBox(
              width: 46,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(Formatters.time(stop.startTime), style: AppTextStyles.tiny),
              ),
            ),

            // Vertical line + numbered dot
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
                      decoration: const BoxDecoration(color: AppColors.navy, shape: BoxShape.circle),
                      child: Text('$number',
                          style: const TextStyle(fontSize: 7.5, fontWeight: FontWeight.w800, color: AppColors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Photo
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(width: 52, height: 52, child: AppImage(stop.place.imagePath)),
            ),
            const SizedBox(width: 12),

            // Texts
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(stop.displayName,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.itemTitle.copyWith(fontSize: 12.5)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFFB07A1E)),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(stop.place.location.split(',').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, color: Color(0xFFB07A1E), fontWeight: FontWeight.w500)),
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
