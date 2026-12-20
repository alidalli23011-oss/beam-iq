import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../statics_engine.dart';

class SectionShapePainter extends CustomPainter {
  const SectionShapePainter({required this.parts, required this.result});

  final List<RectPart> parts;
  final SectionResult result;

  @override
  void paint(Canvas canvas, Size size) {
    if (parts.isEmpty) return;
    final minX = parts.map((part) => part.x).reduce(math.min);
    final minY = parts.map((part) => part.y).reduce(math.min);
    final maxX = parts.map((part) => part.x + part.width).reduce(math.max);
    final maxY = parts.map((part) => part.y + part.height).reduce(math.max);
    final boundsWidth = maxX - minX;
    final boundsHeight = maxY - minY;
    if (boundsWidth <= 0 || boundsHeight <= 0) return;
    const margin = 52.0;
    final scale = math.min(
      (size.width - margin * 2) / boundsWidth,
      (size.height - margin * 2) / boundsHeight,
    );
    final origin = Offset(
      (size.width - boundsWidth * scale) / 2 - minX * scale,
      (size.height + boundsHeight * scale) / 2 + minY * scale,
    );
    Offset map(double x, double y) =>
        Offset(origin.dx + x * scale, origin.dy - y * scale);

    final fill = Paint()
      ..color = LabColors.teal.withValues(alpha: .23)
      ..style = PaintingStyle.fill;
    final edge = Paint()
      ..color = LabColors.teal
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    if (parts.length == 1 && parts.first.label == 'مثلث') {
      final part = parts.first;
      final path = Path();
      final p1 = map(0, 0);
      final p2 = map(part.width, 0);
      final p3 = map(0, part.height);
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(p2.dx, p2.dy);
      path.lineTo(p3.dx, p3.dy);
      path.close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, edge);
    } else {
      for (final part in parts) {
        final topLeft = map(part.x, part.y + part.height);
        final rect = Rect.fromLTWH(
          topLeft.dx,
          topLeft.dy,
          part.width * scale,
          part.height * scale,
        );
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, edge);
      }
    }

    final axis = Paint()
      ..color = LabColors.amber
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    final center = map(result.xBar, result.yBar);
    canvas.drawLine(
      Offset(12, center.dy),
      Offset(size.width - 12, center.dy),
      axis,
    );
    canvas.drawLine(
      Offset(center.dx, 12),
      Offset(center.dx, size.height - 12),
      axis,
    );
    canvas.drawCircle(center, 5, Paint()..color = LabColors.amber);
    _drawLabel(
      canvas,
      'x̄=${_short(result.xBar)}',
      Offset(center.dx + 7, center.dy - 20),
    );
    _drawLabel(
      canvas,
      'ȳ=${_short(result.yBar)}',
      Offset(center.dx + 7, center.dy + 5),
    );

    final bottomY = map(0, minY).dy + 27;
    _drawDimension(
      canvas,
      Offset(map(minX, minY).dx, bottomY),
      Offset(map(maxX, minY).dx, bottomY),
      _short(boundsWidth),
    );
    final leftX = map(minX, minY).dx - 27;
    _drawDimension(
      canvas,
      Offset(leftX, map(minX, minY).dy),
      Offset(leftX, map(minX, maxY).dy),
      _short(boundsHeight),
    );
  }

  static String _short(double value) => value.toStringAsFixed(1);

  static void _drawDimension(Canvas canvas, Offset a, Offset b, String label) {
    final paint = Paint()
      ..color = LabColors.muted
      ..strokeWidth = 1;
    canvas.drawLine(a, b, paint);
    canvas.drawLine(a.translate(-4, 0), a.translate(4, 0), paint);
    canvas.drawLine(b.translate(-4, 0), b.translate(4, 0), paint);
    _drawLabel(
      canvas,
      label,
      Offset((a.dx + b.dx) / 2 + 4, (a.dy + b.dy) / 2 - 13),
    );
  }

  static void _drawLabel(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: LabColors.text,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant SectionShapePainter oldDelegate) => true;
}

class TrussPainter extends CustomPainter {
  const TrussPainter({required this.model, required this.result});

  final TrussModel model;
  final TrussResult result;

