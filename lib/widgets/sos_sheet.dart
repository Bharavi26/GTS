import 'package:flutter/material.dart';

import '../services/trip_simulation_service.dart';

/// Opens the SOS confirmation flow as a modal bottom sheet.
Future<void> showSosSheet(BuildContext context, TripSimulationService service) {
  return showModalBottomSheet(
    context: context,
    isDismissible: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SosSheet(service: service),
  );
}

enum _SosStep { confirm, sending, sent }

class _SosSheet extends StatefulWidget {
  const _SosSheet({required this.service});
  final TripSimulationService service;

  @override
  State<_SosSheet> createState() => _SosSheetState();
}

class _SosSheetState extends State<_SosSheet> {
  _SosStep _step = _SosStep.confirm;

  Future<void> _confirm() async {
    setState(() => _step = _SosStep.sending);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    widget.service.triggerSos();
    setState(() => _step = _SosStep.sent);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 24)],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch (_step) {
            _SosStep.confirm => _ConfirmStep(key: const ValueKey('confirm'), onConfirm: _confirm),
            _SosStep.sending => const _SendingStep(key: ValueKey('sending')),
            _SosStep.sent => _SentStep(key: const ValueKey('sent'), onClose: () => Navigator.of(context).pop()),
          },
        ),
      ),
    );
  }
}

class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({super.key, required this.onConfirm});
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(4)),
          ),
        ),
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: const Color(0xFFFEE2E2), shape: BoxShape.circle),
          child: const Icon(Icons.sos_rounded, color: Color(0xFFDC2626), size: 28),
        ),
        const SizedBox(height: 16),
        const Text(
          'Send an SOS alert?',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        const Text(
          'This will immediately notify GTS support and your emergency contacts with the driver\'s current trip and location.',
          style: TextStyle(fontSize: 13.5, color: Color(0xFF64748B), height: 1.4),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: const Text('Yes, send SOS', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 46,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(fontSize: 14.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

class _SendingStep extends StatelessWidget {
  const _SendingStep({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3, color: Color(0xFFDC2626)),
          ),
          SizedBox(height: 16),
          Text(
            'Sending SOS alert…',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }
}

class _SentStep extends StatelessWidget {
  const _SentStep({super.key, required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Color(0xFFDCFCE7), shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, color: Color(0xFF16A34A), size: 30),
        ),
        const SizedBox(height: 16),
        const Text(
          'SOS alert sent',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        const Text(
          'GTS support and your emergency contacts have been notified with the driver\'s live location. Stay on the app for updates.',
          style: TextStyle(fontSize: 13.5, color: Color(0xFF64748B), height: 1.4),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: onClose,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: const Text('Done', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
