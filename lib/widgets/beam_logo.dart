import 'package:flutter/material.dart';
import '../lab_theme.dart';

class BeamLogoWidget extends StatelessWidget {
  const BeamLogoWidget({
    super.key,
    this.compact = false,
    this.horizontal = false,
    this.showTagline = true,
  });

  final bool compact;
  final bool horizontal;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final symbolSize = compact ? 48.0 : 70.0;
    final wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: horizontal
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'بِيم',
              style: TextStyle(
                color: LabColors.text,
                fontSize: compact ? 25 : 34,
                height: 1,
                fontWeight: FontWeight.w900,
                letterSpacing: -.5,
              ),
            ),
            const SizedBox(width: 8),
            const Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                'BEAM',
                style: TextStyle(
                  color: LabColors.teal,
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: compact ? 145 : 190,
          height: compact ? 23 : 30,
          child: const CustomPaint(painter: _BeamMarkPainter()),
        ),
        if (showTagline) ...[
          const SizedBox(height: 3),
          Text(
            'منصة الهندسة المدنية',
            style: TextStyle(
              color: LabColors.muted,
              fontSize: compact ? 8 : 10,
              letterSpacing: .2,
            ),
          ),
        ],
      ],
    );

    return Semantics(
      label: 'بِيم | Beam - منصة الهندسة المدنية',
      child: horizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: symbolSize,
                  height: symbolSize,
                  child: const CustomPaint(painter: _IBeamIconPainter()),
                ),
                SizedBox(width: compact ? 7 : 12),
                wordmark,
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: symbolSize,
                  height: symbolSize,
                  child: const CustomPaint(painter: _IBeamIconPainter()),
                ),
                const SizedBox(height: 8),
                wordmark,
              ],
            ),
    );
  }
}

class _IBeamIconPainter extends CustomPainter {
  const _IBeamIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final glow = Paint()
      ..color = LabColors.teal.withValues(alpha: .13)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds.deflate(3), const Radius.circular(15)),
      glow,
    );
    final fill = Paint()
      ..color = LabColors.surfaceRaised
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = LabColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..moveTo(size.width * .19, size.height * .18)
      ..lineTo(size.width * .81, size.height * .18)
      ..lineTo(size.width * .81, size.height * .34)
      ..lineTo(size.width * .59, size.height * .34)
      ..lineTo(size.width * .59, size.height * .68)
      ..lineTo(size.width * .81, size.height * .68)
      ..lineTo(size.width * .81, size.height * .84)
      ..lineTo(size.width * .19, size.height * .84)
      ..lineTo(size.width * .19, size.height * .68)
      ..lineTo(size.width * .41, size.height * .68)
      ..lineTo(size.width * .41, size.height * .34)
      ..lineTo(size.width * .19, size.height * .34)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawPath(path, outline);
    final centerLine = Paint()
      ..color = LabColors.amber.withValues(alpha: .8)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width * .5, size.height * .24),
      Offset(size.width * .5, size.height * .77),
      centerLine,
    );
    final grid = Paint()
      ..color = LabColors.teal.withValues(alpha: .25)
      ..strokeWidth = .7;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (.25 + i * .24);
      canvas.drawLine(
        Offset(size.width * .1, y),
        Offset(size.width * .9, y),
        grid,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IBeamIconPainter oldDelegate) => false;
}

class _BeamMarkPainter extends CustomPainter {
  const _BeamMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final baseY = size.height * .38;
    final beamPaint = Paint()
      ..color = LabColors.teal.withValues(alpha: .85)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final supportPaint = Paint()
      ..color = LabColors.amber
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final x1 = size.width * .08;
    final x2 = size.width * .92;
    canvas.drawLine(Offset(x1, baseY), Offset(x2, baseY), beamPaint);
    final support = Path()
      ..moveTo(x1, baseY)
      ..lineTo(x1 - 5, size.height * .65)
      ..lineTo(x1 + 5, size.height * .65)
      ..close();
    canvas.drawPath(support, supportPaint);
    canvas.drawCircle(
      Offset(x2, size.height * .59),
      4,
      supportPaint..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      Offset(x2 - 7, size.height * .69),
      Offset(x2 + 7, size.height * .69),
      supportPaint,
    );

    final bmd = Path()
      ..moveTo(x1, baseY)
      ..cubicTo(
        size.width * .28,
        size.height * .52,
        size.width * .39,
        size.height * .94,
        size.width * .5,
        size.height * .94,
      )
      ..cubicTo(
        size.width * .61,
        size.height * .94,
        size.width * .72,
        size.height * .52,
        x2,
        baseY,
      );
    final glow = Paint()
      ..color = LabColors.teal.withValues(alpha: .22)
      ..strokeWidth = 5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
      ..style = PaintingStyle.stroke;
    canvas.drawPath(bmd, glow);
    canvas.drawPath(
      bmd,
      Paint()
        ..color = LabColors.teal
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke,
    );
    final line = Paint()
      ..color = LabColors.grid
      ..strokeWidth = .6;
    for (var x = 0.0; x <= size.width; x += 12) {
      canvas.drawLine(Offset(x, size.height - 1), Offset(x, size.height), line);
    }
  }

  @override
  bool shouldRepaint(covariant _BeamMarkPainter oldDelegate) => false;
}