  @override
  void paint(Canvas canvas, Size size) {
    if (model.nodes.isEmpty) return;
    final minX = model.nodes.map((node) => node.x).reduce(math.min);
    final maxX = model.nodes.map((node) => node.x).reduce(math.max);
    final minY = model.nodes.map((node) => node.y).reduce(math.min);
    final maxY = model.nodes.map((node) => node.y).reduce(math.max);
    final width = math.max(maxX - minX, 1.0);
    final height = math.max(maxY - minY, 1.0);
    const margin = 48.0;
    final scale = math.min(
      (size.width - margin * 2) / width,
      (size.height - margin * 2) / height,
    );
    final origin = Offset(
      (size.width - width * scale) / 2 - minX * scale,
      (size.height + height * scale) / 2 + minY * scale,
    );
    Offset map(TrussNode node) =>
        Offset(origin.dx + node.x * scale, origin.dy - node.y * scale);

    for (var i = 0; i < model.members.length; i++) {
      final member = model.members[i];
      final force = result.memberForces[i];
      final color = force.abs() < 1e-7
          ? LabColors.muted
          : force > 0
          ? LabColors.teal
          : LabColors.amber;
      final start = map(model.nodes[member.start]);
      final end = map(model.nodes[member.end]);
      canvas.drawLine(
        start,
        end,
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
      final mid = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
      _drawLabel(canvas, member.label, mid.translate(4, -13), LabColors.text);
    }

    for (var i = 0; i < model.nodes.length; i++) {
      final node = model.nodes[i];
      final point = map(node);
      canvas.drawCircle(point, 4.5, Paint()..color = LabColors.text);
      _drawLabel(canvas, 'J${i + 1}', point.translate(7, -18), LabColors.muted);
      if (node.loadY.abs() > 1e-8) {
        final tip = point.translate(0, 27);
        canvas.drawLine(
          point.translate(0, 5),
          tip,
          Paint()
            ..color = LabColors.red
            ..strokeWidth = 1.8,
        );
        canvas.drawLine(
          tip,
          tip.translate(-4, -6),
          Paint()
            ..color = LabColors.red
            ..strokeWidth = 1.8,
        );
        canvas.drawLine(
          tip,
          tip.translate(4, -6),
          Paint()
            ..color = LabColors.red
            ..strokeWidth = 1.8,
        );
      }
    }

    final pin = map(model.nodes[model.pinNode]);
    final roller = map(model.nodes[model.rollerNode]);
    _drawSupport(canvas, pin, false);
    _drawSupport(canvas, roller, true);
  }

  static void _drawSupport(Canvas canvas, Offset point, bool roller) {
    final path = Path()
      ..moveTo(point.dx, point.dy + 7)
      ..lineTo(point.dx - 9, point.dy + 21)
      ..lineTo(point.dx + 9, point.dy + 21)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = LabColors.amber.withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    if (roller) {
      canvas.drawCircle(
        point.translate(0, 24),
        2.2,
        Paint()..color = LabColors.amber,
      );
    }
  }

  static void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant TrussPainter oldDelegate) => true;
}

class ForceVectorPainter extends CustomPainter {
  const ForceVectorPainter({required this.result, required this.unit});

