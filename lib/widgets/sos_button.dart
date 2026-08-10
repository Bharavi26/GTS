import 'package:flutter/material.dart';

import 'sos_sheet.dart';
import '../services/trip_simulation_service.dart';

/// Bottom-pinned emergency SOS button.
class SosButton extends StatelessWidget {
  const SosButton({super.key, required this.service});

  final TripSimulationService service;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () => showSosSheet(context, service),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDC2626),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
          shadowColor: const Color(0xFFDC2626).withValues(alpha: 0.4),
        ),
        icon: const Icon(Icons.sos_rounded, size: 22),
        label: const Text('SOS · Emergency', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
      ),
    );
  }
}

/// Persistent banner shown while an SOS alert is active for this trip.
class SosActiveBanner extends StatelessWidget {
  const SosActiveBanner({super.key, required this.service});

  final TripSimulationService service;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: !service.sosActive
          ? const SizedBox(width: double.infinity, key: ValueKey('none'))
          : Container(
              key: const ValueKey('active'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.sos_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'SOS active — support has been notified',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: service.cancelSos,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('Resolve', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, decoration: TextDecoration.underline)),
                  ),
                ],
              ),
            ),
    );
  }
}
