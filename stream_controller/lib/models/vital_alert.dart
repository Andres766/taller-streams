import 'vital_reading.dart';

enum AlertLevel { normal, warning, critical }

class VitalAlert {
  final VitalType type;
  final AlertLevel level;
  final String message;
  final DateTime timestamp;

  VitalAlert({
    required this.type,
    required this.level,
    required this.message,
  }) : timestamp = DateTime.now();
}
