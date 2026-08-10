import 'package:flutter/material.dart';

import 'screens/active_trip_screen.dart';

void main() {
  runApp(const GtsApp());
}

class GtsApp extends StatelessWidget {
  const GtsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GTS · Parent Trip Tracking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2455C9)),
        scaffoldBackgroundColor: const Color(0xFFF6F8FC),
        fontFamily: 'Roboto',
      ),
      home: const ActiveTripScreen(),
    );
  }
}
