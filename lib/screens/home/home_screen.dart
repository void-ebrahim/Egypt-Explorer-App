import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_navigation.dart';
import '../../core/place_localizations.dart';
import '../../core/app_text_styles.dart';
import '../../models/place.dart';
import '../../models/profile.dart';
import '../../services/place_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/common.dart';
import '../notifications/notifications_screen.dart';
import '../place/place_details_screen.dart';

/// The Home screen (tab 0).
///
///   HELLO, AHMED / Explore Egypt / bell
///   Search bar            -> opens Explore
///   AI PLANNER card       -> opens Plan Trip
///   Categories            -> opens Explore filtered by category
///   Popular places        -> horizontal list (from the database: is_popular = true)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Tile label -> category name in the database.
  static const List<_CategoryItem> _categoryItems = [
    _CategoryItem('Historical', 'History', Icons.photo_camera_outlined),
    _CategoryItem('Beaches', 'Beach', Icons.waves_rounded),
    _CategoryItem('Museums', 'Museum', Icons.confirmation_number_outlined),
    _CategoryItem('Nature', 'Nature', Icons.park_outlined),
    _CategoryItem('Adventure', 'Adventure', Icons.explore_outlined),
  ];

  List<Place> _popular = [];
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
      final places = await PlaceService.instance.fetchPlaces();
      if (!mounted) return;
      unawaited(
        ProfileService.instance.fetchNotifications().then<void>(
              (_) {},
              onError: (Object _, StackTrace __) {},
            ),
      );
      setState(() => _popular = places.where((p) => p.isPopular).toList());
    } catch (_) {
      if (!mounted) return;
      setState(() =>
          _error = 'Could not load places. Check your internet connection.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  void _openCategory(String category) {
    AppNavigation.exploreCategory.value = category;
    AppNavigation.goToTab(context, AppNavigation.exploreTab);
  }

  void _openExplore() {
    AppNavigation.exploreCategory.value = 'All';
    AppNavigation.goToTab(context, AppNavigation.exploreTab);
  }

  void _openNotifications() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const NotificationsScreen()));
  }

  void _openPlace(Place place) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: place)));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          children: [
            _buildHeader(),
            const SizedBox(height: 18),
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildPlannerCard(),
            const SizedBox(height: 26),
            _buildSectionTitle('Categories'.tr(context)),
            const SizedBox(height: 12),
            _buildCategories(),
            const SizedBox(height: 24),
            _buildSectionTitle('Popular places'.tr(context),
                actionLabel: 'See all'.tr(context), onAction: _openExplore),
            const SizedBox(height: 12),
            _buildPopularPlaces(),
          ],
        ),
      ),
    );
  }

  /// "HELLO, AHMED" + "Explore Egypt" + bell (with a dot when there are unread notifications).
  Widget _buildHeader() {
    return ValueListenableBuilder<Profile?>(
      valueListenable: ProfileService.instance.profile,
      builder: (context, profile, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: ProfileService.instance.hasUnread,
          builder: (context, hasUnread, _) => ScreenHeader(
            overline:
                '${'Hello'.tr(context)}, ${profile?.firstName ?? 'Traveler'.tr(context)}',
            title: 'Explore Egypt'.tr(context),
            trailing: CircleIconButton(
              icon: Icons.notifications_none_rounded,
              onTap: _openNotifications,
              showDot: hasUnread,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: _openExplore,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
              color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Icon(Icons.search, size: 20, color: AppColors.textGrey),
              SizedBox(width: 10),
              Expanded(
                  child: Text('Search places, cities, experiences'.tr(context),
                      style: AppTextStyles.searchHint)),
              Icon(Icons.tune, size: 20, color: AppColors.navy),
            ],
          ),
        ),
      ),
    );
  }

  /// Navy "AI PLANNER" card.
  Widget _buildPlannerCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => AppNavigation.goToTab(context, AppNavigation.planTab),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          decoration: BoxDecoration(
              color: AppColors.navy, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome,
                            size: 13, color: AppColors.gold),
                        SizedBox(width: 6),
                        Text('AI PLANNER'.tr(context),
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                                color: AppColors.gold)),
                      ],
                    ),
                    SizedBox(height: 14),
                    Text('Plan your perfect trip'.tr(context),
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white)),
                    SizedBox(height: 6),
                    Text('A personal itinerary in seconds'.tr(context),
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFB9C1CA))),
                    SizedBox(height: 18),
                    Row(
                      children: [
                        Text('Plan a trip'.tr(context),
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.gold)),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward,
                            size: 15, color: AppColors.gold),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.auto_awesome,
                    size: 24, color: AppColors.navy),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title,
      {String? actionLabel, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title.tr(context), style: AppTextStyles.sectionTitle),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                children: [
                  Text(actionLabel.tr(context),
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold)),
                  const Icon(Icons.chevron_right,
                      size: 16, color: AppColors.gold),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// 5 beige tiles: Historical, Beaches, Museums, Nature, Adventure.
  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final item in _categoryItems)
            GestureDetector(
              onTap: () => _openCategory(item.category),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: AppColors.beige,
                        borderRadius: BorderRadius.circular(12)),
                    child: Icon(item.icon, size: 20, color: AppColors.navy),
                  ),
                  const SizedBox(height: 8),
                  Text(item.label.tr(context),
                      style: AppTextStyles.tiny.copyWith(fontSize: 9.5)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Horizontal list of big photo cards.
  Widget _buildPopularPlaces() {
    if (_isLoading) return const SizedBox(height: 195, child: LoadingView());
    if (_error != null) {
      return SizedBox(
          height: 195, child: ErrorView(message: _error!, onRetry: _load));
    }

    return SizedBox(
      height: 195,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _popular.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) => _PopularPlaceCard(
          place: _popular[index],
          onTap: () => _openPlace(_popular[index]),
        ),
      ),
    );
  }
}

/// Data of one category tile.
class _CategoryItem {
  final String label; // text under the tile
  final String category; // category in the database
  final IconData icon;

  const _CategoryItem(this.label, this.category, this.icon);
}

/// Photo card with the name, location and rating written on the photo.
class _PopularPlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;

  const _PopularPlaceCard({required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 168,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(place.imagePath),

            // Dark gradient at the bottom so the white text is readable
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC0B1520)],
                  stops: [0.45, 1],
                ),
              ),
            ),

            Positioned(
                top: 10,
                right: 10,
                child: HeartButton(placeId: place.id, size: 28)),

            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(PlaceLocalizations.name(place, arabic: arabic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: AppColors.white),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                            PlaceLocalizations.location(place, arabic: arabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 13, color: AppColors.gold),
                      const SizedBox(width: 3),
                      Text(place.rating.toString(),
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
