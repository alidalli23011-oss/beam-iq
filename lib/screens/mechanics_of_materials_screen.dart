import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';
import '../widgets/step_by_step_solution_tile.dart';

class MechanicsOfMaterialsScreen extends StatefulWidget {
  const MechanicsOfMaterialsScreen({super.key});
  @override
  State<MechanicsOfMaterialsScreen> createState() =>
      _MechanicsOfMaterialsScreenState();
}

class _MechanicsOfMaterialsScreenState
    extends State<MechanicsOfMaterialsScreen> {
  final a = TextEditingController(text: '500');
  final p = TextEditingController(text: '100000');
  final m = TextEditingController(text: '80');
  final y = TextEditingController(text: '200');
  final i = TextEditingController(text: '400000000');
  final v = TextEditingController(text: '40');
  final q = TextEditingController(text: '1000000');
  final b = TextEditingController(text: '400');
  final sx = TextEditingController(text: '80');
  final sy = TextEditingController(text: '-20');
  final txy = TextEditingController(text: '30');
  double _theta = 0;
  double _v(String s) => double.tryParse(s) ?? 0;
  @override
  void dispose() {
    for (final c in [a, p, m, y, i, v, q, b, sx, sy, txy]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double sigmaN = _v(a.text) == 0 ? 0.0 : _v(p.text) / _v(a.text);
    final double sigmaB = _v(i.text) == 0
        ? 0.0
        : (_v(m.text) * 1000 * _v(y.text)) / (_v(i.text) / 1000);
    final double tau = (_v(i.text) == 0 || _v(b.text) == 0)
        ? 0.0
        : (_v(v.text) * 1000 * _v(q.text)) / (_v(i.text) * _v(b.text));
    final sx = _v(this.sx.text), sy = _v(this.sy.text), t = _v(txy.text);
    final avg = ((sx + sy) / 2).toDouble();
    final radius = math
        .sqrt((math.pow((sx - sy) / 2, 2) + t * t).toDouble())
        .toDouble();
    final s1 = (avg + radius).toDouble(),
        s2 = (avg - radius).toDouble(),
        tmax = radius.toDouble();
    return LabPage(
      eyebrow: 'المرحلة الثانية',
      title: 'مختبر مقاومة المواد ودائرة مور',
      description: context.beamText(
        'حلل الإجهادات والانفعالات بدائرة مور.',
        'Analyze stress and strain with Mohr’s circle.',
      ),
      icon: Icons.scatter_plot_rounded,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (c, x) => x.maxWidth < 850
                ? Column(
                    children: [
                      _stressCard(sigmaN, sigmaB, tau),
                      const SizedBox(height: 12),
                      _mohrCard(sx, sy, t, s1, s2, tmax, avg, radius),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _stressCard(sigmaN, sigmaB, tau)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _mohrCard(sx, sy, t, s1, s2, tmax, avg, radius),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, [String? suffix]) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: c,
          onChanged: (v) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: clearFieldButton(c, () => setState(() {})),
            suffix: suffix == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(suffix),
                  ),
          ),
        ),
      );
  Widget _stressCard(double n, double bending, double shear) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'حاسبة الإجهادات',
          icon: Icons.calculate_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SizedBox(width: 150, child: _field(p, 'P', 'N')),
            SizedBox(width: 150, child: _field(a, 'A', 'mm²')),
            SizedBox(width: 150, child: _field(m, 'M', 'kN·m')),
            SizedBox(width: 150, child: _field(y, 'y', 'mm')),
            SizedBox(width: 150, child: _field(i, 'I', 'mm⁴')),
            SizedBox(width: 150, child: _field(v, 'V', 'kN')),
            SizedBox(width: 150, child: _field(q, 'Q', 'mm³')),
            SizedBox(width: 150, child: _field(b, 'b', 'mm')),
          ],
        ),
        const SizedBox(height: 14),
        _metric('σ = P/A', n, 'MPa'),
        _metric('σ = My/I', bending, 'MPa'),
        _metric('τ = VQ/Ib', shear, 'MPa'),
      ],
    ),
  );
  Widget _mohrCard(
    double sx,
    double sy,
    double t,
    double s1,
    double s2,
    double tmax,
    double avg,
    double radius,
  ) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'دائرة مور',
          subtitle: 'Mohr’s Circle · مقاومة المواد',
          icon: Icons.auto_graph_rounded,
        ),
        const SizedBox(height: 10),
        Text(
          'اتفاقية الإشارة: الشد موجب (+)، والانضغاط سالب (−)، والقص الموجب وفق τxy.',
          style: TextStyle(color: LabColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _field(this.sx, 'σx', 'MPa')),
            const SizedBox(width: 6),
            Expanded(child: _field(this.sy, 'σy', 'MPa')),
          ],
        ),
        const SizedBox(height: 8),
        _field(txy, 'τxy', 'MPa'),
        const SizedBox(height: 12),
        _metric('مركز الدائرة σavg = (σx + σy) / 2', avg, 'MPa'),
        _metric('نصف القطر R', radius, 'MPa'),
        _metric('الإجهاد الرئيسي σ₁', s1, 'MPa'),
        _metric('الإجهاد الرئيسي σ₂', s2, 'MPa'),
        _metric('أقصى إجهاد قص τmax', tmax, 'MPa'),
        _metric(
          'زاوية المستوى الرئيسي θp = ½ atan2(2τxy, σx−σy)',
          .5 * math.atan2(2 * t, sx - sy) * 180 / math.pi,
          '°',
        ),
        const SizedBox(height: 10),
        Text('زاوية العنصر θ', style: TextStyle(color: LabColors.text)),
        Slider(
          key: const ValueKey('mohr-angle-slider'),
          value: _theta,
          min: -90,
          max: 90,
          divisions: 360,
          label: '${_theta.toStringAsFixed(1)}°',
          onChanged: (value) => setState(() => _theta = value),
          activeColor: LabColors.teal,
        ),
        _metric('θ', _theta, '°'),
        _metric(
          "σx' = σavg + (σx−σy)/2 cos2θ + τxy sin2θ",
          avg +
              (sx - sy) / 2 * math.cos(2 * _theta * math.pi / 180) +
              t * math.sin(2 * _theta * math.pi / 180),
          'MPa',
        ),
        _metric(
          "σy' = σavg − (σx−σy)/2 cos2θ − τxy sin2θ",
          avg -
              (sx - sy) / 2 * math.cos(2 * _theta * math.pi / 180) -
              t * math.sin(2 * _theta * math.pi / 180),
          'MPa',
        ),
        _metric(
          "τx'y' = −(σx−σy)/2 sin2θ + τxy cos2θ",
          -(sx - sy) / 2 * math.sin(2 * _theta * math.pi / 180) +
              t * math.cos(2 * _theta * math.pi / 180),
          'MPa',
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 230,
          child: CustomPaint(
            painter: _MohrPainter(
              avg: avg,
              radius: radius,
              sigmaX: sx,
              sigmaY: sy,
              tauXY: t,
              theta: _theta,
            ),
            size: Size.infinite,
          ),
        ),
        const SizedBox(height: 12),
        _MohrSolutionSteps(
          sigmaX: sx,
          sigmaY: sy,
          tauXY: t,
          average: avg,
          radius: radius,
          sigma1: s1,
          sigma2: s2,
          maxShear: tmax,
          elementAngle: _theta,
        ),
      ],
    ),
  );
  Widget _metric(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(
      children: [
        Expanded(child: LtrText(label)),
        LtrText(
          '${value.toStringAsFixed(2)} $unit',
          style: TextStyle(color: LabColors.teal, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _MohrSolutionSteps extends StatelessWidget {
  const _MohrSolutionSteps({
    required this.sigmaX,
    required this.sigmaY,
    required this.tauXY,
    required this.average,
    required this.radius,
    required this.sigma1,
    required this.sigma2,
    required this.maxShear,
    required this.elementAngle,
  });

  final double sigmaX;
  final double sigmaY;
  final double tauXY;
  final double average;
  final double radius;
  final double sigma1;
  final double sigma2;
  final double maxShear;
  final double elementAngle;

  @override
  Widget build(BuildContext context) {
    final angle = .5 * math.atan2(2 * tauXY, sigmaX - sigmaY) * 180 / math.pi;
    final doubledAngleRadians = 2 * elementAngle * math.pi / 180;
    final halfDifference = (sigmaX - sigmaY) / 2;
    final rotatedSigmaX =
        average +
        halfDifference * math.cos(doubledAngleRadians) +
        tauXY * math.sin(doubledAngleRadians);
    final rotatedSigmaY =
        average -
        halfDifference * math.cos(doubledAngleRadians) -
        tauXY * math.sin(doubledAngleRadians);
    final rotatedShear =
        -halfDifference * math.sin(doubledAngleRadians) +
        tauXY * math.cos(doubledAngleRadians);
    String number(double value) => value.toStringAsFixed(2);
    return StepByStepSolutionTile(
      children: [
        _MohrEquationStep(
          title: context.beamText('الإجهاد المتوسط', 'Average normal stress'),
          equation:
              'σavg = (σx + σy) / 2 = (${number(sigmaX)} + (${number(sigmaY)})) / 2 = ${number(average)} MPa',
        ),
        _MohrEquationStep(
          title: context.beamText('نصف قطر دائرة مور', 'Mohr’s circle radius'),
          equation:
              'R = √[((σx − σy)/2)² + τxy²] = √[((${number(sigmaX)} − (${number(sigmaY)}))/2)² + (${number(tauXY)})²] = ${number(radius)} MPa',
        ),
        _MohrEquationStep(
          title: context.beamText(
            'الإجهاد الرئيسي الأكبر',
            'Maximum principal stress',
          ),
          equation:
              'σ₁ = σavg + R = ${number(average)} MPa + ${number(radius)} MPa = ${number(sigma1)} MPa',
        ),
        _MohrEquationStep(
          title: context.beamText(
            'الإجهاد الرئيسي الأصغر',
            'Minimum principal stress',
          ),
          equation:
              'σ₂ = σavg − R = ${number(average)} MPa − ${number(radius)} MPa = ${number(sigma2)} MPa',
        ),
        _MohrEquationStep(
          title: context.beamText('أقصى إجهاد قص', 'Maximum shear stress'),
          equation:
              'τmax = R = ${number(radius)} MPa = ${number(maxShear)} MPa',
        ),
        _MohrEquationStep(
          title: context.beamText(
            'زاوية المستوى الرئيسي',
            'Principal plane angle',
          ),
          equation:
              'θp = ½ atan2(2τxy, σx − σy) = ½ atan2(2 × ${number(tauXY)}, ${number(sigmaX)} − (${number(sigmaY)})) = ${number(angle)}°',
        ),
        _MohrEquationStep(
          title: context.beamText(
            'الإجهاد العمودي المحوّل σx′',
            'Transformed normal stress σx′',
          ),
          equation:
              'σx′ = σavg + (σx − σy)/2 cos(2θ) + τxy sin(2θ) = ${number(average)} + (${number(halfDifference)}) cos(2 × ${number(elementAngle)}°) + ${number(tauXY)} sin(2 × ${number(elementAngle)}°) = ${number(rotatedSigmaX)} MPa',
        ),
        _MohrEquationStep(
          title: context.beamText(
            'الإجهاد العمودي المحوّل σy′',
            'Transformed normal stress σy′',
          ),
          equation:
              'σy′ = σavg − (σx − σy)/2 cos(2θ) − τxy sin(2θ) = ${number(average)} − (${number(halfDifference)}) cos(2 × ${number(elementAngle)}°) − ${number(tauXY)} sin(2 × ${number(elementAngle)}°) = ${number(rotatedSigmaY)} MPa',
        ),
        _MohrEquationStep(
          title: context.beamText(
            'إجهاد القص المحوّل τx′y′',
            'Transformed shear stress τx′y′',
          ),
          equation:
              'τx′y′ = −(σx − σy)/2 sin(2θ) + τxy cos(2θ) = −(${number(halfDifference)}) sin(2 × ${number(elementAngle)}°) + ${number(tauXY)} cos(2 × ${number(elementAngle)}°) = ${number(rotatedShear)} MPa',
        ),
      ],
    );
  }
}

class _MohrEquationStep extends StatelessWidget {
  const _MohrEquationStep({required this.title, required this.equation});

  final String title;
  final String equation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              color: LabColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          LtrText(
            equation,
            style: TextStyle(color: LabColors.teal, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _MohrPainter extends CustomPainter {
  final double avg, radius, sigmaX, sigmaY, tauXY, theta;
  const _MohrPainter({
    required this.avg,
    required this.radius,
    required this.sigmaX,
    required this.sigmaY,
    required this.tauXY,
    required this.theta,
  });
  @override
  void paint(Canvas c, Size s) {
    if (!s.isFinite || s.width <= 0 || s.height <= 0) return;
    final sigmaMin = avg - radius;
    final sigmaMax = avg + radius;
    final extent = math.max(
      1.0,
      math.max((sigmaMin).abs(), math.max(sigmaMax.abs(), radius.abs())),
    );
    final scale = math.min(s.width * .42, s.height * .38) / extent;
    final cx = s.width / 2 - avg * scale;
    final cy = s.height / 2;
    Offset map(double sigma, double tau) =>
        Offset(cx + sigma * scale, cy - tau * scale);
    c.drawLine(
      const Offset(12, 0) + Offset(0, cy),
      Offset(s.width - 12, cy),
      Paint()
        ..color = LabColors.muted
        ..strokeWidth = 1,
    );
    c.drawLine(
      Offset(cx, 15),
      Offset(cx, s.height - 15),
      Paint()
        ..color = LabColors.muted
        ..strokeWidth = .7,
    );
    c.drawCircle(
      map(avg, 0),
      radius.abs() * scale,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final angle = 2 * theta * math.pi / 180;
    final rotatedX =
        avg + (sigmaX - sigmaY) / 2 * math.cos(angle) + tauXY * math.sin(angle);
    final rotatedTau =
        -(sigmaX - sigmaY) / 2 * math.sin(angle) + tauXY * math.cos(angle);
    final pointX = map(rotatedX, rotatedTau);
    final pointY = map(2 * avg - rotatedX, -rotatedTau);
    c.drawLine(
      pointX,
      pointY,
      Paint()
        ..color = LabColors.amber
        ..strokeWidth = 1.3,
    );
    c.drawCircle(map(sigmaX, tauXY), 4, Paint()..color = LabColors.teal);
    c.drawCircle(map(sigmaY, -tauXY), 4, Paint()..color = LabColors.amber);
    c.drawCircle(pointX, 5, Paint()..color = LabColors.red);
    c.drawCircle(pointY, 5, Paint()..color = LabColors.red);
    c.drawCircle(map(avg, 0), 3, Paint()..color = LabColors.text);
    _label(c, 'σ', Offset(s.width - 20, cy + 6), LabColors.muted);
    _label(c, 'τ', Offset(cx + 5, 8), LabColors.muted);
    _label(c, 'X', map(sigmaX, tauXY).translate(5, -14), LabColors.teal);
    _label(c, 'Y', map(sigmaY, -tauXY).translate(5, 5), LabColors.amber);
    _label(c, "x',y'", pointX.translate(6, -14), LabColors.red);
  }

  static void _label(Canvas canvas, String text, Offset offset, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _MohrPainter old) => true;
}
