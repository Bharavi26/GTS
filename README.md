# GTS · Parent Trip Tracking (Prototype)

A Flutter prototype of the **Parent Trip Tracking** experience for GTS (Go To
Shore), built for the FoundingTeams Flutter Developer assignment. A parent
opens the app to an active journey, watches a simulated driver move toward
home, gets a clear safety alert when something looks off, and can raise an
SOS with a confirmation step.

No real GPS, backend, auth, or payments are used — everything is mocked and
local, as the assignment specifies.

## Setup & Run

Requires a standard Flutter SDK install (`flutter doctor` clean) — this was
built against Flutter's stable channel with Dart ^3.12.

```bash
flutter pub get
flutter run            # pick a connected device/emulator
```

The app has no third-party runtime dependencies beyond the Flutter SDK
(`cupertino_icons` only), so `flutter pub get` is fast and offline-friendly.

Web support is also configured, so it can be previewed without a
simulator/emulator:

```bash
flutter run -d chrome
```

Widget tests:

```bash
flutter test
```

## What I implemented

- **Active Trip Screen** (`lib/screens/active_trip_screen.dart`) — child
  name, driver name/rating/vehicle, school → destination, live status chip,
  ETA, speed, distance-remaining, and a mock map view, laid out as a
  scrollable, card-based mobile screen with an SOS button pinned to the
  bottom.
- **Mock map visualization** (`lib/widgets/route_map_view.dart`) — a
  `CustomPainter`-drawn stylized map (street grid, road, dashed centerline,
  start/end pins) with an animated, pulsing driver marker that glides along
  the route. No map SDK or API key required, so the app runs anywhere with
  zero configuration.
- **Simulated live location** (`lib/services/trip_simulation_service.dart`)
  — a `ChangeNotifier` driven by a 2-second `Timer.periodic`. Each tick
  advances the driver along a fixed route (arc-length interpolated for even
  motion) and recomputes speed, distance remaining, and ETA. The route
  finishes automatically (~45–60s) so a demo doesn't require any input.
- **Safety alerts** — two scripted scenarios, keyed off trip progress so
  they reproduce the same way every run:
  - **Overspeeding**: speed spikes above 50 km/h for a stretch of the
    route; the alert banner, map border, and driver marker all turn
    orange/red, and it auto-resolves once speed returns to normal.
  - **Location stopped**: the driver's position and speed freeze for a few
    ticks (simulating a lost signal) before resuming.
  Alerts are shown in plain, non-technical language via
  `lib/widgets/safety_alert_banner.dart`.
- **SOS flow** (`lib/widgets/sos_button.dart`,
  `lib/widgets/sos_sheet.dart`) — tapping SOS opens a bottom sheet with an
  explicit confirmation step, a brief "sending" state, then a success state.
  A persistent "SOS active" banner stays on the trip screen afterward (with
  a way to resolve it) so the parent has ongoing confirmation the alert was
  raised.
- A restart icon in the header re-runs the simulation from the start, for
  repeat demos without reloading the app.

## AI tools used

Built with **Claude Code** (Anthropic's CLI agent) as the primary
development tool, used end-to-end: reading the assignment doc, structuring
the project (models / service / screens / widgets), writing all Dart code,
fixing analyzer issues, adjusting the widget tests, and visually verifying
the running app (via `flutter run -d chrome` + screenshots) to check layout,
the overspeeding alert, and the arrived state actually looked right before
calling it done. I reviewed and understood each generated file rather than
accepting it blind — e.g. the arc-length route interpolation and the
tick-windowed alert scripting were iterated on to make sure the demo
reliably reproduces the same flow every run.

## What I'd improve with another 1–2 days

- Replace the custom-painted mock map with a real map widget (e.g.
  `google_maps_flutter` or `flutter_map`) for a more production-realistic
  feel, while keeping the mocked location feed.
- Extract trip/alert copy and thresholds into a config layer, and add a
  small alert history/log so a parent can see what happened earlier in the
  trip, not just the current state.
- Add haptics/sound on alert and SOS trigger, and an actual push-notification
  style banner (not just in-app) to better sell "the parent notices even if
  the app isn't open."
- Broaden test coverage to the simulation service itself (progress → speed/
  ETA/alert transitions) rather than just widget-level smoke tests, and add
  golden tests for the trip screen.
- Polish for accessibility (semantic labels on the map/markers, larger hit
  targets, dynamic text scaling) and tablet/landscape layouts.
