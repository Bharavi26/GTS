import 'package:flutter/material.dart';

/// High-level phase of the active trip.
enum TripStatus { enRoute, arriving, arrived }

extension TripStatusLabel on TripStatus {
  String get label => switch (this) {
        TripStatus.enRoute => 'En route',
        TripStatus.arriving => 'Arriving soon',
        TripStatus.arrived => 'Arrived safely',
      };

  Color color(BuildContext context) => switch (this) {
        TripStatus.enRoute => const Color(0xFF2455C9),
        TripStatus.arriving => const Color(0xFF9333EA),
        TripStatus.arrived => const Color(0xFF16A34A),
      };
}

/// The kind of safety condition currently affecting the trip, if any.
enum SafetyAlertType { overspeeding, locationStopped }

/// A single active safety alert shown to the parent.
class SafetyAlert {
  final SafetyAlertType type;
  final String title;
  final String message;
  final IconData icon;
  final Color color;

  const SafetyAlert({
    required this.type,
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
  });
}
