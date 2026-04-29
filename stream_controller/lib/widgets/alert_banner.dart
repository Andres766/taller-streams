import 'package:flutter/material.dart';

import '../models/vital_alert.dart';

class AlertBanner extends StatefulWidget {
  const AlertBanner({super.key, required this.alert});

  final VitalAlert? alert;

  @override
  State<AlertBanner> createState() => _AlertBannerState();
}

class _AlertBannerState extends State<AlertBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _borderWidth;
  late final Animation<double> _bgOpacity;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _borderWidth = Tween<double>(begin: 1.5, end: 3.5).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );
    _bgOpacity = Tween<double>(begin: 0.10, end: 0.22).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );
    _updateAnimation();
  }

  @override
  void didUpdateWidget(AlertBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.alert?.level != widget.alert?.level ||
        oldWidget.alert?.timestamp != widget.alert?.timestamp) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    if (widget.alert?.level == AlertLevel.critical) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Color _color() {
    if (widget.alert == null) return const Color(0xFF22C55E);
    switch (widget.alert!.level) {
      case AlertLevel.normal:
        return const Color(0xFF22C55E);
      case AlertLevel.warning:
        return const Color(0xFFF59E0B);
      case AlertLevel.critical:
        return const Color(0xFFEF4444);
    }
  }

  IconData _icon() {
    if (widget.alert == null) return Icons.check_circle_outline;
    switch (widget.alert!.level) {
      case AlertLevel.normal:
        return Icons.check_circle_outline;
      case AlertLevel.warning:
        return Icons.warning_amber_rounded;
      case AlertLevel.critical:
        return Icons.crisis_alert;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    final isEmpty = widget.alert == null;
    final isCritical = widget.alert?.level == AlertLevel.critical;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isCritical ? _bgOpacity.value : 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color.withValues(alpha: isCritical ? 0.85 : 0.4),
              width: isCritical ? _borderWidth.value : 1.0,
            ),
            boxShadow: isCritical
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: _bgOpacity.value * 0.6),
                      blurRadius: 12,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(_icon(), color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEmpty
                          ? 'Paciente estable'
                          : isCritical
                              ? 'ALERTA CRÍTICA'
                              : 'Última alerta',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEmpty
                          ? 'Todos los signos vitales dentro del rango normal'
                          : widget.alert!.message,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isEmpty)
                Text(
                  _formatTime(widget.alert!.timestamp),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }
}
