import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../core/place_localizations.dart';
import '../../models/place.dart';
import '../../services/place_service.dart';
import '../../widgets/common.dart';
import '../map/places_map_screen.dart';

/// Details of one place (opened by tapping any place card).
/// Extra page needed so the cards / timeline items lead somewhere.
class PlaceDetailsScreen extends StatefulWidget {
  final Place place;

  const PlaceDetailsScreen({super.key, required this.place});

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  bool _isVisited = false;
  bool _isBusy = true;

  Place get _place => widget.place;

  @override
  void initState() {
    super.initState();
    _loadVisited();
  }

  Future<void> _loadVisited() async {
    try {
      final visited = await PlaceService.instance.isVisited(_place.id);
      if (mounted) setState(() => _isVisited = visited);
    } catch (_) {
      // not important: the button simply shows "I've been here"
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// "I've been here" -> counts in Profile > Places visited.
  Future<void> _toggleVisited() async {
    setState(() => _isBusy = true);
    try {
      await PlaceService.instance.setVisited(_place.id, !_isVisited);
      if (!mounted) return;
      setState(() => _isVisited = !_isVisited);
      if (mounted) {
        showMessage(
            context,
            _isVisited
                ? 'Added to your visited places'
                : 'Removed from visited places');
      }
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildPhoto(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          PlaceLocalizations.category(_place, arabic: arabic)
                              .toUpperCase(),
                          style: AppTextStyles.overline),
                      const SizedBox(height: 6),
                      Text(PlaceLocalizations.name(_place, arabic: arabic),
                          style:
                              AppTextStyles.pageTitle.copyWith(fontSize: 24)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 15, color: AppColors.textGrey),
                          const SizedBox(width: 4),
                          Text(
                              PlaceLocalizations.location(_place,
                                  arabic: arabic),
                              style:
                                  AppTextStyles.small.copyWith(fontSize: 12)),
                          const SizedBox(width: 14),
                          const Icon(Icons.star_rounded,
                              size: 16, color: AppColors.gold),
                          const SizedBox(width: 3),
                          Text(_place.rating.toString(),
                              style: AppTextStyles.small.copyWith(
                                  fontSize: 12, color: AppColors.navy)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _InfoTile(
                              icon: Icons.confirmation_number_outlined,
                              label: 'Ticket'.tr(context),
                              value: _place.price == 0
                                  ? 'Free'
                                  : Formatters.money(_place.price)),
                          const SizedBox(width: 10),
                          _InfoTile(
                              icon: Icons.schedule,
                              label: 'Duration'.tr(context),
                              value: Formatters.hours(_place.durationHours)),
                          const SizedBox(width: 10),
                          _InfoTile(
                              icon: Icons.door_front_door_outlined,
                              label: 'Open'.tr(context),
                              value:
                                  '${_place.openTime} - ${_place.closeTime}'),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text('About'.tr(context),
                          style: AppTextStyles.sectionTitle),
                      const SizedBox(height: 8),
                      Text(
                          PlaceLocalizations.description(_place,
                              arabic: arabic),
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.chipText)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'View on map'.tr(context),
                      icon: Icons.map_outlined,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlacesMapScreen(
                                title: _place.name, places: [_place]),
                          )),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: _isVisited
                          ? 'Visited'.tr(context)
                          : "I've been here".tr(context),
                      icon: _isVisited
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      isLoading: _isBusy,
                      onTap: _toggleVisited,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(_place.imagePath),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.topCenter,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleIconButton(
                        icon: Icons.arrow_back,
                        background: AppColors.white,
                        onTap: () => Navigator.pop(context)),
                    HeartButton(placeId: _place.id, size: 42),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Beige tile: icon + small label + value.
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.gold),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyles.tiny),
            const SizedBox(height: 2),
            Text(value,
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
  }
}
