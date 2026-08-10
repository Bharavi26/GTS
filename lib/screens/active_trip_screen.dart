import 'package:flutter/material.dart';

import '../services/trip_simulation_service.dart';
import '../widgets/driver_info_card.dart';
import '../widgets/route_map_view.dart';
import '../widgets/safety_alert_banner.dart';
import '../widgets/sos_button.dart';
import '../widgets/trip_stats_row.dart';

class ActiveTripScreen extends StatefulWidget {
  const ActiveTripScreen({super.key});

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen> {
  late final TripSimulationService _service;

  @override
  void initState() {
    super.initState();
    _service = TripSimulationService()..addListener(_onServiceChanged);
  }

  void _onServiceChanged() => setState(() {});

  @override
  void dispose() {
    _service.removeListener(_onServiceChanged);
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: SafeArea(
        child: Column(
          children: [
            _AppHeader(onRestart: _service.restart),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  SosActiveBanner(service: _service),
                  SafetyAlertBanner(alert: _service.activeAlert),
                  RouteMapView(service: _service),
                  const SizedBox(height: 14),
                  DriverInfoCard(service: _service),
                  const SizedBox(height: 14),
                  TripStatsRow(service: _service),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F8FC),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, -4)),
                ],
              ),
              child: SosButton(service: _service),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppHeader extends StatelessWidget {
  const _AppHeader({required this.onRestart});
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: const Color(0xFF2455C9), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.directions_bus_filled_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'GTS · Active Trip',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            ),
          ),
          IconButton(
            onPressed: onRestart,
            tooltip: 'Restart simulation',
            icon: const Icon(Icons.replay_rounded, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
