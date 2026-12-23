import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/formatters.dart';
import '../core/app_locale.dart';
import '../models/app_notification.dart';
import '../models/profile.dart';

/// The user's profile, settings, statistics and notifications.
class ProfileService {
  ProfileService._(this._db);
  static final ProfileService instance =
      ProfileService._(Supabase.instance.client);

  ProfileService({required SupabaseClient client}) : _db = client;

  final SupabaseClient _db;

  /// The current profile. Screens listen to it (e.g. "HELLO, AHMED" on Home).
  final ValueNotifier<Profile?> profile = ValueNotifier<Profile?>(null);

  /// True when there are unread notifications (the gold dot on the bell).
  final ValueNotifier<bool> hasUnread = ValueNotifier<bool>(false);

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  Future<Profile> loadProfile() async {
    final Map<String, dynamic> row =
        await _db.from('profiles').select().single();
    final Profile loaded = Profile.fromJson(row);
    profile.value = loaded;
    AppLocale.setLanguage(loaded.language);
    Formatters.currency =
        loaded.currency; // prices everywhere use this currency
    return loaded;
  }

  /// Updates some columns of my profile, then reloads it.
  Future<void> _update(Map<String, dynamic> changes) async {
    final String? id = _db.auth.currentUser?.id;
    if (id == null) return;
    await _db.from('profiles').update(changes).eq('id', id);
    await loadProfile();
  }

  Future<void> updateName(String fullName) =>
      _update({'full_name': fullName.trim()});
  Future<void> updateLanguage(String language) async {
    await _update({'language': language});
    AppLocale.setLanguage(language);
  }

  Future<void> updateCurrency(String currency) =>
      _update({'currency': currency});
  Future<void> updateNotifications(bool enabled) async {
    await _update({'notifications_enabled': enabled});
    if (!enabled) hasUnread.value = false;
  }

  // ---------------------------------------------------------------------------
  // Statistics (Trips · Favorites · Places visited)
  // ---------------------------------------------------------------------------

  Future<ProfileStats> fetchStats() async {
    // Three small queries running at the same time.
    final results = await Future.wait([
      _db.from('trips').select('id').eq('is_saved', true),
      _db.from('favorites').select('place_id'),
      _db.from('visits').select('place_id'),
    ]);
    return ProfileStats(
      trips: results[0].length,
      favorites: results[1].length,
      placesVisited: results[2].length,
    );
  }

  // ---------------------------------------------------------------------------
  // Notifications
  // ---------------------------------------------------------------------------

  Future<List<AppNotification>> fetchNotifications() async {
    final List<dynamic> rows = await _db
        .from('notifications')
        .select()
        .order('created_at', ascending: false);
    final list = rows
        .map((row) => AppNotification.fromJson(row as Map<String, dynamic>))
        .toList();
    final bool enabled = profile.value?.notificationsEnabled ?? true;
    hasUnread.value = enabled &&
        list.any((n) => !n.isRead); // no dot when notifications are off
    return list;
  }

  /// Called when the notifications screen is opened.
  Future<void> markAllRead() async {
    await _db
        .from('notifications')
        .update({'is_read': true}).eq('is_read', false);
    hasUnread.value = false;
  }

  /// Deletes one notification owned by the signed-in user, then refreshes the
  /// unread indicator from the remaining rows.
  Future<void> deleteNotification(int notificationId) async {
    await _db.from('notifications').delete().eq('id', notificationId);
    await fetchNotifications();
  }

  void clear() {
    profile.value = null;
    hasUnread.value = false;
    Formatters.currency = 'EGP';
  }
}
