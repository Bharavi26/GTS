import 'package:flutter/material.dart';

import '../models/trip_models.dart';
import '../services/trip_simulation_service.dart';

/// ETA / speed / distance stat tiles. The speed tile reflects overspeeding
/// visually so the parent can spot the issue at a glance.
class TripStatsRow extends StatelessWidget {
  const TripStatsRow({super.key, required this.service});

  final TripSimulationService service;

  @override
  Widget build(BuildContext context) {
    final overspeeding = service.isOverspeeding;
    final stopped = service.isLocationStopped;

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.timer_outlined,
            label: 'ETA',
            value: service.status == TripStatus.arrived ? 'Arrived' : '${service.etaMinutes} min',
            accent: const Color(0xFF2455C9),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: overspeeding ? Icons.warning_amber_rounded : Icons.speed_rounded,
            label: 'Speed',
            value: stopped ? '--' : '${service.speedKmh.toStringAsFixed(0)} km/h',
            accent: overspeeding ? const Color(0xFFEA580C) : const Color(0xFF2455C9),
            highlighted: overspeeding,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.route_outlined,
            label: 'Distance',
            value: '${service.distanceRemainingKm.toStringAsFixed(1)} km',
            accent: const Color(0xFF2455C9),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: highlighted ? accent.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: highlighted ? accent.withValues(alpha: 0.4) : const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: accent),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
