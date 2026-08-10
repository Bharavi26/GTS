import 'package:flutter/material.dart';

import '../models/trip_models.dart';

/// A prominent, plain-language safety alert. Collapses to nothing when
/// there is no active alert.
class SafetyAlertBanner extends StatelessWidget {
  const SafetyAlertBanner({super.key, required this.alert});

  final SafetyAlert? alert;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: alert == null
          ? const SizedBox(width: double.infinity, key: ValueKey('none'))
          : _Banner(alert: alert!, key: ValueKey(alert!.type)),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.alert, super.key});
  final SafetyAlert alert;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: alert.color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: alert.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: alert.color.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(alert.icon, color: alert.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: alert.color),
                ),
                const SizedBox(height: 2),
                Text(
                  alert.message,
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569), height: 1.3),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('GTS support has been notified and is monitoring this trip.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                  },
                  child: Text(
                    'Notify support',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: alert.color, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
