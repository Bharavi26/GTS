// Basic smoke test for the GTS Active Trip screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gts/main.dart';

void main() {
  testWidgets('Active trip screen renders key elements', (WidgetTester tester) async {
    await tester.pumpWidget(const GtsApp());
    await tester.pump();

    expect(find.text('GTS · Active Trip'), findsOneWidget);
    expect(find.text('SOS · Emergency'), findsOneWidget);
    expect(find.byIcon(Icons.directions_car_rounded), findsOneWidget);
  });

  testWidgets('SOS button opens confirmation sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const GtsApp());
    await tester.pump();

    await tester.tap(find.text('SOS · Emergency'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Send an SOS alert?'), findsOneWidget);
    expect(find.text('Yes, send SOS'), findsOneWidget);
  });

  testWidgets('Full SOS flow reaches success state and active banner', (WidgetTester tester) async {
    await tester.pumpWidget(const GtsApp());
    await tester.pump();

    await tester.tap(find.text('SOS · Emergency'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Yes, send SOS'));
    await tester.pump(); // enter "sending" state
    await tester.pump(const Duration(milliseconds: 1000)); // finish the mock send

    expect(find.text('SOS alert sent'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('SOS active — support has been notified'), findsOneWidget);
  });

  testWidgets('Simulation surfaces both scripted safety alerts and reaches arrival',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GtsApp());
    await tester.pump();

    var sawOverspeeding = false;
    var sawLocationStopped = false;
    var sawArrived = false;

    // Step the fake clock forward in small increments so we observe every
    // scripted alert window instead of jumping past it.
    for (var i = 0; i < 40 && !sawArrived; i++) {
      await tester.pump(const Duration(seconds: 2));
      if (find.text('Overspeeding detected').evaluate().isNotEmpty) {
        sawOverspeeding = true;
      }
      if (find.text('Location signal lost').evaluate().isNotEmpty) {
        sawLocationStopped = true;
      }
      if (find.text('Trip complete').evaluate().isNotEmpty) {
        sawArrived = true;
      }
    }

    expect(sawOverspeeding, isTrue, reason: 'overspeeding alert never appeared');
    expect(sawLocationStopped, isTrue, reason: 'location-stopped alert never appeared');
    expect(sawArrived, isTrue, reason: 'trip never reached the arrived state');
  });
}
