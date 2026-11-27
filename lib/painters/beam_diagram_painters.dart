import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../models/beam_models.dart';

class BeamForcePainter extends CustomPainter {
  const BeamForcePainter({
    required this.length,
    required this.load,
    required this.position,
    required this.reactionA,
    required this.mode,
    required this.diagram,
  });

  final double length;
  final double load;
  final double position;
  final double reactionA;
  final BeamLoadMode mode;
  final BeamGraphKind diagram;

  double _shear(double x) => mode == BeamLoadMode.point
      ? reactionA - (x >= position ? load : 0)
      : reactionA - load * x;

  double _moment(double x) => mode == BeamLoadMode.point
      ? reactionA * x - load * math.max(0, x - position)
      : reactionA * x - load * x * x / 2;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = EdgeInsets.fromLTRB(48, 25, 30, 30);
    final plot = Rect.fromLTRB(
      pad.left,
      pad.top,
      size.width - pad.right,
      size.height - pad.bottom,
    );
    if (plot.width <= 0 || plot.height <= 0 || length <= 0) return;

    final grid = Paint()
      ..color = LabColors.grid.withValues(alpha: .75)
      ..strokeWidth = .7;
    for (var i = 0; i <= 4; i++) {
      final y = plot.top + plot.height * i / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
    }
    for (var i = 0; i <= 6; i++) {
      final x = plot.left + plot.width * i / 6;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
    }

