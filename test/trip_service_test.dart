import 'dart:convert';
import 'dart:io';

import 'package:egypt_explorer/models/manual_trip_draft.dart';
import 'package:egypt_explorer/models/place.dart';
import 'package:egypt_explorer/models/trip.dart';
import 'package:egypt_explorer/services/trip_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late HttpServer server;
  late TripService service;
  late SupabaseClient client;
  final List<Map<String, dynamic>> requests = [];
  bool rejectRpc = false;
  bool rejectReorderRpc = false;

  setUp(() async {
    requests.clear();
    rejectRpc = false;
    rejectReorderRpc = false;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final String body = await utf8.decoder.bind(request).join();
      requests.add({
        'method': request.method,
        'path': request.uri.path,
        'query': request.uri.queryParameters,
        'body': body,
      });

      if (request.uri.path == '/rest/v1/rpc/save_trip_plan') {
        request.response.headers.contentType = ContentType.json;
        if (rejectRpc) {
          request.response.statusCode = HttpStatus.badRequest;
          request.response.write('{"message":"Trip update rejected"}');
        } else {
          request.response.write('42');
        }
      } else if (request.uri.path == '/rest/v1/rpc/reorder_trip_stops') {
        request.response.headers.contentType = ContentType.json;
        if (rejectReorderRpc) {
          request.response.statusCode = HttpStatus.badRequest;
          request.response.write('{"message":"Route update rejected"}');
        } else {
          request.response.write('51');
        }
      } else if (request.uri.path == '/rest/v1/trips' &&
          request.method == 'DELETE') {
        request.response.statusCode = HttpStatus.noContent;
      } else if (request.uri.path == '/rest/v1/trips') {
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(
          {
            'id': 42,
            'title': 'Family holiday',
            'destination': 'Luxor',
            'start_city': 'Cairo',
            'days': 2,
            'travelers': 3,
            'budget': 9000,
            'interests': [],
            'total_cost': 1200,
            'start_date': '2027-01-10',
            'is_saved': true,
            'trip_days': [
              {
                'id': 51,
                'day_number': 1,
                'city': 'Luxor',
                'label': 'Day 1',
                'title': 'Luxor',
                'trip_stops': [],
              },
              {
                'id': 52,
                'day_number': 2,
                'city': 'Luxor',
                'label': 'Day 2',
                'title': 'Luxor',
                'trip_stops': [],
              },
            ],
          },
        ));
      } else {
        request.response.statusCode = HttpStatus.notFound;
        request.response.write('{"message":"Unexpected request"}');
      }
      await request.response.close();
    });
    client = SupabaseClient(
        'http://${server.address.address}:${server.port}', 'local-test-key');
    service = TripService(client: client);
  });

  tearDown(() async {
    await server.close(force: true);
    await client.dispose();
  });

  ManualTripDraft validDraft() => ManualTripDraft(
        title: ' Family holiday ',
        destination: ' Luxor ',
        startCity: 'Cairo',
        startDate: DateTime(2027, 1, 10),
        days: 2,
        travelers: 3,
        budget: 9000,
        stops: [
          ManualTripStopDraft(dayNumber: 2, placeId: 17, startTime: '09:30')
        ],
      );

  Place samplePlace(int id) => Place(
        id: id,
        name: 'Place $id',
        city: 'Luxor',
        location: 'Luxor',
        category: id == 18 ? 'Food' : 'History',
        description: '',
        image: 'luxor_temple.jpg',
        rating: 4.5,
        price: 100,
        durationHours: 2,
        openTime: '08:00',
        closeTime: '17:00',
        lat: 25.7,
        lng: 32.6,
        isPopular: false,
      );

  TripDay reorderableDay() => TripDay(
        id: 51,
        dayNumber: 1,
        city: 'Luxor',
        label: 'Luxor',
        title: 'Ancient Wonders',
        stops: [
          TripStop(
            id: 71,
            position: 1,
            startTime: '08:00',
            durationHours: 2,
            cost: 600,
            note: null,
            place: samplePlace(17),
          ),
          TripStop(
            id: 72,
            position: 2,
            startTime: '12:30',
            durationHours: 1,
            cost: 300,
            note: 'Lunch',
            place: samplePlace(18),
          ),
        ],
      );

  test('reorders a day through one atomic RPC with the complete new schedule',
      () async {
    final day = reorderableDay();
    day.stops[0].position = 2;
    day.stops[0].startTime = '12:30';
    day.stops[1].position = 1;
    day.stops[1].startTime = '08:00';

    await service.saveStopOrder(day);

    expect(requests, hasLength(1));
    expect(requests.single['method'], 'POST');
    expect(requests.single['path'], '/rest/v1/rpc/reorder_trip_stops');
    expect(jsonDecode(requests.single['body'] as String), {
      'p_day_id': 51,
      'p_stops': [
        {'id': 71, 'position': 2, 'start_time': '12:30'},
        {'id': 72, 'position': 1, 'start_time': '08:00'},
      ],
    });
  });

  test('does not issue per-stop writes when the reorder RPC fails', () async {
    rejectReorderRpc = true;
    await expectLater(
      service.saveStopOrder(reorderableDay()),
      throwsA(isA<PostgrestException>()),
    );

    expect(requests, hasLength(1));
    expect(requests.single['path'], '/rest/v1/rpc/reorder_trip_stops');
  });

  test('saves a trip plan atomically then fetches the persisted trip',
      () async {
    final trip = await service.saveTripPlan(validDraft());

    expect(requests.map((request) => request['path']), [
      '/rest/v1/rpc/save_trip_plan',
      '/rest/v1/trips',
    ]);
    final payload =
        jsonDecode(requests.first['body'] as String) as Map<String, dynamic>;
    expect(payload['p_trip_id'], isNull);
    expect(payload['p_plan'], {
      'title': 'Family holiday',
      'destination': 'Luxor',
      'start_city': 'Cairo',
      'start_date': '2027-01-10',
      'days': 2,
      'travelers': 3,
      'budget': 9000,
      'stops': [
        {'day_number': 2, 'place_id': 17, 'start_time': '09:30'}
      ],
    });
    expect(trip.id, 42);
    expect(trip.isSaved, isTrue);
    expect(trip.tripDays, hasLength(2));
  });

  test('updates only the requested trip through the same atomic RPC', () async {
    await service.saveTripPlan(validDraft(), tripId: 99);

    final payload =
        jsonDecode(requests.first['body'] as String) as Map<String, dynamic>;
    expect(payload['p_trip_id'], 99);
    expect(requests, hasLength(2));
    expect(requests.first['path'], '/rest/v1/rpc/save_trip_plan');
  });

  test('deletes only the requested trip through Supabase', () async {
    await service.deleteTrip(42);

    expect(requests, hasLength(1));
    expect(requests.single['method'], 'DELETE');
    expect(requests.single['path'], '/rest/v1/trips');
    expect(requests.single['query'], {'id': 'eq.42'});
  });

  test('rejects invalid input without contacting Supabase', () async {
    final invalid = ManualTripDraft(
      title: 'Holiday',
      destination: 'Luxor',
      startCity: 'Cairo',
      startDate: DateTime(2027, 1, 10),
      days: 2,
      travelers: 3,
      budget: 9000,
      stops: const [
        ManualTripStopDraft(dayNumber: 3, placeId: 17, startTime: '09:30')
      ],
    );

    await expectLater(service.saveTripPlan(invalid), throwsArgumentError);
    expect(requests, isEmpty);
  });

  test('does not delete or mutate trip rows when the atomic RPC fails',
      () async {
    rejectRpc = true;
    await expectLater(
      service.saveTripPlan(validDraft()),
      throwsA(isA<Exception>()),
    );
    expect(requests.map((request) => request['method']), ['POST']);
  });
}
