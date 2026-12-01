import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../utils/dxf_export.dart';

enum _DetailKind { joint, footing, openings }

class StructuralDetailsScreen extends StatelessWidget {
  const StructuralDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arabic = Directionality.of(context) == TextDirection.rtl;
    final details = [
      (
        _DetailKind.joint,
        arabic
            ? 'عقدة اتصال العمود بالجسر وتكثيف الأتاري'
            : 'Beam-column joint and stirrup confinement',
        arabic
            ? 'استمرارية قضبان العمود داخل العقدة، وتكثيف الأتاري في منطقة الاتصال. الأبعاد إرشادية وتُراجع وفق التصميم والكود المعتمد.'
            : 'Continue column bars through the joint and confine the connection region. Schematic dimensions must be verified against the design and governing code.',
      ),
      (
        _DetailKind.footing,
        arabic
            ? 'تسليح الأساس المنفصل وأشاير العمود'
            : 'Isolated footing and column starter bars',
        arabic
            ? 'شبكة التسليح السفلي مع تثبيت الأشاير وتوفير طول التثبيت والغطاء الخرساني حسب المخططات.'
            : 'Bottom reinforcement mat with anchored starters and specified development length and concrete cover.',
      ),
      (
        _DetailKind.openings,
        arabic
            ? 'تسليح فتحات السقوف والكمرات'
            : 'Slab and beam opening reinforcement',
        arabic
            ? 'تُضاف قضبان محيطة بالفتحات وتُعالج قضبان القطع بالتعويض، ولا تُنفذ أي فتحة دون اعتماد إنشائي.'
            : 'Provide trimming bars and replace interrupted reinforcement. Do not form openings without structural approval.',
      ),
    ];

