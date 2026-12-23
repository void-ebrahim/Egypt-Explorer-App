import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_navigation.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/trip.dart';
import '../../models/trip_date_groups.dart';
import '../../services/trip_service.dart';
import '../../widgets/common.dart';
import '../../widgets/sub_page.dart';
import '../trip/trip_result_screen.dart';

/// Profile > My trips: the saved itineraries.
class MyTripsScreen extends StatefulWidget {
  final Future<List<Trip>> Function()? loadTrips;

  const MyTripsScreen({super.key, this.loadTrips});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  List<Trip> _trips = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final trips =
          await (widget.loadTrips ?? TripService.instance.fetchSavedTrips)();
      if (mounted) setState(() => _trips = trips);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load your trips.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openTrip(Trip trip) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => TripResultScreen(trip: trip)));
    _load(); // the trip may have been deleted or unsaved
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
        overline: 'Travel'.tr(context),
        title: 'My trips'.tr(context),
        body: _buildBody());
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);
    if (_trips.isEmpty) {
      return Column(
        children: [
          Expanded(
            child: EmptyView(
              icon: Icons.map_outlined,
              title: 'No saved trips yet'.tr(context),
              message: 'Generate a trip and tap "Save trip" to keep it here.'
                  .tr(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: PrimaryButton(
              label: 'Plan a trip'.tr(context),
              icon: Icons.auto_awesome,
              onTap: () =>
                  AppNavigation.goToTab(context, AppNavigation.planTab),
            ),
          ),
        ],
      );
    }

    final groups = TripDateGroups.from(_trips);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        if (groups.upcoming.isNotEmpty) ...[
          _TripSectionTitle('Upcoming and current'.tr(context)),
          for (final trip in groups.upcoming) ...[
            _TripCard(trip: trip, onTap: () => _openTrip(trip)),
            const SizedBox(height: 12),
          ],
        ],
        if (groups.past.isNotEmpty) ...[
          if (groups.upcoming.isNotEmpty) const SizedBox(height: 12),
          _TripSectionTitle('Past'.tr(context)),
          for (final trip in groups.past) ...[
            _TripCard(trip: trip, onTap: () => _openTrip(trip)),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _TripSectionTitle extends StatelessWidget {
  final String title;

  const _TripSectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 10),
        child: Text(title, style: AppTextStyles.sectionTitle),
      );
}

/// Saved trip card: photo | title, days, travelers | total.
class _TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onTap;

  const _TripCard({required this.trip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final int stops =
        trip.tripDays.fold(0, (sum, day) => sum + day.stops.length);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                  width: 72, height: 72, child: AppImage(trip.coverImage)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trip.title, style: AppTextStyles.itemTitle),
                  const SizedBox(height: 4),
                  Text(
                      '${'${trip.days} days'.tr(context)} · '
                      '${'${trip.travelers} travelers'.tr(context)} · '
                      '${'$stops stops'.tr(context)}',
                      style: AppTextStyles.small),
                  const SizedBox(height: 6),
                  Text(Formatters.money(trip.totalCost),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
