import 'package:flutter/material.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    required this.color,
    this.minRange,
    this.maxRange,
  });

  final List<double> values;
  final Color color;
  final double? minRange;
  final double? maxRange;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SparklinePainter(
        values: values,
        color: color,
        minRange: minRange,
        maxRange: maxRange,
      ),
      size: const Size.fromHeight(60),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.values,
    required this.color,
    this.minRange,
    this.maxRange,
  });

  final List<double> values;
  final Color color;
  final double? minRange;
  final double? maxRange;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minV = minRange ??
        values.reduce((a, b) => a < b ? a : b) - 1;
    final maxV = maxRange ??
        values.reduce((a, b) => a > b ? a : b) + 1;
    final range = (maxV - minV).abs() < 0.1 ? 1.0 : (maxV - minV);

    final path = Path();
    final fillPath = Path();
    final stepX = size.width / (values.length - 1);

    for (var i = 0; i < values.length; i++) {
      final x = i * stepX;
      final normalized = ((values[i] - minV) / range).clamp(0.0, 1.0);
      final y = size.height - normalized * size.height;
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

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);

    final dotPaint = Paint()..color = color;
    final lastNormalized = ((values.last - minV) / range).clamp(0.0, 1.0);
    final lastY = size.height - lastNormalized * size.height;
    canvas.drawCircle(Offset(size.width, lastY), 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}
