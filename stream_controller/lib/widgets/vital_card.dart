import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/vital_alert.dart';
import 'sparkline.dart';

class VitalCard extends StatefulWidget {
  const VitalCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.history,
    required this.color,
    required this.level,
    this.minRange,
    this.maxRange,
    this.subtitle,
    this.showPulse = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final List<double> history;
  final Color color;
  final AlertLevel level;
  final double? minRange;
  final double? maxRange;
  final String? subtitle;

  /// Activa la animación de latido al cambiar el valor (ideal para FC).
  final bool showPulse;

  /// Callback para abrir el panel de detalle al tocar la tarjeta.
  final VoidCallback? onTap;

  @override
  State<VitalCard> createState() => _VitalCardState();
}

class _VitalCardState extends State<VitalCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _iconScale;
  late final Animation<double> _glowOpacity;
  String _prevValue = '';

  @override
  void initState() {
    super.initState();
    _prevValue = widget.value;
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _iconScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.22), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.22, end: 1.0), weight: 65),
    ]).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
    _glowOpacity = Tween<double>(begin: 0.0, end: 0.55)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(VitalCard old) {
    super.didUpdateWidget(old);
    if (widget.showPulse && widget.value != _prevValue) {
      _prevValue = widget.value;
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Color get _statusColor {
    switch (widget.level) {
      case AlertLevel.normal:
        return const Color(0xFF10B981); // Emerald-500
      case AlertLevel.warning:
        return const Color(0xFFF59E0B); // Amber-500
      case AlertLevel.critical:
        return const Color(0xFFF43F5E); // Rose-500
    }
  }

  String get _statusLabel {
    switch (widget.level) {
      case AlertLevel.normal:
        return 'Estable';
      case AlertLevel.warning:
        return 'Precaución';
      case AlertLevel.critical:
        return 'Crítico';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = _statusColor;
    final isCritical = widget.level == AlertLevel.critical;

    final cardBg = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.white.withValues(alpha: 0.88);
    final borderColor = isCritical
        ? status.withValues(alpha: 0.5)
        : (isDark
            ? Colors.white.withValues(alpha: 0.11)
            : Colors.white.withValues(alpha: 0.75));
    final textPrimary =
        isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final textSecondary =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.07),
                  blurRadius: 28,
                  spreadRadius: 0,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
                if (isCritical)
                  BoxShadow(
                    color: status.withValues(alpha: 0.28),
                    blurRadius: 22,
                    spreadRadius: 2,
                    offset: Offset.zero,
                  ),
                if (_pulse.isAnimating)
                  BoxShadow(
                    color: widget.color
                        .withValues(alpha: _glowOpacity.value * 0.5),
                    blurRadius: 24,
                    spreadRadius: 1,
                    offset: Offset.zero,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: borderColor,
                      width: isCritical ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Header(
                        icon: widget.icon,
                        label: widget.label,
                        color: widget.color,
                        statusLabel: _statusLabel,
                        statusColor: status,
                        iconScale: widget.showPulse ? _iconScale : null,
                        textPrimary: textPrimary,
                      ),
                      const SizedBox(height: 14),
                      _ValueRow(
                        value: widget.value,
                        unit: widget.unit,
                        statusColor: status,
                        textSecondary: textSecondary,
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle!,
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 52,
                        child: widget.history.length < 2
                            ? Center(
                                child: Text(
                                  'Esperando datos...',
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            : Sparkline(
                                values: widget.history,
                                color: widget.color,
                                minRange: widget.minRange,
                                maxRange: widget.maxRange,
                              ),
                      ),
                      if (widget.onTap != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.open_in_full_rounded,
                              size: 11,
                              color: textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ver detalle',
                              style: TextStyle(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.label,
    required this.color,
    required this.statusLabel,
    required this.statusColor,
    required this.textPrimary,
    this.iconScale,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String statusLabel;
  final Color statusColor;
  final Color textPrimary;
  final Animation<double>? iconScale;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: color, size: 20);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.22),
                color.withValues(alpha: 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: iconScale != null
              ? ScaleTransition(scale: iconScale!, child: iconWidget)
              : iconWidget,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: textPrimary,
            ),
          ),
        ),
        _StatusBadge(label: statusLabel, color: statusColor),
      ],
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.value,
    required this.unit,
    required this.statusColor,
    required this.textSecondary,
  });

  final String value;
  final String unit;
  final Color statusColor;
  final Color textSecondary;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            color: statusColor,
            height: 1.0,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          unit,
          style: TextStyle(
            color: textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.28), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
