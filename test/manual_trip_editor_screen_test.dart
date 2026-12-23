import 'package:egypt_explorer/models/manual_trip_draft.dart';
import 'package:egypt_explorer/models/place.dart';
import 'package:egypt_explorer/models/trip.dart';
import 'package:egypt_explorer/screens/plan/manual_trip_editor_screen.dart';
import 'package:egypt_explorer/screens/plan/plan_trip_screen.dart';
import 'package:egypt_explorer/screens/trip/trip_result_screen.dart';
import 'package:egypt_explorer/services/trip_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Plan tab opens the manual trip editor', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: PlanTripScreen())));
    await tester.pumpAndSettle();

    expect(find.text('Build a trip manually'), findsOneWidget);
    await tester.tap(find.text('Build a trip manually'));
    await tester.pumpAndSettle();

    expect(find.text('Create a trip'), findsOneWidget);
  });

  testWidgets('manual trip validation prevents saving an empty destination',
      (tester) async {
    final writer = _RecordingTripWriter();
    await _openEditor(tester, writer);

    await tester.enterText(
        find.byKey(const Key('manual-trip-title')), 'Family break');
    await tester.enterText(find.byKey(const Key('manual-trip-budget')), '5000');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('Enter a destination.'), findsOneWidget);
    expect(writer.calls, 0);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('manual-trip-add-place-1')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('valid manual trip is saved and returned to the caller',
      (tester) async {
    final writer = _RecordingTripWriter();
    await _openEditor(tester, writer);

    await tester.enterText(
        find.byKey(const Key('manual-trip-title')), 'Family break');
    await tester.enterText(
        find.byKey(const Key('manual-trip-destination')), 'Luxor');
    await tester.enterText(
        find.byKey(const Key('manual-trip-start-city')), 'Cairo');
    await tester.enterText(find.byKey(const Key('manual-trip-travelers')), '3');
    await tester.enterText(find.byKey(const Key('manual-trip-budget')), '9000');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(writer.calls, 1);
    expect(writer.lastDraft?.title, 'Family break');
    expect(writer.lastDraft?.destination, 'Luxor');
    expect(writer.lastDraft?.travelers, 3);
    expect(find.byKey(const Key('trip-editor-launcher')), findsOneWidget);
  });

  testWidgets('server failure keeps the form open with a retry message',
      (tester) async {
    final writer = _RecordingTripWriter()..error = StateError('network');
    await _openEditor(tester, writer);

    await tester.enterText(
        find.byKey(const Key('manual-trip-title')), 'Family break');
    await tester.enterText(
        find.byKey(const Key('manual-trip-destination')), 'Luxor');
    await tester.enterText(find.byKey(const Key('manual-trip-budget')), '9000');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(writer.calls, 1);
    expect(
        find.text(
            'Could not save this trip. Your changes are still here; try again.'),
        findsOneWidget);
    expect(writer.lastDraft?.destination, 'Luxor');
  });

  testWidgets('selected places are included in the saved plan', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final writer = _RecordingTripWriter();
    await _openEditor(tester, writer, loadPlaces: () async => [_samplePlace()]);

    await tester.enterText(
        find.byKey(const Key('manual-trip-title')), 'Temple visit');
    await tester.enterText(
        find.byKey(const Key('manual-trip-destination')), 'Luxor');
    await tester.enterText(find.byKey(const Key('manual-trip-budget')), '3000');
    await tester.tap(find.byKey(const Key('manual-trip-add-place-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karnak Temple'));
    await tester.pumpAndSettle();

    expect(find.text('Karnak Temple'), findsOneWidget);
    await _tapSave(tester);

    expect(writer.lastDraft?.stops, hasLength(1));
    expect(writer.lastDraft!.stops.single.dayNumber, 1);
    expect(writer.lastDraft!.stops.single.placeId, 17);
    expect(writer.lastDraft!.stops.single.startTime, '09:00');
  });

  testWidgets('failed place loading can be retried', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ManualTripEditorScreen(
          writer: _RecordingTripWriter(),
          loadPlaces: () async {
            attempts++;
            if (attempts == 1) throw StateError('offline');
            return [_samplePlace()];
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(
        find.text(
            'Could not load places. Check your connection and try again.'),
        findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(
        find.text(
            'Could not load places. Check your connection and try again.'),
        findsNothing);
    expect(
        tester
            .widget<TextButton>(
                find.byKey(const Key('manual-trip-add-place-1')))
            .onPressed,
        isNotNull);
  });

  testWidgets('manual trip editor fits a narrow phone layout', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ManualTripEditorScreen(
          writer: _RecordingTripWriter(),
          loadPlaces: () async => [],
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Budget · EGP'), findsOneWidget);
  });

  testWidgets('a selected place can be removed before save', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final writer = _RecordingTripWriter();
    await _openEditor(tester, writer, loadPlaces: () async => [_samplePlace()]);

    await tester.tap(find.byKey(const Key('manual-trip-add-place-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karnak Temple'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Stop options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove place'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('manual-trip-stop-1-17')), findsNothing);
    await tester.enterText(
        find.byKey(const Key('manual-trip-title')), 'Temple visit');
    await tester.enterText(
        find.byKey(const Key('manual-trip-destination')), 'Luxor');
    await tester.enterText(find.byKey(const Key('manual-trip-budget')), '3000');
    await _tapSave(tester);
    expect(writer.lastDraft?.stops, isEmpty);
  });

  testWidgets('Edit trip opens the editor and persists changes to that trip',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final writer = _RecordingTripWriter();
    await tester.pumpWidget(MaterialApp(
      home: TripResultScreen(trip: _sampleTrip(), tripPlanWriter: writer),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit trip'));
    await tester.pumpAndSettle();
    expect(find.text('Edit trip'), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('manual-trip-destination')), 'Aswan');
    await _tapSave(tester, label: 'Save changes');

    expect(writer.calls, 1);
    expect(writer.lastTripId, 77);
    expect(writer.lastDraft?.destination, 'Aswan');
  });
}

Future<void> _tapSave(WidgetTester tester, {String label = 'Save trip'}) async {
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
  for (int attempt = 0;
      attempt < 5 && find.text(label).evaluate().isEmpty;
      attempt++) {
    await tester.drag(find.byType(ListView).last, const Offset(0, -450));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Trip _sampleTrip() => Trip(
      id: 77,
      title: 'First trip',
      destination: 'Luxor',
      startCity: 'Cairo',
      days: 2,
      travelers: 2,
      budget: 5000,
      interests: const [],
      totalCost: 0,
      startDate: DateTime(2027, 1, 10),
      isSaved: true,
      tripDays: const [],
    );

Future<void> _openEditor(
  WidgetTester tester,
  _RecordingTripWriter writer, {
  Future<List<Place>> Function()? loadPlaces,
}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          key: const Key('trip-editor-launcher'),
          onPressed: () => Navigator.push<Trip>(
            context,
            MaterialPageRoute(
              builder: (_) => ManualTripEditorScreen(
                writer: writer,
                loadPlaces: loadPlaces ?? () async => [],
              ),
            ),
          ),
          child: const Text('Open editor'),
        ),
      ),
    ),
  ));
  await tester.tap(find.byKey(const Key('trip-editor-launcher')));
  await tester.pumpAndSettle();
}

Place _samplePlace() => const Place(
      id: 17,
      name: 'Karnak Temple',
      city: 'Luxor',
      location: 'Karnak, Luxor',
      category: 'History',
      description: 'Temple complex',
      image: 'karnak.jpg',
      rating: 4.8,
      price: 500,
      durationHours: 3,
      openTime: '08:00',
      closeTime: '17:00',
      lat: 25.7188,
      lng: 32.6573,
      isPopular: true,
    );

class _RecordingTripWriter implements TripPlanWriter {
  int calls = 0;
  int? lastTripId;
  ManualTripDraft? lastDraft;
  Object? error;

  @override
  Future<Trip> saveTripPlan(ManualTripDraft draft, {int? tripId}) async {
    calls++;
    lastTripId = tripId;
    lastDraft = draft;
    if (error case final Object failure) throw failure;
    return Trip(
      id: tripId ?? 1,
      title: draft.title,
      destination: draft.destination,
      startCity: draft.startCity,
      days: draft.days,
      travelers: draft.travelers,
      budget: draft.budget,
      interests: const [],
      totalCost: 0,
      startDate: draft.startDate,
      isSaved: true,
      tripDays: const [],
    );
  }
}
