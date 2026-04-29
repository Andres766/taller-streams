import 'package:flutter/material.dart';

import '../models/vital_thresholds.dart';

/// Muestra un bottom sheet para que el médico ajuste los umbrales de alerta
/// de un paciente específico. Llama [onSave] con los nuevos valores.
void showThresholdsSheet(
  BuildContext context,
  VitalThresholds current,
  void Function(VitalThresholds) onSave,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ThresholdsSheet(current: current, onSave: onSave),
  );
}

class _ThresholdsSheet extends StatefulWidget {
  const _ThresholdsSheet({required this.current, required this.onSave});

  final VitalThresholds current;
  final void Function(VitalThresholds) onSave;

  @override
  State<_ThresholdsSheet> createState() => _ThresholdsSheetState();
}

class _ThresholdsSheetState extends State<_ThresholdsSheet> {
  late double _hrCriticalLow;
  late double _hrWarningLow;
  late double _hrWarningHigh;
  late double _hrCriticalHigh;

  late double _spo2CriticalLow;
  late double _spo2WarningLow;

  late double _tempCriticalLow;
  late double _tempWarningLow;
  late double _tempWarningHigh;
  late double _tempCriticalHigh;

  late double _bpSystolicWarningHigh;
  late double _bpSystolicCriticalHigh;
  late double _bpDiastolicWarningHigh;
  late double _bpDiastolicCriticalHigh;

  @override
  void initState() {
    super.initState();
    final t = widget.current;
    _hrCriticalLow = t.hrCriticalLow;
    _hrWarningLow = t.hrWarningLow;
    _hrWarningHigh = t.hrWarningHigh;
    _hrCriticalHigh = t.hrCriticalHigh;
    _spo2CriticalLow = t.spo2CriticalLow;
    _spo2WarningLow = t.spo2WarningLow;
    _tempCriticalLow = t.tempCriticalLow;
    _tempWarningLow = t.tempWarningLow;
    _tempWarningHigh = t.tempWarningHigh;
    _tempCriticalHigh = t.tempCriticalHigh;
    _bpSystolicWarningHigh = t.bpSystolicWarningHigh.toDouble();
    _bpSystolicCriticalHigh = t.bpSystolicCriticalHigh.toDouble();
    _bpDiastolicWarningHigh = t.bpDiastolicWarningHigh.toDouble();
    _bpDiastolicCriticalHigh = t.bpDiastolicCriticalHigh.toDouble();
  }

  VitalThresholds _build() => widget.current.copyWith(
        hrCriticalLow: _hrCriticalLow,
        hrWarningLow: _hrWarningLow,
        hrWarningHigh: _hrWarningHigh,
        hrCriticalHigh: _hrCriticalHigh,
        spo2CriticalLow: _spo2CriticalLow,
        spo2WarningLow: _spo2WarningLow,
        tempCriticalLow: _tempCriticalLow,
        tempWarningLow: _tempWarningLow,
        tempWarningHigh: _tempWarningHigh,
        tempCriticalHigh: _tempCriticalHigh,
        bpSystolicWarningHigh: _bpSystolicWarningHigh.round(),
        bpSystolicCriticalHigh: _bpSystolicCriticalHigh.round(),
        bpDiastolicWarningHigh: _bpDiastolicWarningHigh.round(),
        bpDiastolicCriticalHigh: _bpDiastolicCriticalHigh.round(),
      );

