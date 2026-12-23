import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/manual_trip_draft.dart';
import '../models/trip.dart';
import 'profile_service.dart';

abstract interface class TripPlanWriter {
  Future<Trip> saveTripPlan(ManualTripDraft draft, {int? tripId});
}

/// Generating, loading, saving and deleting trips.
class TripService implements TripPlanWriter {
  TripService._(this._db);
  static final TripService instance = TripService._(Supabase.instance.client);

  TripService({required SupabaseClient client}) : _db = client;

  final SupabaseClient _db;

  /// One query that returns the trip WITH its days, stops and places (nested JSON).
  static const String _tripWithDetails =
      '*, trip_days(*, trip_stops(*, places(*)))';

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
      return await fetchTrip(tripId);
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
    final Map<String, dynamic> row = await _db
        .from('trips')
        .select(_tripWithDetails)
        .eq('id', tripId)
        .single();
    return Trip.fromJson(row);
  }

  /// Saves all trip details and stops through one transactional database RPC.
  /// The database owns cost calculation and marks every planned trip as saved.
  @override
  Future<Trip> saveTripPlan(ManualTripDraft draft, {int? tripId}) async {
    final ManualTripValidationError? validationError = draft.validationError;
    if (validationError != null) {
      throw ArgumentError.value(
          validationError, 'draft', 'Trip details are invalid.');
    }

    final String date = '${draft.startDate.year.toString().padLeft(4, '0')}-'
        '${draft.startDate.month.toString().padLeft(2, '0')}-'
        '${draft.startDate.day.toString().padLeft(2, '0')}';
    final dynamic response = await _db.rpc('save_trip_plan', params: {
      'p_trip_id': tripId,
      'p_plan': {
        'title': draft.title.trim(),
        'destination': draft.destination.trim(),
        'start_city': draft.startCity.trim(),
        'start_date': date,
        'days': draft.days,
        'travelers': draft.travelers,
        'budget': draft.budget,
        'stops': [
          for (final stop in draft.stops)
            {
              'day_number': stop.dayNumber,
              'place_id': stop.placeId,
              'start_time': stop.startTime,
            },
        ],
      },
    });
    if (response is! num) {
      throw const FormatException('Trip save returned an invalid identifier.');
    }
    return fetchTrip(response.toInt());
  }

  /// "My trips" = the trips the user saved, newest first.
  Future<List<Trip>> fetchSavedTrips() async {
    final List<dynamic> rows = await _db
        .from('trips')
        .select(_tripWithDetails)
        .eq('is_saved', true)
        .order('created_at', ascending: false);
    return rows
        .map((row) => Trip.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// "Save trip" button. Also adds a notification (if notifications are on).
  Future<void> setSaved(Trip trip, bool saved) async {
    await _db.from('trips').update({'is_saved': saved}).eq('id', trip.id);
    trip.isSaved = saved;
    final bool notificationsOn =
        ProfileService.instance.profile.value?.notificationsEnabled ?? true;
    if (saved && notificationsOn) {
      await _db.from('notifications').insert({
        'title': 'Trip saved',
        'body':
            '${trip.title} (${trip.days} days) is waiting for you in My trips.',
      });
    }
  }

  Future<void> deleteTrip(int tripId) async {
    await _db
        .from('trips')
        .delete()
        .eq('id', tripId); // days & stops are deleted too (cascade)
  }

  /// Saves the new order of the stops after the user drags them on the route screen.
  Future<void> saveStopOrder(TripDay day) async {
    final dynamic response = await _db.rpc('reorder_trip_stops', params: {
      'p_day_id': day.id,
      'p_stops': [
        for (final stop in day.stops)
          {
            'id': stop.id,
            'position': stop.position,
            'start_time': stop.startTime,
          },
      ],
    });
    if (response is! num || response.toInt() != day.id) {
      throw const FormatException('Stop order save returned an invalid day.');
    }
  }
}