    final samples = 72;
    final values = <double>[
      for (var i = 0; i <= samples; i++)
        diagram == BeamGraphKind.shear
            ? _shear(length * i / samples)
            : _moment(length * i / samples),
    ];
    final minValue = math.min(0, values.reduce(math.min));
    final maxValue = math.max(0, values.reduce(math.max));
    final range = math.max(maxValue - minValue, 1e-6);
    final baselineY = plot.bottom - (0 - minValue) / range * plot.height;
    final baseline = Paint()
      ..color = LabColors.muted.withValues(alpha: .9)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(plot.left, baselineY),
      Offset(plot.right, baselineY),
      baseline,
    );

    Offset mapPoint(double x, double value) => Offset(
      plot.left + plot.width * x / length,
      plot.bottom - (value - minValue) / range * plot.height,
    );
    final path = Path();
    if (diagram == BeamGraphKind.shear && mode == BeamLoadMode.point) {
      final before = reactionA;
      final after = reactionA - load;
      path
        ..moveTo(plot.left, mapPoint(0, before).dy)
        ..lineTo(mapPoint(position, before).dx, mapPoint(position, before).dy)
        ..lineTo(mapPoint(position, after).dx, mapPoint(position, after).dy)
        ..lineTo(plot.right, mapPoint(length, after).dy)
        ..lineTo(plot.right, baselineY);
    } else {
      for (var index = 0; index < values.length; index++) {
        final x = plot.left + plot.width * index / samples;
        final y =
            plot.bottom - (values[index] - minValue) / range * plot.height;
        if (index == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      if (diagram == BeamGraphKind.shear) {
        path.lineTo(plot.right, baselineY);
      }
    }
    if (diagram == BeamGraphKind.moment) {
      final fill = Path.from(path)
        ..lineTo(plot.right, baselineY)
        ..lineTo(plot.left, baselineY)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..color = LabColors.teal.withValues(alpha: .14)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = diagram == BeamGraphKind.shear
            ? LabColors.amber
            : LabColors.teal
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );

    if (diagram == BeamGraphKind.shear) {
      _dot(
        canvas,
        Offset(plot.left, baselineY - _shear(0) / range * plot.height),
        LabColors.amber,
      );
      _label(
        canvas,
        'Vₐ = ${_fmt(reactionA)} kN',
        Offset(plot.left + 5, plot.top + 2),
        LabColors.amber,
      );
      _label(
        canvas,
        'Vᵦ = 0',
        Offset(plot.right - 45, plot.bottom - 16),
        LabColors.amber,
      );
      _label(
        canvas,
        'V_B⁻ = ${_fmt(_shear(length))} kN',
        Offset(plot.right - 142, plot.top + 2),
        LabColors.amber,
      );
      if (mode == BeamLoadMode.point) {
        final x = plot.left + plot.width * position / length;
        canvas.drawLine(
          Offset(x, plot.top),
          Offset(x, plot.bottom),
          Paint()..color = LabColors.amber.withValues(alpha: .3),
        );
        _label(canvas, 'P', Offset(x + 4, plot.top + 2), LabColors.amber);
      }
    } else {
      final xMax = mode == BeamLoadMode.point ? position : length / 2;
      final mMax = mode == BeamLoadMode.point
          ? reactionA * position
          : load * length * length / 8;
      final point = Offset(
        plot.left + plot.width * xMax / length,
        plot.bottom - (mMax - minValue) / range * plot.height,
      );
      _dot(canvas, point, LabColors.amber, radius: 4);
      _label(
        canvas,
        'M_max = ${_fmt(mMax)} kN·m',
        Offset((point.dx + 8).clamp(plot.left, plot.right - 130), plot.top + 2),
        LabColors.amber,
      );
    }
    _label(canvas, '0', Offset(plot.left - 19, baselineY - 5), LabColors.muted);
    _label(
      canvas,
      '${_fmt(length)} m',
      Offset(plot.right - 36, plot.bottom + 8),
      LabColors.muted,
    );
  }

  void _dot(Canvas canvas, Offset point, Color color, {double radius = 3}) {
    canvas.drawCircle(point, radius, Paint()..color = color);
  }

  void _label(Canvas canvas, String text, Offset at, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  String _fmt(double value) =>
      value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

  @override
  bool shouldRepaint(covariant BeamForcePainter oldDelegate) =>
      length != oldDelegate.length ||
      load != oldDelegate.load ||
      position != oldDelegate.position ||
      reactionA != oldDelegate.reactionA ||
      mode != oldDelegate.mode ||
      diagram != oldDelegate.diagram;
}

class BeamDeflectionPainter extends CustomPainter {
  const BeamDeflectionPainter({
    required this.length,
    required this.position,
    required this.mode,
  });

  final double length;
  final double position;
  final BeamLoadMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0;
    const right = 22.0;
    const baseline = 35.0;
    final span = math.max(1, size.width - left - right);
    final grid = Paint()
      ..color = LabColors.grid.withValues(alpha: .7)
      ..strokeWidth = .7;
    canvas.drawLine(
      const Offset(left, baseline),
      Offset(size.width - right, baseline),
      grid,
    );
    final path = Path();
    const count = 80;
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final shape = mode == BeamLoadMode.distributed
          ? math.sin(math.pi * t)
          : _pointDeflection(t, (position / length).clamp(.001, .999));
      final point = Offset(left + span * t, baseline + shape * 24);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    _drawDashed(canvas, path);
    canvas.drawCircle(
      Offset(left, baseline),
      3,
      Paint()..color = LabColors.amber,
    );
    canvas.drawCircle(
      Offset(left + span, baseline),
      3,
      Paint()..color = LabColors.amber,
    );
  }

  double _pointDeflection(double t, double a) {
    final b = 1 - a;
    final peak = math.max(2 * a * a * b * b, 1e-6);
    if (t <= a) {
      return b * t * (1 - b * b - t * t) / peak;
    }
    final s = 1 - t;
    return a * s * (1 - a * a - s * s) / peak;
  }

  void _drawDashed(Canvas canvas, Path path) {
    final metrics = path.computeMetrics().toList();
    final paint = Paint()
      ..color = LabColors.teal
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final metric in metrics) {
      for (var start = 0.0; start < metric.length; start += 10) {
        canvas.drawPath(
          metric.extractPath(start, math.min(start + 5, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant BeamDeflectionPainter oldDelegate) =>
      length != oldDelegate.length ||
      position != oldDelegate.position ||
      mode != oldDelegate.mode;
}