  void _resetDefaults() {
    const d = VitalThresholds();
    setState(() {
      _hrCriticalLow = d.hrCriticalLow;
      _hrWarningLow = d.hrWarningLow;
      _hrWarningHigh = d.hrWarningHigh;
      _hrCriticalHigh = d.hrCriticalHigh;
      _spo2CriticalLow = d.spo2CriticalLow;
      _spo2WarningLow = d.spo2WarningLow;
      _tempCriticalLow = d.tempCriticalLow;
      _tempWarningLow = d.tempWarningLow;
      _tempWarningHigh = d.tempWarningHigh;
      _tempCriticalHigh = d.tempCriticalHigh;
      _bpSystolicWarningHigh = d.bpSystolicWarningHigh.toDouble();
      _bpSystolicCriticalHigh = d.bpSystolicCriticalHigh.toDouble();
      _bpDiastolicWarningHigh = d.bpDiastolicWarningHigh.toDouble();
      _bpDiastolicCriticalHigh = d.bpDiastolicCriticalHigh.toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final handleColor = isDark ? Colors.white24 : Colors.black12;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 32,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: handleColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Color(0xFF6366F1),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Umbrales de alerta',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Personaliza los límites clínicos para este paciente',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _resetDefaults,
                    child: const Text(
                      'Restablecer',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Sliders
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  _Section(
                    icon: Icons.favorite_rounded,
                    color: const Color(0xFFF43F5E),
                    title: 'Frecuencia cardíaca',
                    unit: 'bpm',
                    children: [
                      _ThresholdSlider(
                        label: 'Crítico bajo',
                        value: _hrCriticalLow,
                        min: 30,
                        max: 60,
                        level: _ThresholdLevel.critical,
                        onChanged: (v) => setState(() => _hrCriticalLow = v),
                      ),
                      _ThresholdSlider(
                        label: 'Aviso bajo',
                        value: _hrWarningLow,
                        min: _hrCriticalLow,
                        max: 80,
                        level: _ThresholdLevel.warning,
                        onChanged: (v) => setState(() => _hrWarningLow = v),
                      ),
                      _ThresholdSlider(
                        label: 'Aviso alto',
                        value: _hrWarningHigh,
                        min: 80,
                        max: 140,
                        level: _ThresholdLevel.warning,
                        onChanged: (v) => setState(() => _hrWarningHigh = v),
                      ),
                      _ThresholdSlider(
                        label: 'Crítico alto',
                        value: _hrCriticalHigh,
                        min: _hrWarningHigh,
                        max: 180,
                        level: _ThresholdLevel.critical,
                        onChanged: (v) => setState(() => _hrCriticalHigh = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _Section(
                    icon: Icons.bubble_chart_rounded,
                    color: const Color(0xFF0EA5E9),
                    title: 'Saturación de O₂',
                    unit: '%',
                    children: [
                      _ThresholdSlider(
                        label: 'Crítico bajo',
                        value: _spo2CriticalLow,
                        min: 70,
                        max: 93,
                        level: _ThresholdLevel.critical,
                        onChanged: (v) => setState(() => _spo2CriticalLow = v),
                      ),
                      _ThresholdSlider(
                        label: 'Aviso bajo',
                        value: _spo2WarningLow,
                        min: _spo2CriticalLow,
                        max: 98,
                        level: _ThresholdLevel.warning,
                        onChanged: (v) => setState(() => _spo2WarningLow = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _Section(
                    icon: Icons.thermostat_rounded,
                    color: const Color(0xFFF97316),
                    title: 'Temperatura',
                    unit: '°C',
                    children: [
                      _ThresholdSlider(
                        label: 'Crítico bajo',
                        value: _tempCriticalLow,
                        min: 32.0,
                        max: 36.0,
                        divisions: 40,
                        level: _ThresholdLevel.critical,
                        onChanged: (v) => setState(() => _tempCriticalLow = v),
                      ),
                      _ThresholdSlider(
                        label: 'Aviso bajo',
                        value: _tempWarningLow,
                        min: _tempCriticalLow,
                        max: 37.0,
                        divisions: 20,
                        level: _ThresholdLevel.warning,
                        onChanged: (v) => setState(() => _tempWarningLow = v),
                      ),
                      _ThresholdSlider(
                        label: 'Aviso alto',
                        value: _tempWarningHigh,
                        min: 37.0,
                        max: 39.0,
                        divisions: 20,
                        level: _ThresholdLevel.warning,
                        onChanged: (v) => setState(() => _tempWarningHigh = v),
                      ),
                      _ThresholdSlider(
                        label: 'Crítico alto',
                        value: _tempCriticalHigh,
                        min: _tempWarningHigh,
                        max: 42.0,
                        divisions: 35,
                        level: _ThresholdLevel.critical,
                        onChanged: (v) => setState(() => _tempCriticalHigh = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _Section(
                    icon: Icons.speed_rounded,
                    color: const Color(0xFF8B5CF6),
                    title: 'Presión arterial sistólica',
                    unit: 'mmHg',
                    children: [
                      _ThresholdSlider(
                        label: 'Aviso alto',
                        value: _bpSystolicWarningHigh,
                        min: 100,
                        max: 160,
                        level: _ThresholdLevel.warning,
                        onChanged: (v) =>
                            setState(() => _bpSystolicWarningHigh = v),
                      ),
                      _ThresholdSlider(
                        label: 'Crítico alto',
                        value: _bpSystolicCriticalHigh,
                        min: _bpSystolicWarningHigh,
                        max: 220,
                        level: _ThresholdLevel.critical,
                        onChanged: (v) =>
                            setState(() => _bpSystolicCriticalHigh = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _Section(
                    icon: Icons.speed_rounded,
                    color: const Color(0xFF8B5CF6),
                    title: 'Presión arterial diastólica',
                    unit: 'mmHg',
                    children: [
                      _ThresholdSlider(
                        label: 'Aviso alto',
                        value: _bpDiastolicWarningHigh,
                        min: 60,
                        max: 110,
                        level: _ThresholdLevel.warning,
                        onChanged: (v) =>
                            setState(() => _bpDiastolicWarningHigh = v),
                      ),
                      _ThresholdSlider(
                        label: 'Crítico alto',
                        value: _bpDiastolicCriticalHigh,
                        min: _bpDiastolicWarningHigh,
                        max: 140,
                        level: _ThresholdLevel.critical,
                        onChanged: (v) =>
                            setState(() => _bpDiastolicCriticalHigh = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      widget.onSave(_build());
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text(
                      'Guardar umbrales',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

enum _ThresholdLevel { warning, critical }

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.color,
    required this.title,
    required this.unit,
    required this.children,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String unit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '($unit)',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _ThresholdSlider extends StatelessWidget {
  const _ThresholdSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.level,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final _ThresholdLevel level;
  final ValueChanged<double> onChanged;
  final int? divisions;

  Color get _levelColor => level == _ThresholdLevel.critical
      ? const Color(0xFFF43F5E)
      : const Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    final safeMax = max > min ? max : min + 1;
    final safeValue = value.clamp(min, safeMax);
    final displayValue = value >= 10
        ? value.round().toString()
        : value.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _levelColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                activeTrackColor: _levelColor,
                thumbColor: _levelColor,
                inactiveTrackColor: _levelColor.withValues(alpha: 0.18),
                overlayColor: _levelColor.withValues(alpha: 0.12),
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                value: safeValue,
                min: min,
                max: safeMax,
                divisions: divisions ?? (safeMax - min).round().clamp(1, 200),
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 42,
            child: Text(
              displayValue,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _levelColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
