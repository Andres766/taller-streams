import 'dart:async';
import 'dart:math';

import '../models/patient.dart';
import '../models/vital_alert.dart';
import '../models/vital_reading.dart';
import '../models/vital_thresholds.dart';

class VitalSignsService {
  VitalSignsService(this.patient) {
    _alertSubscriptions = [
      _heartRateController.stream.listen(_evaluateHeartRate),
      _oxygenController.stream.listen(_evaluateOxygen),
      _temperatureController.stream.listen(_evaluateTemperature),
      _bloodPressureController.stream.listen(_evaluateBloodPressure),
    ];
  }

  final Patient patient;
  final _random = Random();

  VitalThresholds thresholds = const VitalThresholds();

  final _heartRateController = StreamController<VitalReading>.broadcast();
  final _oxygenController = StreamController<VitalReading>.broadcast();
  final _temperatureController = StreamController<VitalReading>.broadcast();
  final _bloodPressureController =
      StreamController<BloodPressureReading>.broadcast();
  final _alertController = StreamController<VitalAlert>.broadcast();

  final List<VitalReading> heartRateHistory = [];
  final List<VitalReading> oxygenHistory = [];
  final List<VitalReading> temperatureHistory = [];
  final List<BloodPressureReading> bloodPressureHistory = [];
  final List<VitalAlert> alertHistory = [];

  late final List<StreamSubscription> _alertSubscriptions;

  Timer? _heartRateTimer;
  Timer? _oxygenTimer;
  Timer? _temperatureTimer;
  Timer? _bloodPressureTimer;

  double _currentHeartRate = 78;
  double _currentOxygen = 97;
  double _currentTemperature = 36.8;
  int _currentSystolic = 118;
  int _currentDiastolic = 78;

  bool _isRunning = false;
  bool get isRunning => _isRunning;

  Stream<VitalReading> get heartRateStream => _heartRateController.stream;
  Stream<VitalReading> get oxygenStream => _oxygenController.stream;
  Stream<VitalReading> get temperatureStream => _temperatureController.stream;
  Stream<BloodPressureReading> get bloodPressureStream =>
      _bloodPressureController.stream;
  Stream<VitalAlert> get alertStream => _alertController.stream;

