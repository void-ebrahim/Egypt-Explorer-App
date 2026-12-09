import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/trip.dart';
import 'profile_service.dart';

/// Generating, loading, saving and deleting trips.
class TripService {
  TripService._();
  static final TripService instance = TripService._();

  final SupabaseClient _db = Supabase.instance.client;

  /// One query that returns the trip WITH its days, stops and places (nested JSON).
  static const String _tripWithDetails = '*, trip_days(*, trip_stops(*, places(*)))';

  /// Calls the "generate-trip" Edge Function (the trip planner on the server).
  /// The server builds the itinerary, saves it, and returns its id.
  /// Then we load the full trip and return it.
  Future<Trip> generateTrip({
    required String destination,
    required int days,
    required int budget,
    required int travelers,
    required String startCity,
    required List<String> interests,
  }) async {
    try {
      final response = await _db.functions.invoke('generate-trip', body: {
        'destination': destination,
        'days': days,
        'budget': budget,
        'travelers': travelers,
        'startCity': startCity,
        'interests': interests,
      });
      final int tripId = response.data['tripId'] as int;
      return fetchTrip(tripId);
    } on FunctionException catch (e) {
      // The function sends {"error": "..."} -> show that message.
      final details = e.details;
      final String message = details is Map && details['error'] != null
          ? details['error'].toString()
          : 'Could not generate the trip. Please try again.';
      throw Exception(message);
    }
  }

  /// Loads one trip with all its details.
  Future<Trip> fetchTrip(int tripId) async {
    final Map<String, dynamic> row =
        await _db.from('trips').select(_tripWithDetails).eq('id', tripId).single();
    return Trip.fromJson(row);
  }

  /// "My trips" = the trips the user saved, newest first.
  Future<List<Trip>> fetchSavedTrips() async {
    final List<dynamic> rows = await _db
        .from('trips')
        .select(_tripWithDetails)
        .eq('is_saved', true)
        .order('created_at', ascending: false);
    return rows.map((row) => Trip.fromJson(row as Map<String, dynamic>)).toList();
  }

  /// "Save trip" button. Also adds a notification (if notifications are on).
  Future<void> setSaved(Trip trip, bool saved) async {
    await _db.from('trips').update({'is_saved': saved}).eq('id', trip.id);
    trip.isSaved = saved;
    final bool notificationsOn = ProfileService.instance.profile.value?.notificationsEnabled ?? true;
    if (saved && notificationsOn) {
      await _db.from('notifications').insert({
        'title': 'Trip saved',
        'body': '${trip.title} (${trip.days} days) is waiting for you in My trips.',
      });
    }
  }

  Future<void> deleteTrip(int tripId) async {
    await _db.from('trips').delete().eq('id', tripId); // days & stops are deleted too (cascade)
  }

  /// Saves the new order of the stops after the user drags them on the route screen.
  Future<void> saveStopOrder(TripDay day) async {
    for (final stop in day.stops) {
      await _db
          .from('trip_stops')
          .update({'position': stop.position, 'start_time': stop.startTime}).eq('id', stop.id);
    }
  }
}
