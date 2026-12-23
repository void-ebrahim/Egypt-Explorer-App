import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_navigation.dart';
import '../../core/place_localizations.dart';
import '../../models/place.dart';
import '../../services/place_service.dart';
import '../../widgets/common.dart';
import '../../widgets/place_card.dart';
import '../map/places_map_screen.dart';
import '../place/place_details_screen.dart';
import 'widgets/category_chips.dart';
import 'widgets/explore_header.dart';
import 'widgets/explore_search_bar.dart';
import 'widgets/results_header.dart';

/// The Explore screen (tab 1).
///
/// Layout (top -> bottom):
///   1. ExploreHeader      -> "DISCOVER EGYPT" + "Explore" + map button
///   2. ExploreSearchBar   -> search field + filter icon (category filter)
///   3. CategoryChips      -> All / Cairo / Luxor / Aswan / Red Sea
///   4. ResultsHeader      -> "24 experiences" + sort button
///   5. List of PlaceCard
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // ---------------------------------------------------------------------------
  // STATE (the data this screen remembers)
  // ---------------------------------------------------------------------------
  final PlaceService _service = PlaceService.instance;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _cities = const [
    'All',
    'Cairo',
    'Luxor',
    'Aswan',
    'Red Sea'
  ];
  final List<String> _sortOptions = const [
    'Recommended',
    'Top rated',
    'Lowest price'
  ];
  final List<String> _categories = const [
    'All',
    'History',
    'Culture',
    'Museum',
    'Nature',
    'Beach',
    'Adventure',
    'Food'
  ];

  List<Place> _allPlaces = []; // everything that came from the database
  bool _isLoading = true;
  String? _error;
  String _selectedCity = 'All'; // which chip is selected
  String _searchText = ''; // what the user typed
  String _sortBy = 'Recommended';

  // ---------------------------------------------------------------------------
  // LIFECYCLE
  // ---------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _loadPlaces();
    // Home category tiles change this value -> rebuild the list.
    AppNavigation.exploreCategory.addListener(_onCategoryChanged);
  }

  @override
  void dispose() {
    AppNavigation.exploreCategory.removeListener(_onCategoryChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onCategoryChanged() => setState(() {});

  // ---------------------------------------------------------------------------
  // LOGIC
  // ---------------------------------------------------------------------------

  /// Step 1: ask the service for the places, then refresh the UI.
  Future<void> _loadPlaces() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final places = await _service.fetchPlaces();
      if (!mounted) return;
      setState(() => _allPlaces = places);
    } catch (_) {
      if (!mounted) return;
      setState(() =>
          _error = 'Could not load places. Check your internet connection.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Step 2: decide which cards to show.
  /// A card is shown only if it matches the city chip AND the category filter AND the search text.
  List<Place> get _visiblePlaces {
    final String query = _searchText.toLowerCase().trim();
    final String category = AppNavigation.exploreCategory.value;
    final List<Place> result = [];

    for (final place in _allPlaces) {
      final bool matchesCity =
          _selectedCity == 'All' || place.city == _selectedCity;
      final bool matchesCategory =
          category == 'All' || place.category == category;
      final bool matchesSearch = PlaceLocalizations.matchesQuery(place, query);

      if (matchesCity && matchesCategory && matchesSearch) result.add(place);
    }

    // Step 3: sort
    if (_sortBy == 'Top rated') {
      result.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortBy == 'Lowest price') {
      result.sort((a, b) => a.price.compareTo(b.price));
    } else {
      // Recommended: popular places first, then by rating
      result.sort((a, b) {
        if (a.isPopular != b.isPopular) return a.isPopular ? -1 : 1;
        return b.rating.compareTo(a.rating);
      });
    }
    return result;
  }

  Future<void> _onFilterTap() async {
    final String? chosen = await showOptionsSheet(
      context,
      title: 'Filter by category'.tr(context),
      options: _categories,
      selected: AppNavigation.exploreCategory.value,
    );
    if (chosen != null) AppNavigation.exploreCategory.value = chosen;
  }

  Future<void> _onSortTap() async {
    final String? chosen = await showOptionsSheet(
      context,
      title: 'Sort by'.tr(context),
      options: _sortOptions,
      selected: _sortBy,
    );
    if (chosen != null) setState(() => _sortBy = chosen);
  }

  void _openMap(List<Place> places) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PlacesMapScreen(title: 'Explore map'.tr(context), places: places),
        ));
  }

  void _openDetails(Place place) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: place)));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final visible = _visiblePlaces;
    final String category = AppNavigation.exploreCategory.value;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Fixed top part ----------
          const SizedBox(height: 12),
          ExploreHeader(onMapTap: () => _openMap(visible)),
          const SizedBox(height: 18),
          ExploreSearchBar(
            controller: _searchController,
            onChanged: (text) => setState(() => _searchText = text),
            onFilterTap: _onFilterTap,
            isFilterActive: category != 'All',
          ),
          const SizedBox(height: 16),
          CategoryChips(
            categories: _cities,
            selectedCategory: _selectedCity,
            onSelected: (city) => setState(() => _selectedCity = city),
          ),
          if (category != 'All') _buildActiveFilter(category),
          const SizedBox(height: 18),
          ResultsHeader(
              count: visible.length, sortLabel: _sortBy, onSortTap: _onSortTap),
          const SizedBox(height: 10),

          // ---------- Scrollable list ----------
          Expanded(child: _buildList(visible)),
        ],
      ),
    );
  }

  /// "Category: Beach ✕" (shown only when a category filter is active).
  Widget _buildActiveFilter(String category) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: GestureDetector(
        onTap: () => AppNavigation.exploreCategory.value = 'All',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${'Category:'.tr(context)} ${category.tr(context)}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy)),
              const SizedBox(width: 6),
              const Icon(Icons.close_rounded, size: 14, color: AppColors.navy),
            ],
          ),
        ),
      ),
    );
  }

  /// Shows: loading spinner -> error -> empty message -> or the list of cards.
  Widget _buildList(List<Place> places) {
    if (_isLoading) return const LoadingView();
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadPlaces);
    }
    if (places.isEmpty) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No experiences found'.tr(context),
        message: 'Try another city, category or search word.'.tr(context),
      );
    }

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: () async {
        final fresh = await _service.fetchPlaces(refresh: true);
        if (mounted) setState(() => _allPlaces = fresh);
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: places.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final place = places[index];
          return PlaceCard(place: place, onTap: () => _openDetails(place));
        },
      ),
    );
  }
}
