import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../lab_theme.dart';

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
      description:
          'إجهادات المحور والانحناء والقص، ومحاكاة دائرة مور بدقة هندسية.',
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
          icon: Icons.auto_graph_rounded,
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
        const SizedBox(height: 10),
        SizedBox(
          height: 230,
          child: CustomPaint(
            painter: _MohrPainter(avg, radius),
            size: Size.infinite,
          ),
        ),
        _metric('مركز الدائرة', (sx + sy) / 2, 'MPa'),
        _metric('نصف القطر', radius, 'MPa'),
        _metric('σ₁', s1, 'MPa'),
        _metric('σ₂', s2, 'MPa'),
        _metric('τmax', tmax, 'MPa'),
      ],
    ),
  );
  Widget _metric(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        LtrText(
          '${value.toStringAsFixed(2)} $unit',
          style: const TextStyle(
            color: LabColors.teal,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _MohrPainter extends CustomPainter {
  final double avg, radius;
  const _MohrPainter(this.avg, this.radius);
  @override
  void paint(Canvas c, Size s) {
    if (!s.isFinite) return;
    final cx = s.width / 2,
        cy = s.height / 2,
        scale = s.width / (4 * (radius.abs() + 1));
    c.drawLine(
      Offset(15, cy),
      Offset(s.width - 15, cy),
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
      Offset(cx + avg * scale, cy),
      radius.abs() * scale,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    c.drawCircle(
      Offset(cx + avg * scale, cy),
      3,
      Paint()..color = LabColors.amber,
    );
  }

  @override
  bool shouldRepaint(covariant _MohrPainter old) =>
      old.avg != avg || old.radius != radius;
}
