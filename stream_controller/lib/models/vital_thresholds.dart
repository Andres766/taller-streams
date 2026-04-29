class VitalThresholds {
  final double hrCriticalLow;
  final double hrWarningLow;
  final double hrWarningHigh;
  final double hrCriticalHigh;

  final double spo2CriticalLow;
  final double spo2WarningLow;

  final double tempCriticalLow;
  final double tempWarningLow;
  final double tempWarningHigh;
  final double tempCriticalHigh;

  final int bpSystolicCriticalLow;
  final int bpSystolicWarningLow;
  final int bpSystolicWarningHigh;
  final int bpSystolicCriticalHigh;
  final int bpDiastolicWarningHigh;
  final int bpDiastolicCriticalHigh;

  const VitalThresholds({
    this.hrCriticalLow = 50,
    this.hrWarningLow = 60,
    this.hrWarningHigh = 110,
    this.hrCriticalHigh = 130,
    this.spo2CriticalLow = 90,
    this.spo2WarningLow = 95,
    this.tempCriticalLow = 35.5,
    this.tempWarningLow = 36.0,
    this.tempWarningHigh = 37.6,
    this.tempCriticalHigh = 38.5,
    this.bpSystolicCriticalLow = 80,
    this.bpSystolicWarningLow = 90,
    this.bpSystolicWarningHigh = 140,
    this.bpSystolicCriticalHigh = 160,
    this.bpDiastolicWarningHigh = 90,
    this.bpDiastolicCriticalHigh = 100,
  });

  VitalThresholds copyWith({
    double? hrCriticalLow,
    double? hrWarningLow,
    double? hrWarningHigh,
    double? hrCriticalHigh,
    double? spo2CriticalLow,
    double? spo2WarningLow,
    double? tempCriticalLow,
    double? tempWarningLow,
    double? tempWarningHigh,
    double? tempCriticalHigh,
    int? bpSystolicCriticalLow,
    int? bpSystolicWarningLow,
    int? bpSystolicWarningHigh,
    int? bpSystolicCriticalHigh,
    int? bpDiastolicWarningHigh,
    int? bpDiastolicCriticalHigh,
  }) {
    return VitalThresholds(
      hrCriticalLow: hrCriticalLow ?? this.hrCriticalLow,
      hrWarningLow: hrWarningLow ?? this.hrWarningLow,
      hrWarningHigh: hrWarningHigh ?? this.hrWarningHigh,
      hrCriticalHigh: hrCriticalHigh ?? this.hrCriticalHigh,
      spo2CriticalLow: spo2CriticalLow ?? this.spo2CriticalLow,
      spo2WarningLow: spo2WarningLow ?? this.spo2WarningLow,
      tempCriticalLow: tempCriticalLow ?? this.tempCriticalLow,
      tempWarningLow: tempWarningLow ?? this.tempWarningLow,
      tempWarningHigh: tempWarningHigh ?? this.tempWarningHigh,
      tempCriticalHigh: tempCriticalHigh ?? this.tempCriticalHigh,
      bpSystolicCriticalLow: bpSystolicCriticalLow ?? this.bpSystolicCriticalLow,
      bpSystolicWarningLow: bpSystolicWarningLow ?? this.bpSystolicWarningLow,
      bpSystolicWarningHigh: bpSystolicWarningHigh ?? this.bpSystolicWarningHigh,
      bpSystolicCriticalHigh: bpSystolicCriticalHigh ?? this.bpSystolicCriticalHigh,
      bpDiastolicWarningHigh: bpDiastolicWarningHigh ?? this.bpDiastolicWarningHigh,
      bpDiastolicCriticalHigh: bpDiastolicCriticalHigh ?? this.bpDiastolicCriticalHigh,
    );
  }
}
