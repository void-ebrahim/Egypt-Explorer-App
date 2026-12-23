import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../core/place_localizations.dart';
import '../../models/place.dart';
import '../../widgets/app_map.dart';
import '../../widgets/common.dart';
import '../place/place_details_screen.dart';

/// Map with a pin for each place.
/// Opened from: Explore (map button), AI chat ("View on map"), Place details.
/// Tap a pin -> a small card of the place appears at the bottom.
class PlacesMapScreen extends StatefulWidget {
  final String title;
  final List<Place> places;

  const PlacesMapScreen({super.key, required this.title, required this.places});

  @override
  State<PlacesMapScreen> createState() => _PlacesMapScreenState();
}

class _PlacesMapScreenState extends State<PlacesMapScreen> {
  final MapController _mapController = MapController();
  Place? _selected; // the place whose card is shown

  @override
  void initState() {
    super.initState();
    if (widget.places.length == 1) _selected = widget.places.first;
  }

  List<MapPin> get _pins => [
        for (final place in widget.places)
          MapPin(
            point: LatLng(place.lat, place.lng),
            onTap: () => setState(() => _selected = place),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    const EdgeInsets padding = EdgeInsets.fromLTRB(50, 120, 50, 180);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
              child: AppMap(
                  controller: _mapController,
                  pins: _pins,
                  fitPadding: padding)),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    CircleIconButton(
                        icon: Icons.arrow_back,
                        background: AppColors.white,
                        onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Color(0x14000000), blurRadius: 10)
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(widget.title, style: AppTextStyles.label),
                            const SizedBox(height: 2),
                            Text(
                                AppStrings.text(
                                    context,
                                    widget.places.length == 1
                                        ? '1 place'
                                        : '${widget.places.length} places'),
                                style: AppTextStyles.tiny),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    CircleIconButton(
                      icon: Icons.my_location,
                      background: AppColors.white,
                      onTap: () =>
                          AppMap.fitPins(_mapController, _pins, padding),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_selected != null)
            Positioned(
                left: 16,
                right: 16,
                bottom: 24,
                child: SafeArea(child: _buildPlaceCard(_selected!))),
        ],
      ),
    );
  }

  /// Small white card of the selected place.
  Widget _buildPlaceCard(Place place) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: place))),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                color: Color(0x22000000), blurRadius: 14, offset: Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                  width: 64, height: 64, child: AppImage(place.imagePath)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(PlaceLocalizations.name(place, arabic: arabic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.itemTitle),
                  const SizedBox(height: 4),
                  Text(PlaceLocalizations.location(place, arabic: arabic),
                      style: AppTextStyles.small),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: AppColors.gold),
                      const SizedBox(width: 2),
                      Text(
                          '${place.rating}  ·  ${place.price == 0 ? 'Free'.tr(context) : Formatters.money(place.price)}',
                          style: AppTextStyles.small),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.navy),
          ],
        ),
      ),
    );
  }
}
