import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/column_pm_interaction.dart';
import '../utils/rc_design_profile.dart';
import 'step_by_step_solution_tile.dart';

class ColumnPmInteractionDiagram extends StatelessWidget {
  const ColumnPmInteractionDiagram({
    super.key,
    required this.width,
    required this.depth,
    required this.cover,
    required this.tieDiameter,
    required this.barDiameter,
    required this.barCount,
    required this.fc,
    required this.fy,
    required this.pu,
    required this.mu,
    required this.reinforcement,
    required this.code,
  });

  final double width;
  final double depth;
  final double cover;
  final double tieDiameter;
  final double barDiameter;
  final int barCount;
  final double fc;
  final double fy;
  final double pu;
  final double mu;
  final ColumnTransverseReinforcement reinforcement;
  final RcDesignCode code;

  @override
  Widget build(BuildContext context) {
    final result = _calculate();
    String text(String ar, String en) => context.beamText(ar, en);
    if (result == null) {
      return LabCard(
        child: Text(
          text(
            'أدخل أبعادًا وتسليحًا وأحمالًا صالحة لعرض مخطط التفاعل.',
            'Enter valid section, reinforcement, and action values to display the interaction diagram.',
          ),
          style: TextStyle(color: LabColors.muted),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabSectionTitle(
                title: text('مخطط التفاعل P-M', 'P-M Interaction Diagram'),
                subtitle: text(
                  'منحنيات المقاومة الاسمية والتصميمية',
                  'Nominal and design strength envelopes',
                ),
                icon: Icons.show_chart_rounded,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 330,
                child: CustomPaint(
                  painter: _ColumnPmPainter(
                    result: result,
                    pu: pu,
                    mu: mu,
                    appliedPasses: result.passes,
                    appliedMomentCapacity: result.momentCapacity,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _legend(LabColors.muted, text('اسمي Pn-Mn', 'Nominal Pn-Mn')),
                  _legend(
                    LabColors.teal,
                    text('تصميمي φPn-φMn', 'Design φPn-φMn'),
                  ),
                  _legend(
                    LabColors.amber,
                    text('الحمل المطبق Pu-Mu', 'Applied Pu-Mu'),
                    dot: true,
                  ),
                  _legend(
                    LabColors.red,
                    text('نقاط الانفعال الأساسية', 'Key strain states'),
                    dot: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (result.passes ? LabColors.teal : LabColors.red)
                      .withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (result.passes ? LabColors.teal : LabColors.red)
                        .withValues(alpha: .55),
                  ),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 7,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      result.passes
                          ? Icons.check_circle_rounded
                          : Icons.warning_rounded,
                      color: result.passes ? LabColors.teal : LabColors.red,
                    ),
                    Text(
                      result.passes
                          ? text('آمن', 'SAFE')
                          : text('تجاوز المقاومة', 'OVERSTRESSED'),
                      style: TextStyle(
                        color: result.passes ? LabColors.teal : LabColors.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Pu = ${pu.toStringAsFixed(1)} kN · Mu = ${mu.toStringAsFixed(1)} kN·m',
                      style: TextStyle(color: LabColors.text),
                    ),
                    Text(
                      text(
                        'φMn عند Pu = ${result.momentCapacity.toStringAsFixed(1)} kN·m',
                        'φMn at Pu = ${result.momentCapacity.toStringAsFixed(1)} kN·m',
                      ),
                      style: TextStyle(color: LabColors.text),
                    ),
                    Text(
                      '${text('نسبة الاستفادة', 'Utilization')} = ${result.utilization.isFinite ? '${(result.utilization * 100).toStringAsFixed(1)}%' : '∞'}',
                      style: TextStyle(
                        color: result.passes ? LabColors.teal : LabColors.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                text(
                  'الكود: ${code == RcDesignCode.aci318m ? 'ACI 318M' : 'Iraqi SBC 304'} · ${reinforcement == ColumnTransverseReinforcement.tied ? 'عمود مربوط' : 'عمود حلزوني'} · φc = ${_compressionPhi.toStringAsFixed(2)}، φt = 0.90',
                  'Code: ${code == RcDesignCode.aci318m ? 'ACI 318M' : 'Iraqi SBC 304'} · ${reinforcement == ColumnTransverseReinforcement.tied ? 'Tied' : 'Spiral'} · φc = ${_compressionPhi.toStringAsFixed(2)}, φt = 0.90',
                ),
                style: TextStyle(color: LabColors.muted, fontSize: 10),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        StepByStepSolutionTile(
          children: [
            _step(
              text('المقطع والتسليح', 'Section and reinforcement'),
              'Ag = ${width.toStringAsFixed(0)} × ${depth.toStringAsFixed(0)} = ${(width * depth).toStringAsFixed(0)} mm²; Ast = $barCount × π(${barDiameter.toStringAsFixed(0)})²/4 = ${(barCount * math.pi * barDiameter * barDiameter / 4).toStringAsFixed(0)} mm²',
            ),
            _step(
              text('انفعال التوافق', 'Strain compatibility'),
              text(
                'εs = 0.003(d − c)/c؛ إجهاد الحديد محدود بين −fy و +fy.',
                'εs = 0.003(d − c)/c; steel stress is bounded between −fy and +fy.',
              ),
            ),
            _step(
              text('كتلة الضغط الخرسانية', 'Concrete compression block'),
              "a = β1c = ${result.balanced.neutralAxis.toStringAsFixed(1)} × β1 mm عند الحالة المتوازنة؛ Cc = 0.85f'c ba",
            ),
            _step(
              text('المحصلة والعزم الاسمي', 'Nominal force and moment'),
              'Pn = Cc + ΣFs؛ Mn = Σ(F × ذراع العزم) = ${result.balanced.mn.toStringAsFixed(2)} kN·m عند الحالة المتوازنة.',
            ),
            _step(
              text('معامل المقاومة', 'Strength reduction factor'),
              text(
                'φ يبدأ من φc = ${_compressionPhi.toStringAsFixed(2)} حتى 0.90 عند εt ≥ 0.005؛ يُستوفى خطيًا في المنطقة الانتقالية.',
                'φ starts at φc = ${_compressionPhi.toStringAsFixed(2)} and reaches 0.90 at εt ≥ 0.005; linear interpolation is used in transition.',
              ),
            ),
            _step(
              text('فحص الحمل المطبق', 'Applied load check'),
              'At Pu = ${pu.toStringAsFixed(2)} kN: φMn = ${result.momentCapacity.toStringAsFixed(2)} kN·m; Mu = ${mu.toStringAsFixed(2)} kN·m; utilization = ${result.utilization.isFinite ? result.utilization.toStringAsFixed(3) : 'infinite'}; ${result.passes ? 'PASS' : 'FAIL'}',
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                text(
                  'تحليل أحادي المحور لمقطع مستطيل مع توزيع تقريبي للقضبان المحيطية. لا يشمل النحافة أو تأثيرات المرتبة الثانية أو تفاعل ثنائي المحور أو متطلبات تفاصيل الزلازل. راجع الإصدار المعتمد من الكود قبل التصميم النهائي.',
                  'Uniaxial rectangular-section analysis with an approximate perimeter-bar layout. Slenderness, second-order effects, biaxial interaction, and seismic detailing are excluded. Verify the adopted code edition before final design.',
                ),
                style: TextStyle(
                  color: LabColors.muted,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  double get _compressionPhi {
    final base = code == RcDesignCode.aci318m
        ? RcDesignProfile.aci318m.columnPhi
        : RcDesignProfile.iraqiSbc304.columnPhi;
    return reinforcement == ColumnTransverseReinforcement.tied ? base : .75;
  }

  ColumnPmResult? _calculate() {
    try {
      return calculateColumnPmInteraction(
        ColumnPmInput(
          width: width,
          depth: depth,
          cover: cover,
          tieDiameter: tieDiameter,
          barDiameter: barDiameter,
          barCount: barCount,
          fc: fc,
          fy: fy,
          pu: pu,
          mu: mu,
          reinforcement: reinforcement,
          code: code,
        ),
      );
    } on ArgumentError {
      return null;
    }
  }

  Widget _legend(Color color, String label, {bool dot = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (dot)
        Icon(Icons.circle, size: 9, color: color)
      else
        Container(width: 20, height: 3, color: color),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(color: LabColors.muted, fontSize: 10)),
    ],
  );

  Widget _step(String label, String detail) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TextStyle(color: LabColors.amber)),
        const SizedBox(height: 3),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            detail,
            style: TextStyle(color: LabColors.text, fontSize: 11, height: 1.5),
          ),
        ),
      ],
    ),
  );
}

class _ColumnPmPainter extends CustomPainter {
  const _ColumnPmPainter({
    required this.result,
    required this.pu,
    required this.mu,
    required this.appliedPasses,
    required this.appliedMomentCapacity,
  });

  final ColumnPmResult result;
  final double pu;
  final double mu;
  final bool appliedPasses;
  final double appliedMomentCapacity;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 60.0;
    const right = 18.0;
    const top = 20.0;
    const bottom = 45.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    if (plot.width <= 0 || plot.height <= 0) return;
    final allPoints = result.points;
    final maxMoment =
        math.max(
          1.0,
          math.max(
            allPoints.map((point) => point.mn).reduce(math.max),
            math.max(mu, appliedMomentCapacity),
          ),
        ) *
        1.08;
    final minAxial = math.min(
      0.0,
      allPoints
          .map((point) => math.min(point.pn, point.phiPn))
          .reduce(math.min),
    );
    final maxAxial =
        math.max(
          allPoints
              .map((point) => math.max(point.pn, point.phiPn))
              .reduce(math.max),
          pu,
        ) *
        1.08;
    final axialRange = math.max(1.0, maxAxial - minAxial);

    Offset chartPoint(double moment, double axial) => Offset(
      plot.left + moment / maxMoment * plot.width,
      plot.bottom - (axial - minAxial) / axialRange * plot.height,
    );

    final gridPaint = Paint()
      ..color = LabColors.grid
      ..strokeWidth = 1;
    final labelStyle = TextStyle(color: LabColors.muted, fontSize: 9);
    for (var index = 0; index <= 4; index++) {
      final x = plot.left + plot.width * index / 4;
      final y = plot.top + plot.height * index / 4;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), gridPaint);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _text(
        canvas,
        (maxMoment * index / 4).toStringAsFixed(0),
        Offset(x - 9, plot.bottom + 5),
        labelStyle,
      );
      final axial = maxAxial - axialRange * index / 4;
      _text(
        canvas,
        axial.toStringAsFixed(0),
        Offset(2, y - 5),
        labelStyle,
        maxWidth: left - 6,
        alignRight: true,
      );
    }

    final nominalPath = Path();
    final designPath = Path();
    for (var index = 0; index < result.points.length; index++) {
      final point = result.points[index];
      final nominal = chartPoint(point.mn, point.pn);
      final design = chartPoint(point.phiMn, point.phiPn);
      if (index == 0) {
        nominalPath.moveTo(nominal.dx, nominal.dy);
        designPath.moveTo(design.dx, design.dy);
      } else {
        nominalPath.lineTo(nominal.dx, nominal.dy);
        designPath.lineTo(design.dx, design.dy);
      }
    }
    canvas.drawPath(
      nominalPath,
      Paint()
        ..color = LabColors.muted
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawPath(
      designPath,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    for (final point in [
      result.pureCompression,
      result.balanced,
      result.tensionControlled,
      result.pureBending,
    ]) {
      final position = chartPoint(point.phiMn, point.phiPn);
      canvas.drawCircle(position, 3.5, Paint()..color = LabColors.red);
    }
    final applied = chartPoint(mu, pu);
    canvas.drawCircle(
      applied,
      6,
      Paint()..color = appliedPasses ? LabColors.amber : LabColors.red,
    );
    canvas.drawCircle(
      applied,
      9,
      Paint()
        ..color = appliedPasses ? LabColors.amber : LabColors.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    _text(
      canvas,
      'Mu (kN·m)',
      Offset(plot.center.dx - 26, size.height - 17),
      TextStyle(color: LabColors.text, fontSize: 10),
    );
    canvas.save();
    canvas.translate(12, plot.center.dy + 27);
    canvas.rotate(-math.pi / 2);
    _text(
      canvas,
      'Pu (kN)',
      Offset.zero,
      TextStyle(color: LabColors.text, fontSize: 10),
    );
    canvas.restore();
    canvas.drawRect(
      plot,
      Paint()
        ..color = LabColors.border
        ..style = PaintingStyle.stroke,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style, {
    double maxWidth = 120,
    bool alignRight = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: alignRight ? TextAlign.right : TextAlign.left,
      maxLines: 1,
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ColumnPmPainter oldDelegate) =>
      result != oldDelegate.result ||
      pu != oldDelegate.pu ||
      mu != oldDelegate.mu ||
      appliedPasses != oldDelegate.appliedPasses;
}