    return LabPage(
      eyebrow: arabic ? 'مرجع تنفيذي إنشائي' : 'Structural detailing reference',
      title: arabic ? 'تفاصيل التسليح القياسية' : 'Standard Structural Details',
      description: arabic
          ? 'رسومات تخطيطية قابلة للتكبير والتصدير بصيغة DXF. التفاصيل إرشادية وليست بديلاً عن المخططات الإنشائية المعتمدة.'
          : 'Schematic drawings with DXF export. These references do not replace approved structural drawings.',
      icon: Icons.architecture_rounded,
      child: Column(
        children: [
          for (final (kind, title, note) in details)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LabCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LabSectionTitle(
                      title: title,
                      icon: Icons.account_tree_outlined,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 245,
                      child: CustomPaint(
                        key: ValueKey('reinforcement-detail-${kind.name}'),
                        painter: _DetailPainter(kind, LabColors.teal),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      note,
                      style: TextStyle(
                        color: LabColors.muted,
                        fontSize: 12,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        key: ValueKey('detail-dxf-${kind.name}'),
                        onPressed: () => downloadDxf(
                          _geometry(kind),
                          filename: 'beam_${kind.name}_detail.dxf',
                        ),
                        icon: const Icon(Icons.download_rounded),
                        label: Text(
                          arabic
                              ? 'تصدير إلى AutoCAD (.dxf)'
                              : 'Export to AutoCAD (.dxf)',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailPainter extends CustomPainter {
  const _DetailPainter(this.kind, this.color);

  final _DetailKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / 360).clamp(.65, 1.15);
    canvas.save();
    canvas.translate((size.width - 360 * scale) / 2, 0);
    canvas.scale(scale);
    final concrete = Paint()
      ..color = LabColors.muted.withValues(alpha: .2)
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    final bars = Paint()
      ..color = LabColors.amber
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;
    final dimension = Paint()
      ..color = LabColors.muted
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    switch (kind) {
      case _DetailKind.joint:
        _joint(canvas, concrete, outline, bars);
      case _DetailKind.footing:
        _footing(canvas, concrete, outline, bars);
      case _DetailKind.openings:
        _openings(canvas, concrete, outline, bars);
    }
    _drawDimension(
      canvas,
      const Offset(45, 205),
      const Offset(315, 205),
      '400 mm',
      dimension,
    );
    _drawDimension(
      canvas,
      const Offset(326, 35),
      const Offset(326, 190),
      '300 mm',
      dimension,
    );
    canvas.restore();
  }

  void _joint(Canvas canvas, Paint concrete, Paint outline, Paint bars) {
    canvas.drawRect(const Rect.fromLTWH(145, 22, 70, 180), concrete);
    canvas.drawRect(const Rect.fromLTWH(38, 78, 284, 54), concrete);
    canvas.drawRect(const Rect.fromLTWH(145, 22, 70, 180), outline);
    canvas.drawRect(const Rect.fromLTWH(38, 78, 284, 54), outline);
    for (var y = 84.0; y <= 126; y += 9) {
      canvas.drawLine(Offset(112, y), Offset(248, y), bars);
    }
    for (final x in [160.0, 200.0]) {
      canvas.drawLine(Offset(x, 25), Offset(x, 198), bars);
      for (final y in [86.0, 124.0]) {
        canvas.drawCircle(Offset(x, y), 3.2, bars);
      }
    }
  }

  void _footing(Canvas canvas, Paint concrete, Paint outline, Paint bars) {
    canvas.drawRect(const Rect.fromLTWH(48, 136, 264, 52), concrete);
    canvas.drawRect(const Rect.fromLTWH(48, 136, 264, 52), outline);
    canvas.drawRect(const Rect.fromLTWH(139, 74, 82, 62), concrete);
    canvas.drawRect(const Rect.fromLTWH(139, 74, 82, 62), outline);
    for (var x = 70.0; x <= 290; x += 22) {
      canvas.drawLine(Offset(x, 174), Offset(x, 184), bars);
    }
    for (var x = 154.0; x <= 206; x += 26) {
      canvas.drawLine(Offset(x, 80), Offset(x, 160), bars);
      canvas.drawLine(Offset(x, 80), Offset(x + 6, 74), bars);
    }
    canvas.drawLine(const Offset(70, 170), const Offset(290, 170), bars);
  }

  void _openings(Canvas canvas, Paint concrete, Paint outline, Paint bars) {
    canvas.drawRect(const Rect.fromLTWH(36, 40, 288, 150), concrete);
    canvas.drawRect(const Rect.fromLTWH(36, 40, 288, 150), outline);
    canvas.drawRect(
      const Rect.fromLTWH(126, 78, 108, 78),
      Paint()..color = LabColors.surface,
    );
    canvas.drawRect(const Rect.fromLTWH(126, 78, 108, 78), outline);
    for (final y in [62.0, 70.0, 164.0, 172.0]) {
      canvas.drawLine(Offset(48, y), Offset(312, y), bars);
    }
    for (final (a, b) in [
      (const Offset(108, 62), const Offset(140, 80)),
      (const Offset(252, 62), const Offset(220, 80)),
      (const Offset(108, 172), const Offset(140, 154)),
      (const Offset(252, 172), const Offset(220, 154)),
    ]) {
      canvas.drawLine(a, b, bars);
    }
  }

  void _drawDimension(
    Canvas canvas,
    Offset start,
    Offset end,
    String label,
    Paint paint,
  ) {
    canvas.drawLine(start, end, paint);
    const arrow = 5.0;
    canvas.drawLine(start, start + const Offset(arrow, -3), paint);
    canvas.drawLine(start, start + const Offset(arrow, 3), paint);
    canvas.drawLine(end, end - const Offset(arrow, -3), paint);
    canvas.drawLine(end, end - const Offset(arrow, 3), paint);
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(color: LabColors.text, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      Offset((start.dx + end.dx - text.width) / 2, start.dy + 3),
    );
  }

  @override
  bool shouldRepaint(_DetailPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

List<DxfEntity> _geometry(_DetailKind kind) {
  final entities = <DxfEntity>[];
  void line(
    double x1,
    double y1,
    double x2,
    double y2, [
    String layer = 'REBAR',
  ]) {
    entities.add(DxfLine(DxfPoint(x1, y1), DxfPoint(x2, y2), layer: layer));
  }

  void rect(
    double x,
    double y,
    double width,
    double height, [
    String layer = 'CONCRETE',
  ]) {
    entities.add(
      DxfPolyline(
        [
          DxfPoint(x, y),
          DxfPoint(x + width, y),
          DxfPoint(x + width, y + height),
          DxfPoint(x, y + height),
        ],
        closed: true,
        layer: layer,
      ),
    );
  }

  switch (kind) {
    case _DetailKind.joint:
      rect(145, 22, 70, 180);
      rect(38, 78, 284, 54);
      for (var y = 84.0; y <= 126; y += 9) {
        line(112, y, 248, y);
      }
      for (final x in [160.0, 200.0]) {
        line(x, 25, x, 198);
      }
      entities.add(const DxfText(DxfPoint(60, 215), 'BEAM COLUMN JOINT', 5));
    case _DetailKind.footing:
      rect(48, 136, 264, 52);
      rect(139, 74, 82, 62);
      for (var x = 70.0; x <= 290; x += 22) {
        line(x, 174, x, 184);
      }
      for (var x = 154.0; x <= 206; x += 26) {
        line(x, 80, x, 160);
        line(x, 80, x + 6, 74);
      }
      entities.add(const DxfText(DxfPoint(75, 215), 'ISOLATED FOOTING', 5));
    case _DetailKind.openings:
      rect(36, 40, 288, 150);
      rect(126, 78, 108, 78, 'OPENING');
      for (final y in [62.0, 70.0, 164.0, 172.0]) {
        line(48, y, 312, y);
      }
      line(108, 62, 140, 80);
      line(252, 62, 220, 80);
      line(108, 172, 140, 154);
      line(252, 172, 220, 154);
      entities.add(const DxfText(DxfPoint(55, 215), 'SLAB OPENING REBAR', 5));
  }
  return entities;
}