  final ForceResultantResult result;
  final String unit;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) * 0.38;

    final axisPaint = Paint()
      ..color = LabColors.border
      ..strokeWidth = 1.2;

    // Draw grid axes
    canvas.drawLine(
      Offset(16, center.dy),
      Offset(size.width - 16, center.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(center.dx, 16),
      Offset(center.dx, size.height - 16),
      axisPaint,
    );

    // Axis arrows
    _drawArrowHead(canvas, Offset(size.width - 16, center.dy), 0, LabColors.border);
    _drawArrowHead(canvas, Offset(center.dx, 16), -math.pi / 2, LabColors.border);

    // Axis labels
    _drawText(canvas, 'X', Offset(size.width - 14, center.dy + 4), LabColors.muted, 10);
    _drawText(canvas, 'Y', Offset(center.dx + 6, 8), LabColors.muted, 10);
    _drawText(canvas, 'O', Offset(center.dx - 12, center.dy + 4), LabColors.muted, 9);

    if (result.forces.isEmpty) return;

    // Find max force for scaling
    var maxF = result.resultant;
    for (final f in result.forces) {
      if (f.magnitude > maxF) maxF = f.magnitude;
    }
    if (maxF <= 0) maxF = 1.0;

    final colors = [
      LabColors.teal,
      const Color(0xFF0288D1),
      const Color(0xFF7B1FA2),
      const Color(0xFFE65100),
      const Color(0xFF00796B),
      const Color(0xFFC2185B),
    ];

    // Draw individual force vectors
    for (var i = 0; i < result.forces.length; i++) {
      final force = result.forces[i];
      if (force.magnitude <= 0) continue;
      final color = colors[i % colors.length];
      final len = (force.magnitude / maxF) * maxRadius;
      final rad = force.angleDegrees * math.pi / 180.0;

      final end = Offset(
        center.dx + len * math.cos(rad),
        center.dy - len * math.sin(rad),
      );

      final forcePaint = Paint()
        ..color = color
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(center, end, forcePaint);
      _drawArrowHead(canvas, end, -rad, color);

      // Angle arc
      final arcRadius = math.min(30.0 + i * 8.0, len * 0.7);
      if (arcRadius > 10) {
        final arcPaint = Paint()
          ..color = color.withValues(alpha: .5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: arcRadius),
          0,
          -rad,
          false,
          arcPaint,
        );
      }

      // Label
      final labelStr = '${force.label.isNotEmpty ? force.label : 'F${i + 1}'} (${force.magnitude.toStringAsFixed(1)} $unit, ${force.angleDegrees.toStringAsFixed(0)}°)';
      final labelPos = Offset(
        end.dx + 6 * math.cos(rad),
        end.dy - 6 * math.sin(rad) - 8,
      );
      _drawText(canvas, labelStr, labelPos, color, 9, fontWeight: FontWeight.bold);
    }

    // Draw Resultant Vector
    if (result.resultant > 0) {
      final lenR = (result.resultant / maxF) * maxRadius;
      final radR = result.angleDegrees * math.pi / 180.0;
      final endR = Offset(
        center.dx + lenR * math.cos(radR),
        center.dy - lenR * math.sin(radR),
      );

      // Projections (Dashed lines to Rx and Ry)
      final rxPoint = Offset(endR.dx, center.dy);
      final ryPoint = Offset(center.dx, endR.dy);
      final dashPaint = Paint()
        ..color = LabColors.red.withValues(alpha: .6)
        ..strokeWidth = 1.0;

      _drawDashedLine(canvas, endR, rxPoint, dashPaint);
      _drawDashedLine(canvas, endR, ryPoint, dashPaint);

      final rPaint = Paint()
        ..color = LabColors.red
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(center, endR, rPaint);
      _drawArrowHead(canvas, endR, -radR, LabColors.red, size: 10);

      // Resultant Label
      final rLabel = 'R = ${result.resultant.toStringAsFixed(2)} $unit (θᵣ=${result.angleDegrees.toStringAsFixed(1)}°)';
      _drawText(
        canvas,
        rLabel,
        Offset(endR.dx + 8, endR.dy - 16),
        LabColors.red,
        10,
        fontWeight: FontWeight.bold,
      );
    }
  }

  void _drawArrowHead(Canvas canvas, Offset tip, double angleRad, Color color, {double size = 8}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(tip.dx, tip.dy);
    path.lineTo(
      tip.dx - size * math.cos(angleRad - math.pi / 6),
      tip.dy - size * math.sin(angleRad - math.pi / 6),
    );
    path.lineTo(
      tip.dx - size * math.cos(angleRad + math.pi / 6),
      tip.dy - size * math.sin(angleRad + math.pi / 6),
    );
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final distance = (p2 - p1).distance;
    if (distance <= 0) return;
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    double start = 0;
    final dx = (p2.dx - p1.dx) / distance;
    final dy = (p2.dy - p1.dy) / distance;

    while (start < distance) {
      final x1 = p1.dx + dx * start;
      final y1 = p1.dy + dy * start;
      final end = math.min(start + dashWidth, distance);
      final x2 = p1.dx + dx * end;
      final y2 = p1.dy + dy * end;
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
      start += dashWidth + dashSpace;
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
    double fontSize, {
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant ForceVectorPainter oldDelegate) => true;
}

