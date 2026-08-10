import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/trip_models.dart';

/// Drives a fully mocked, self-contained trip simulation.
///
/// No GPS/network is used. A fixed sequence of route waypoints stands in for
/// the driver's path, and a periodic timer advances the driver along it,
/// updating speed/distance/ETA and scripting two safety scenarios so the
/// whole demo flow is reproducible without any user interaction.
class TripSimulationService extends ChangeNotifier {
  TripSimulationService() {
    _computeSegmentLengths();
    _start();
  }

  // ---- Static trip info (mock data) ----------------------------------
  final String childName = 'Aanya Mehta';
  final String driverName = 'Rajesh Kumar';
  final double driverRating = 4.8;
  final String schoolName = 'Sunrise Public School';
  final String destinationName = 'Home · Green Valley Apartments';
  final String vehicleInfo = 'Toyota Innova · KA 01 AB 4321';

  static const double totalDistanceKm = 6.4;
  static const double normalSpeedMin = 24;
  static const double normalSpeedMax = 34;
  static const double overspeedThreshold = 50;

  /// Normalized (0..1) waypoints describing the route on the map canvas.
  static const List<Offset> route = [
    Offset(0.14, 0.16),
    Offset(0.38, 0.10),
    Offset(0.58, 0.28),
    Offset(0.42, 0.48),
    Offset(0.62, 0.64),
    Offset(0.84, 0.58),
    Offset(0.88, 0.86),
  ];

  late final List<double> _segmentLengths;
  late final double _totalLen;

  // ---- Live state -------------------------------------------------------
  double progress = 0.0; // 0..1 fraction of the route completed
  double speedKmh = normalSpeedMin;
  double distanceRemainingKm = totalDistanceKm;
  int etaMinutes = 16;
  TripStatus status = TripStatus.enRoute;
  SafetyAlert? activeAlert;
  bool sosActive = false;

  Timer? _timer;
  final _random = Random();
  int? _stuckTicksLeft;
  bool _stopEventUsed = false;

  Offset get driverPosition => _positionForProgress(progress);

  bool get isOverspeeding =>
      activeAlert?.type == SafetyAlertType.overspeeding;
  bool get isLocationStopped =>
      activeAlert?.type == SafetyAlertType.locationStopped;

  void _computeSegmentLengths() {
    _segmentLengths = [
      for (var i = 0; i < route.length - 1; i++)
        (route[i + 1] - route[i]).distance,
    ];
    _totalLen = _segmentLengths.fold(0.0, (a, b) => a + b);
  }

  Offset _positionForProgress(double t) {
    final target = t.clamp(0.0, 1.0) * _totalLen;
    var acc = 0.0;
    for (var i = 0; i < _segmentLengths.length; i++) {
      final segLen = _segmentLengths[i];
      final isLast = i == _segmentLengths.length - 1;
      if (acc + segLen >= target || isLast) {
        final segT = segLen == 0 ? 0.0 : ((target - acc) / segLen).clamp(0.0, 1.0);
        return Offset.lerp(route[i], route[i + 1], segT)!;
      }
      acc += segLen;
    }
    return route.last;
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _onTick());
  }

  void _onTick() {
    if (status == TripStatus.arrived) return;

    // Scripted scenario 1: location stops updating for a few ticks.
    final inStopWindow = progress >= 0.5 && progress < 0.66;
    if (!_stopEventUsed && inStopWindow) {
      _stuckTicksLeft ??= 3;
      if (_stuckTicksLeft! > 0) {
        _stuckTicksLeft = _stuckTicksLeft! - 1;
        speedKmh = 0;
        activeAlert = const SafetyAlert(
          type: SafetyAlertType.locationStopped,
          title: 'Location signal lost',
          message:
              "We haven't received an update from the driver's device for a while.",
          icon: Icons.location_off_rounded,
          color: Color(0xFFDC2626),
        );
        notifyListeners();
        return;
      }
      _stopEventUsed = true;
    }

    // Advance the driver along the route.
    final step = 0.045 + _random.nextDouble() * 0.012;
    progress = (progress + step).clamp(0.0, 1.0);

    // Scripted scenario 2: overspeeding window.
    final inOverspeedWindow = progress >= 0.22 && progress < 0.36;
    if (inOverspeedWindow) {
      speedKmh = overspeedThreshold + 6 + _random.nextDouble() * 8;
      activeAlert = SafetyAlert(
        type: SafetyAlertType.overspeeding,
        title: 'Overspeeding detected',
        message:
            'Driver speed exceeded the safe limit of ${overspeedThreshold.toInt()} km/h.',
        icon: Icons.speed_rounded,
        color: const Color(0xFFEA580C),
      );
    } else {
      speedKmh =
          normalSpeedMin + _random.nextDouble() * (normalSpeedMax - normalSpeedMin);
      activeAlert = null;
    }

    distanceRemainingKm = (totalDistanceKm * (1 - progress)).clamp(0, totalDistanceKm);
    etaMinutes = speedKmh > 1
        ? ((distanceRemainingKm / speedKmh) * 60).ceil()
        : etaMinutes;

    status = progress >= 0.97
        ? TripStatus.arrived
        : (progress >= 0.85 ? TripStatus.arriving : TripStatus.enRoute);

    if (status == TripStatus.arrived) {
      speedKmh = 0;
      distanceRemainingKm = 0;
      etaMinutes = 0;
      activeAlert = null;
      _timer?.cancel();
    }

    notifyListeners();
  }

  void triggerSos() {
    sosActive = true;
    notifyListeners();
  }

  void cancelSos() {
    sosActive = false;
    notifyListeners();
  }

  void restart() {
    progress = 0;
    speedKmh = normalSpeedMin;
    distanceRemainingKm = totalDistanceKm;
    etaMinutes = 16;
    status = TripStatus.enRoute;
    activeAlert = null;
    sosActive = false;
    _stuckTicksLeft = null;
    _stopEventUsed = false;
    _start();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
