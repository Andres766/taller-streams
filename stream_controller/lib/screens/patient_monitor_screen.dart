import 'dart:async';

import 'package:flutter/material.dart';

import '../models/patient.dart';
import '../models/vital_alert.dart';
import '../models/vital_reading.dart';
import '../models/vital_thresholds.dart';
import '../services/vital_signs_service.dart';
import '../widgets/alert_banner.dart';
import '../widgets/thresholds_sheet.dart';
import '../widgets/vital_card.dart';

class PatientMonitorScreen extends StatefulWidget {
  const PatientMonitorScreen({super.key, required this.patient});

  final Patient patient;

  @override
  State<PatientMonitorScreen> createState() => _PatientMonitorScreenState();
}

class _PatientMonitorScreenState extends State<PatientMonitorScreen> {
  late final VitalSignsService _service;
  late final StreamSubscription<VitalAlert> _alertSub;
  VitalAlert? _lastAlert;
  VitalThresholds _thresholds = const VitalThresholds();

  @override
  void initState() {
    super.initState();
    _service = VitalSignsService(widget.patient)..start();
    _alertSub = _service.alertStream.listen((alert) {
      if (!mounted) return;
      setState(() => _lastAlert = alert);
    });
  }

  @override
  void dispose() {
    _alertSub.cancel();
    _service.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_service.isRunning) {
        _service.stop();
      } else {
        _service.start();
      }
    });
  }

  void _injectCritical() => _service.injectCriticalEvent();

  void _openThresholds() {
    showThresholdsSheet(context, _thresholds, (updated) {
      setState(() {
        _thresholds = updated;
        _service.thresholds = updated;
      });
    });
  }

  void _showVitalDetail({
    required String label,
    required String unit,
    required List<double> values,
    required Color color,
  }) {
    if (values.isEmpty) return;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final avg = values.reduce((a, b) => a + b) / values.length;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _VitalDetailSheet(
        label: label,
        unit: unit,
        color: color,
        min: min,
        max: max,
        avg: avg,
        history: values,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: const Color(0xFF0F172A),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              patient.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              '${patient.room} · ${patient.diagnosis}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Ajustar umbrales',
            onPressed: _openThresholds,
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: _service.isRunning ? 'Pausar streams' : 'Reanudar streams',
            onPressed: _toggle,
            icon: Icon(
              _service.isRunning ? Icons.pause_circle : Icons.play_circle,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          AlertBanner(alert: _lastAlert),
          const SizedBox(height: 16),
          _StreamStatusBar(isRunning: _service.isRunning),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth > 600;
              final cards = _buildCards();
              if (twoColumns) {
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.35,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: cards,
                );
              }
              return Column(
                children: [
                  for (final c in cards) ...[c, const SizedBox(height: 12)],
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _AlertHistoryCard(service: _service),
          const SizedBox(height: 20),
          _ActionButtons(
            onInjectCritical: _injectCritical,
            onToggle: _toggle,
            isRunning: _service.isRunning,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCards() {
    final t = _thresholds;
    return [
      StreamBuilder<VitalReading>(
        stream: _service.heartRateStream,
        builder: (context, snapshot) {
          final value = snapshot.data?.value ?? 0;
          final level = _heartRateLevel(value, t);
          return VitalCard(
            icon: Icons.favorite_rounded,
            label: VitalType.heartRate.label,
            value: snapshot.hasData ? value.toStringAsFixed(0) : '--',
            unit: VitalType.heartRate.unit,
            history: _service.heartRateHistory.map((r) => r.value).toList(),
            color: const Color(0xFFF43F5E),
            level: level,
            minRange: 40,
            maxRange: 160,
            subtitle: 'Normal: ${t.hrWarningLow.round()}–${t.hrWarningHigh.round()} bpm',
            showPulse: true,
            onTap: () => _showVitalDetail(
              label: VitalType.heartRate.label,
              unit: VitalType.heartRate.unit,
              values: _service.heartRateHistory.map((r) => r.value).toList(),
              color: const Color(0xFFF43F5E),
            ),
          );
        },
      ),
      StreamBuilder<VitalReading>(
        stream: _service.oxygenStream,
        builder: (context, snapshot) {
          final value = snapshot.data?.value ?? 0;
          final level = _oxygenLevel(value, t);
          return VitalCard(
            icon: Icons.bubble_chart_rounded,
            label: VitalType.oxygen.label,
            value: snapshot.hasData ? value.toStringAsFixed(0) : '--',
            unit: VitalType.oxygen.unit,
            history: _service.oxygenHistory.map((r) => r.value).toList(),
            color: const Color(0xFF0EA5E9),
            level: level,
            minRange: 80,
            maxRange: 100,
            subtitle: 'Aviso: < ${t.spo2WarningLow.round()}%  Crítico: < ${t.spo2CriticalLow.round()}%',
            onTap: () => _showVitalDetail(
              label: VitalType.oxygen.label,
              unit: VitalType.oxygen.unit,
              values: _service.oxygenHistory.map((r) => r.value).toList(),
              color: const Color(0xFF0EA5E9),
            ),
          );
        },
      ),
      StreamBuilder<VitalReading>(
        stream: _service.temperatureStream,
        builder: (context, snapshot) {
          final value = snapshot.data?.value ?? 0;
          final level = _temperatureLevel(value, t);
          return VitalCard(
            icon: Icons.thermostat_rounded,
            label: VitalType.temperature.label,
            value: snapshot.hasData ? value.toStringAsFixed(1) : '--',
            unit: VitalType.temperature.unit,
            history: _service.temperatureHistory.map((r) => r.value).toList(),
            color: const Color(0xFFF97316),
            level: level,
            minRange: 35,
            maxRange: 40,
            subtitle: 'Normal: ${t.tempWarningLow.toStringAsFixed(1)}–${t.tempWarningHigh.toStringAsFixed(1)}°C',
            onTap: () => _showVitalDetail(
              label: VitalType.temperature.label,
              unit: VitalType.temperature.unit,
              values:
                  _service.temperatureHistory.map((r) => r.value).toList(),
              color: const Color(0xFFF97316),
            ),
          );
        },
      ),
      StreamBuilder<BloodPressureReading>(
        stream: _service.bloodPressureStream,
        builder: (context, snapshot) {
          final reading = snapshot.data;
          final level =
              reading == null ? AlertLevel.normal : _bloodPressureLevel(reading, t);
          return VitalCard(
            icon: Icons.speed_rounded,
            label: VitalType.bloodPressure.label,
            value: reading == null
                ? '--'
                : '${reading.systolic}/${reading.diastolic}',
            unit: VitalType.bloodPressure.unit,
            history: _service.bloodPressureHistory
                .map((r) => r.systolic.toDouble())
                .toList(),
            color: const Color(0xFF8B5CF6),
            level: level,
            minRange: 70,
            maxRange: 200,
            subtitle: 'Crítico sistólica ≥ ${t.bpSystolicCriticalHigh} mmHg',
            onTap: () => _showVitalDetail(
              label: VitalType.bloodPressure.label,
              unit: 'mmHg (sistólica)',
              values: _service.bloodPressureHistory
                  .map((r) => r.systolic.toDouble())
                  .toList(),
              color: const Color(0xFF8B5CF6),
            ),
          );
        },
      ),
    ];
  }

  AlertLevel _heartRateLevel(double v, VitalThresholds t) {
    if (v == 0) return AlertLevel.normal;
    if (v < t.hrCriticalLow || v > t.hrCriticalHigh) return AlertLevel.critical;
    if (v < t.hrWarningLow || v > t.hrWarningHigh) return AlertLevel.warning;
    return AlertLevel.normal;
  }

  AlertLevel _oxygenLevel(double v, VitalThresholds t) {
    if (v == 0) return AlertLevel.normal;
    if (v < t.spo2CriticalLow) return AlertLevel.critical;
    if (v < t.spo2WarningLow) return AlertLevel.warning;
    return AlertLevel.normal;
  }

  AlertLevel _temperatureLevel(double v, VitalThresholds t) {
    if (v == 0) return AlertLevel.normal;
    if (v >= t.tempCriticalHigh || v <= t.tempCriticalLow) {
      return AlertLevel.critical;
    }
    if (v >= t.tempWarningHigh || v < t.tempWarningLow) return AlertLevel.warning;
    return AlertLevel.normal;
  }

  AlertLevel _bloodPressureLevel(BloodPressureReading r, VitalThresholds t) {
    if (r.systolic >= t.bpSystolicCriticalHigh ||
        r.systolic <= t.bpSystolicCriticalLow ||
        r.diastolic >= t.bpDiastolicCriticalHigh) {
      return AlertLevel.critical;
    }
    if (r.systolic >= t.bpSystolicWarningHigh ||
        r.systolic <= t.bpSystolicWarningLow ||
        r.diastolic >= t.bpDiastolicWarningHigh) {
      return AlertLevel.warning;
    }
    return AlertLevel.normal;
  }
}

// ── Deep Dive Modal ──────────────────────────────────────────────────────────

class _VitalDetailSheet extends StatelessWidget {
  const _VitalDetailSheet({
    required this.label,
    required this.unit,
    required this.color,
    required this.min,
    required this.max,
    required this.avg,
    required this.history,
  });

  final String label;
  final String unit;
  final Color color;
  final double min;
  final double max;
  final double avg;
  final List<double> history;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(top: 64),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.bar_chart_rounded, color: color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Últimas ${history.length} lecturas',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _StatBox(
                      label: 'Mínimo',
                      value: _fmt(min),
                      unit: unit,
                      color: const Color(0xFF10B981),
                    ),
                    const SizedBox(width: 12),
                    _StatBox(
                      label: 'Promedio',
                      value: _fmt(avg),
                      unit: unit,
                      color: color,
                    ),
                    const SizedBox(width: 12),
                    _StatBox(
                      label: 'Máximo',
                      value: _fmt(max),
                      unit: unit,
                      color: const Color(0xFFF43F5E),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Tendencia de la sesión',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : const Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 8),
                _MiniChart(values: history, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
                height: 1.0,
              ),
            ),
            Text(
              unit,
              style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniChart extends StatelessWidget {
  const _MiniChart({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return const SizedBox(height: 80);
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final range = (max - min).abs();

    return SizedBox(
      height: 80,
      child: CustomPaint(
        size: Size.infinite,
        painter: _LinePainter(
          values: values,
          min: min,
          range: range == 0 ? 1 : range,
          color: color,
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.values,
    required this.min,
    required this.range,
    required this.color,
  });

  final List<double> values;
  final double min;
  final double range;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    for (var i = 0; i < values.length; i++) {
      final x = i / (values.length - 1) * size.width;
      final y = (1 - (values[i] - min) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fill);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.values != values;
}

// ── Stream Status Bar ────────────────────────────────────────────────────────

class _StreamStatusBar extends StatelessWidget {
  const _StreamStatusBar({required this.isRunning});

  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final color =
        isRunning ? const Color(0xFF10B981) : const Color(0xFF64748B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          _BlinkingDot(color: color, active: isRunning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isRunning
                  ? 'StreamControllers activos · transmitiendo lecturas'
                  : 'Streams pausados',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const Icon(Icons.stream, size: 18, color: Color(0xFF64748B)),
        ],
      ),
    );
  }
}

class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot({required this.color, required this.active});

  final Color color;
  final bool active;

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final opacity = widget.active ? (0.4 + _controller.value * 0.6) : 0.4;
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: opacity),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}

// ── Alert History ────────────────────────────────────────────────────────────

class _AlertHistoryCard extends StatelessWidget {
  const _AlertHistoryCard({required this.service});

  final VitalSignsService service;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history_rounded, size: 18, color: Color(0xFF334155)),
              SizedBox(width: 8),
              Text(
                'Historial de alertas',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StreamBuilder<VitalAlert>(
            stream: service.alertStream,
            builder: (context, _) {
              final alerts =
                  service.alertHistory.reversed.take(6).toList();
              if (alerts.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Aún no se han registrado alertas',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                    ),
                  ),
                );
              }
              return Column(
                children: [for (final a in alerts) _AlertRow(alert: a)],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});

  final VitalAlert alert;

  Color _color() {
    switch (alert.level) {
      case AlertLevel.normal:
        return const Color(0xFF10B981);
      case AlertLevel.warning:
        return const Color(0xFFF59E0B);
      case AlertLevel.critical:
        return const Color(0xFFF43F5E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              alert.message,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            _formatTime(alert.timestamp),
            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }
}

// ── Action Buttons ───────────────────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.onInjectCritical,
    required this.onToggle,
    required this.isRunning,
  });

  final VoidCallback onInjectCritical;
  final VoidCallback onToggle;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF43F5E),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: onInjectCritical,
            icon: const Icon(Icons.warning_amber_rounded),
            label: const Text('Simular evento crítico'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: Color(0xFF2563EB)),
              foregroundColor: const Color(0xFF2563EB),
            ),
            onPressed: onToggle,
            icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
            label: Text(isRunning ? 'Pausar' : 'Reanudar'),
          ),
        ),
      ],
    );
  }
}
