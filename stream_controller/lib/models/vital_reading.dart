enum VitalType { heartRate, oxygen, temperature, bloodPressure }

extension VitalTypeX on VitalType {
  String get label {
    switch (this) {
      case VitalType.heartRate:
        return 'Frecuencia cardiaca';
      case VitalType.oxygen:
        return 'Saturación de O₂';
      case VitalType.temperature:
        return 'Temperatura';
      case VitalType.bloodPressure:
        return 'Presión arterial';
    }
  }

  String get unit {
    switch (this) {
      case VitalType.heartRate:
        return 'bpm';
      case VitalType.oxygen:
        return '%';
      case VitalType.temperature:
        return '°C';
      case VitalType.bloodPressure:
        return 'mmHg';
    }
  }
}

class VitalReading {
  final double value;
  final DateTime timestamp;

  VitalReading(this.value) : timestamp = DateTime.now();
}

class BloodPressureReading {
  final int systolic;
  final int diastolic;
  final DateTime timestamp;

  BloodPressureReading(this.systolic, this.diastolic)
      : timestamp = DateTime.now();

  @override
  String toString() => '$systolic/$diastolic';
}
