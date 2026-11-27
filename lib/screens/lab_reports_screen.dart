import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';

class LabReportsScreen extends StatefulWidget {
  const LabReportsScreen({super.key});
  @override
  State<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends State<LabReportsScreen> {
  final _cubeLoads = List.generate(
    3,
    (index) => TextEditingController(text: ['650', '670', '660'][index]),
  );
  final _cubeSize = TextEditingController(text: '150');
  final _target = TextEditingController(text: '25');
  final _sieveMass = List.generate(7, (_) => TextEditingController(text: '0'));
  static const _sieves = [10.0, 4.75, 2.36, 1.18, 0.6, 0.3, 0.15];
  static const _limits = [
    (100.0, 100.0),
    (90.0, 100.0),
    (60.0, 100.0),
    (30.0, 100.0),
    (15.0, 100.0),
    (5.0, 70.0),
    (0.0, 15.0),
  ];

  double _value(TextEditingController c) => double.tryParse(c.text) ?? 0;
  List<double> get _passing {
    final total = _sieveMass.fold<double>(0, (sum, c) => sum + _value(c));
    if (total <= 0) return List.filled(_sieves.length, 0);
    var retained = 0.0;
    return _sieveMass.map((c) {
      retained += _value(c);
      return (100 * (1 - retained / total)).clamp(0, 100).toDouble();
    }).toList();
  }

  List<double> get _strengths {
    final size = _value(_cubeSize);
    if (size <= 0) return List.filled(3, 0);
    return _cubeLoads.map((c) => _value(c) * 1000 / (size * size)).toList();
  }

  @override
  void dispose() {
    for (final c in [..._cubeLoads, _cubeSize, _target, ..._sieveMass]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _export() => exportCalculationPdf(
    title: 'Concrete cube and sieve report',
    inputs: [
      'Cube edge: ${_value(_cubeSize)} mm',
      'Breaking loads (kN): ${_cubeLoads.map((c) => c.text).join(', ')}',
      'Total sample mass: ${_sieveMass.map((c) => c.text).join(', ')} g',
    ],
    steps: [
      'fcu = breaking load (kN) * 1000 / loaded area (mm2)',
      'Cumulative passing = 100 * (1 - cumulative retained / total sample)',
    ],
    results: [
      'Cube strengths (MPa): ${_strengths.map((n) => n.toStringAsFixed(2)).join(', ')}',
      'Average strength: ${(_strengths.reduce((a, b) => a + b) / 3).toStringAsFixed(2)} MPa',
      'Sieve passing (%): ${_passing.map((n) => n.toStringAsFixed(1)).join(', ')}',
    ],
  );

  @override
  Widget build(BuildContext context) {
    final strengths = _strengths;
    final average = strengths.reduce((a, b) => a + b) / strengths.length;
    final cubePass = strengths.every((v) => v >= _value(_target));
    final passing = _passing;
    final totalSieveMass = _sieveMass.fold<double>(
      0,
      (sum, c) => sum + _value(c),
    );
    final sievePass =
        totalSieveMass > 0 &&
        List.generate(
          passing.length,
          (i) => passing[i] >= _limits[i].$1 && passing[i] <= _limits[i].$2,
        ).every((v) => v);
    return LabPage(
      eyebrow: 'المرحلة الثانية والثالثة',
      title: 'مختبر الفحوصات والمواصفة القياسية العراقية',
      description:
          'فحص مقاومة مكعبات الخرسانة وتحليل التدرج الحبيبي مع مقارنة تعليمية بحدود IQS No. 45.',
      icon: Icons.science_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _cubeSize.text = '150';
                  _target.text = '25';
                  for (var i = 0; i < _cubeLoads.length; i++) {
                    _cubeLoads[i].text = ['650', '670', '660'][i];
                  }
                  const sample = [
                    '0',
                    '200',
                    '600',
                    '1000',
                    '1200',
                    '800',
                    '200',
                  ];
                  for (var i = 0; i < _sieveMass.length; i++) {
                    _sieveMass[i].text = sample[i];
                  }
                }),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('تحميل مثال جامعي'),
              ),
              OutlinedButton.icon(
                onPressed: _export,
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('تصدير تقرير PDF'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final cubes = _cubeCard(strengths, average, cubePass);
              final sieve = _sieveCard(passing, sievePass, totalSieveMass);
              if (constraints.maxWidth < 850) {
                return Column(
                  children: [cubes, const SizedBox(height: 12), sieve],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cubes),
                  const SizedBox(width: 12),
                  Expanded(child: sieve),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String unit) => SizedBox(
    width: 145,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: c,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffix: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(unit),
          ),
        ),
      ),
    ),
  );

