import 'package:flutter/material.dart';

import 'screens/patient_list_screen.dart';

void main() {
  runApp(const MediStreamApp());
}

class MediStreamApp extends StatelessWidget {
  const MediStreamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediStream UCI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        fontFamily: 'Roboto',
      ),
      home: const PatientListScreen(),
    );
  }
}
