import 'package:flutter/material.dart';

import '../../models/place.dart';
import '../../services/place_service.dart';
import '../../widgets/common.dart';
import '../../widgets/place_card.dart';
import '../../widgets/sub_page.dart';
import '../place/place_details_screen.dart';

/// Profile > Favorites: every place the user loved.
/// Listens to the favorites, so removing a heart removes the card at once.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final PlaceService _service = PlaceService.instance;
  List<Place> _places = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final places = await _service.fetchPlaces();
      if (!mounted) return;
      setState(() => _places = places);
    } catch (_) {
      if (mounted) showMessage(context, 'Could not load places.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      overline: 'Travel',
      title: 'Favorites',
      body: _isLoading
          ? const LoadingView()
          : ValueListenableBuilder<Set<int>>(
              valueListenable: _service.favoriteIds,
              builder: (context, favoriteIds, _) {
                final favorites =
                    _places.where((p) => favoriteIds.contains(p.id)).toList();
                if (favorites.isEmpty) {
                  return const EmptyView(
                    icon: Icons.favorite_border,
                    title: 'No favorites yet',
                    message: 'Tap the heart on any place to save it here.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: favorites.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) => PlaceCard(
                    place: favorites[index],
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                PlaceDetailsScreen(place: favorites[index]))),
                  ),
                );
              },
            ),
    );
  }
}