  Widget _cubeCard(List<double> values, double average, bool pass) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'فحص مكعبات الخرسانة',
          subtitle: 'fcu = P / A',
          icon: Icons.square_foot_rounded,
        ),
        const SizedBox(height: 12),
        _field(_cubeSize, 'طول ضلع المكعب', 'mm'),
        _field(_target, 'المقاومة المطلوبة', 'MPa'),
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Expanded(child: Text('المكعب ${i + 1}')),
                _field(_cubeLoads[i], 'حمل الكسر', 'kN'),
                const SizedBox(width: 8),
                LtrText('${values[i].toStringAsFixed(2)} MPa'),
              ],
            ),
          ),
        const SizedBox(height: 12),
        _metric('المعدل العام', average, 'MPa'),
        Text(
          pass ? 'مطابق للحد المطلوب المُدخل' : 'دون المقاومة المطلوبة',
          style: TextStyle(color: pass ? LabColors.teal : LabColors.red),
        ),
      ],
    ),
  );

  Widget _sieveCard(
    List<double> passing,
    bool pass,
    double totalSieveMass,
  ) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'تحليل المناخل — IQS No. 45',
          subtitle: 'أدخل كتلة الركام المحتجزة على كل منخل',
          icon: Icons.stacked_bar_chart_rounded,
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _sieves.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(width: 64, child: LtrText('${_sieves[i]} mm')),
                Expanded(
                  child: TextField(
                    controller: _sieveMass[i],
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'المتبقي (g)',
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  width: 86,
                  child: LtrText('${passing[i].toStringAsFixed(1)}%'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          height: 210,
          child: CustomPaint(
            painter: _GradationPainter(passing, _limits),
            size: Size.infinite,
          ),
        ),
        Text(
          totalSieveMass <= 0
              ? 'أدخل أوزان العينة لبدء المقارنة'
              : pass
              ? 'التدرج ضمن الحدود المعروضة'
              : 'التدرج خارج حد واحد أو أكثر من الحدود المعروضة',
          style: TextStyle(
            color: totalSieveMass > 0 && pass ? LabColors.teal : LabColors.red,
          ),
        ),
        const Text(
          'مقارنة تعليمية؛ تحقّق من جدول المناخل المعتمد في نسخة المواصفة المحلية.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _metric(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        LtrText(
          '${value.toStringAsFixed(2)} $unit',
          style: const TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}

class _GradationPainter extends CustomPainter {
  const _GradationPainter(this.values, this.limits);
  final List<double> values;
  final List<(double, double)> limits;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 24.0;
    final rect = Rect.fromLTWH(
      pad,
      pad,
      size.width - 2 * pad,
      size.height - 2 * pad,
    );
    final grid = Paint()
      ..color = LabColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = rect.top + rect.height * i / 4;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), grid);
    }
    final band = Path();
    for (var i = 0; i < limits.length; i++) {
      final x = rect.left + rect.width * i / (limits.length - 1);
      final y = rect.bottom - limits[i].$2 / 100 * rect.height;
      i == 0 ? band.moveTo(x, y) : band.lineTo(x, y);
    }
    for (var i = limits.length - 1; i >= 0; i--) {
      final x = rect.left + rect.width * i / (limits.length - 1);
      final y = rect.bottom - limits[i].$1 / 100 * rect.height;
      band.lineTo(x, y);
    }
    band.close();
    canvas.drawPath(
      band,
      Paint()..color = LabColors.teal.withValues(alpha: .10),
    );
    final curve = Path();
    for (var i = 0; i < values.length; i++) {
      final x = rect.left + rect.width * i / (values.length - 1);
      final y = rect.bottom - values[i] / 100 * rect.height;
      i == 0 ? curve.moveTo(x, y) : curve.lineTo(x, y);
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = LabColors.amber
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    for (var i = 0; i < values.length; i++) {
      final x = rect.left + rect.width * i / (values.length - 1);
      final y = rect.bottom - values[i] / 100 * rect.height;
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = LabColors.amber);
    }
    final label = TextPainter(
      text: const TextSpan(
        text: 'Passing (%)',
        style: TextStyle(color: LabColors.muted, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(rect.left, 4));
  }

  @override
  bool shouldRepaint(covariant _GradationPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.limits != limits ||
      math.max(oldDelegate.values.length, values.length) > 0;
}
