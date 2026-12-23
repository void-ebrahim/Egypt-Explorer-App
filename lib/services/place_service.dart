import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/place.dart';

/// Places, favorites and visited places.
///
/// Favorites are kept in a ValueNotifier: when a heart is tapped on ANY screen,
/// every other screen that shows that place updates automatically.
class PlaceService {
  PlaceService._();
  static final PlaceService instance = PlaceService._();

  final SupabaseClient _db = Supabase.instance.client;

  List<Place> _places = []; // loaded once, then reused (places rarely change)

  /// IDs of the places the user loved ❤
  final ValueNotifier<Set<int>> favoriteIds = ValueNotifier<Set<int>>({});

  // ---------------------------------------------------------------------------
  // Places
  // ---------------------------------------------------------------------------

  /// SELECT * FROM places ORDER BY rating DESC
  Future<List<Place>> fetchPlaces({bool refresh = false}) async {
    if (_places.isNotEmpty && !refresh) return _places;

    final List<dynamic> rows =
        await _db.from('places').select().order('rating', ascending: false);
    _places =
        rows.map((row) => Place.fromJson(row as Map<String, dynamic>)).toList();
    return _places;
  }

  /// Finds a place in the loaded list (null if not found).
  Place? findById(int id) {
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Favorites
  // ---------------------------------------------------------------------------

  /// Loads the user's favorite IDs (called after sign in).
  Future<void> loadFavorites() async {
    final List<dynamic> rows = await _db.from('favorites').select('place_id');
    favoriteIds.value = rows.map((row) => row['place_id'] as int).toSet();
  }

  bool isFavorite(int placeId) => favoriteIds.value.contains(placeId);

  /// Adds or removes a favorite.
  /// 1. Update the UI immediately (feels fast).
  /// 2. Save in the database.
  /// 3. If saving fails, undo the change.
  Future<void> toggleFavorite(int placeId) async {
    final bool wasFavorite = isFavorite(placeId);
    final Set<int> updated = {...favoriteIds.value};
    wasFavorite ? updated.remove(placeId) : updated.add(placeId);
    favoriteIds.value = updated;

    try {
      if (wasFavorite) {
        await _db.from('favorites').delete().eq('place_id', placeId);
      } else {
        await _db.from('favorites').insert({'place_id': placeId});
      }
    } catch (_) {
      final Set<int> undo = {...favoriteIds.value};
      wasFavorite ? undo.add(placeId) : undo.remove(placeId);
      favoriteIds.value = undo;
    }
  }

  // ---------------------------------------------------------------------------
  // Visited places ("I've been here" button)
  // ---------------------------------------------------------------------------

  Future<bool> isVisited(int placeId) async {
    final List<dynamic> rows =
        await _db.from('visits').select('place_id').eq('place_id', placeId);
    return rows.isNotEmpty;
  }

  Future<void> setVisited(int placeId, bool visited) async {
    if (visited) {
      await _db.from('visits').upsert({'place_id': placeId});
    } else {
      await _db.from('visits').delete().eq('place_id', placeId);
    }
  }

  /// Clears the in-memory data (used when signing out).
  void clear() {
    favoriteIds.value = {};
  }
}