  void start() {
    if (_isRunning) return;
    _isRunning = true;

    _heartRateTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      _currentHeartRate = _drift(_currentHeartRate, 2.5, 35, 180);
      final reading =
          VitalReading(double.parse(_currentHeartRate.toStringAsFixed(0)));
      heartRateHistory.add(reading);
      _trimHistory(heartRateHistory);
      _heartRateController.add(reading);
    });

    _oxygenTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      _currentOxygen = _drift(_currentOxygen, 0.4, 80, 100);
      final reading =
          VitalReading(double.parse(_currentOxygen.toStringAsFixed(0)));
      oxygenHistory.add(reading);
      _trimHistory(oxygenHistory);
      _oxygenController.add(reading);
    });

    _temperatureTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _currentTemperature = _drift(_currentTemperature, 0.15, 34, 41);
      final reading =
          VitalReading(double.parse(_currentTemperature.toStringAsFixed(1)));
      temperatureHistory.add(reading);
      _trimHistory(temperatureHistory);
      _temperatureController.add(reading);
    });

    _bloodPressureTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _currentSystolic =
          _drift(_currentSystolic.toDouble(), 4, 70, 200).round();
      _currentDiastolic =
          _drift(_currentDiastolic.toDouble(), 3, 40, 130).round();
      final reading = BloodPressureReading(_currentSystolic, _currentDiastolic);
      bloodPressureHistory.add(reading);
      _trimHistory(bloodPressureHistory);
      _bloodPressureController.add(reading);
    });
  }

  void stop() {
    _heartRateTimer?.cancel();
    _oxygenTimer?.cancel();
    _temperatureTimer?.cancel();
    _bloodPressureTimer?.cancel();
    _isRunning = false;
  }

  void injectCriticalEvent() {
    _currentHeartRate = 145 + _random.nextInt(15).toDouble();
    _currentOxygen = 86 - _random.nextInt(4).toDouble();
    _currentTemperature = 39.2 + _random.nextDouble();
    _currentSystolic = 165 + _random.nextInt(20);
    _currentDiastolic = 105 + _random.nextInt(15);
  }

  double _drift(double current, double maxStep, double min, double max) {
    final delta = (_random.nextDouble() * 2 - 1) * maxStep;
    final next = current + delta;
    if (next < min) return min;
    if (next > max) return max;
    return next;
  }

  void _trimHistory(List list, {int max = 30}) {
    if (list.length > max) {
      list.removeRange(0, list.length - max);
    }
  }

  void _evaluateHeartRate(VitalReading r) {
    final v = r.value;
    final t = thresholds;
    AlertLevel level;
    String message;
    if (v < t.hrCriticalLow || v > t.hrCriticalHigh) {
      level = AlertLevel.critical;
      message = v < t.hrCriticalLow
          ? 'Bradicardia severa: $v bpm'
          : 'Taquicardia severa: $v bpm';
    } else if (v < t.hrWarningLow || v > t.hrWarningHigh) {
      level = AlertLevel.warning;
      message = v < t.hrWarningLow
          ? 'Frecuencia cardiaca baja: $v bpm'
          : 'Frecuencia cardiaca elevada: $v bpm';
    } else {
      return;
    }
    _emitAlert(VitalType.heartRate, level, message);
  }

  void _evaluateOxygen(VitalReading r) {
    final v = r.value;
    final t = thresholds;
    AlertLevel level;
    String message;
    if (v < t.spo2CriticalLow) {
      level = AlertLevel.critical;
      message = 'Hipoxemia severa: SpO₂ ${v.toStringAsFixed(0)}%';
    } else if (v < t.spo2WarningLow) {
      level = AlertLevel.warning;
      message = 'Saturación de O₂ baja: ${v.toStringAsFixed(0)}%';
    } else {
      return;
    }
    _emitAlert(VitalType.oxygen, level, message);
  }

  void _evaluateTemperature(VitalReading r) {
    final v = r.value;
    final t = thresholds;
    AlertLevel level;
    String message;
    if (v >= t.tempCriticalHigh || v <= t.tempCriticalLow) {
      level = AlertLevel.critical;
      message = v >= t.tempCriticalHigh
          ? 'Fiebre alta: ${v.toStringAsFixed(1)}°C'
          : 'Hipotermia: ${v.toStringAsFixed(1)}°C';
    } else if (v >= t.tempWarningHigh || v < t.tempWarningLow) {
      level = AlertLevel.warning;
      message = v >= t.tempWarningHigh
          ? 'Temperatura elevada: ${v.toStringAsFixed(1)}°C'
          : 'Temperatura baja: ${v.toStringAsFixed(1)}°C';
    } else {
      return;
    }
    _emitAlert(VitalType.temperature, level, message);
  }

  void _evaluateBloodPressure(BloodPressureReading r) {
    final t = thresholds;
    AlertLevel level;
    String message;
    if (r.systolic >= t.bpSystolicCriticalHigh ||
        r.systolic <= t.bpSystolicCriticalLow ||
        r.diastolic >= t.bpDiastolicCriticalHigh) {
      level = AlertLevel.critical;
      message = 'Presión crítica: ${r.systolic}/${r.diastolic} mmHg';
    } else if (r.systolic >= t.bpSystolicWarningHigh ||
        r.systolic <= t.bpSystolicWarningLow ||
        r.diastolic >= t.bpDiastolicWarningHigh) {
      level = AlertLevel.warning;
      message = 'Presión fuera de rango: ${r.systolic}/${r.diastolic} mmHg';
    } else {
      return;
    }
    _emitAlert(VitalType.bloodPressure, level, message);
  }

  void _emitAlert(VitalType type, AlertLevel level, String message) {
    final alert = VitalAlert(type: type, level: level, message: message);
    alertHistory.add(alert);
    if (alertHistory.length > 50) {
      alertHistory.removeRange(0, alertHistory.length - 50);
    }
    _alertController.add(alert);
  }

  Future<void> dispose() async {
    stop();
    for (final sub in _alertSubscriptions) {
      await sub.cancel();
    }
    await _heartRateController.close();
    await _oxygenController.close();
    await _temperatureController.close();
    await _bloodPressureController.close();
    await _alertController.close();
  }
}
