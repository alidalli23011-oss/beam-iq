import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../lab_theme.dart';

class SoilMechanicsScreen extends StatefulWidget {
  const SoilMechanicsScreen({super.key});

  @override
  State<SoilMechanicsScreen> createState() => _SoilMechanicsScreenState();
}

class _SoilMechanicsScreenState extends State<SoilMechanicsScreen> {
  final _pass4 = TextEditingController(text: '72');
  final _pass200 = TextEditingController(text: '38');
  final _liquidLimit = TextEditingController(text: '42');
  final _plasticLimit = TextEditingController(text: '24');
  final List<_ProctorPoint> _points = [
    _ProctorPoint('8', '1.78'),
    _ProctorPoint('11', '1.94'),
    _ProctorPoint('14', '2.03'),
    _ProctorPoint('17', '1.98'),
    _ProctorPoint('20', '1.86'),
  ];

  @override
  void dispose() {
    for (final controller in [_pass4, _pass200, _liquidLimit, _plasticLimit]) {
      controller.dispose();
    }
    for (final point in _points) {
      point.dispose();
    }
    super.dispose();
  }

  double? _number(TextEditingController controller) {
    final value = double.tryParse(controller.text);
    return value != null && value.isFinite ? value : null;
  }

  String get _classification {
    final p4 = _number(_pass4);
    final p200 = _number(_pass200);
    final ll = _number(_liquidLimit);
    final pl = _number(_plasticLimit);
    if (p4 == null ||
        p200 == null ||
        ll == null ||
        pl == null ||
        p200 < 0 ||
        p4 < p200 ||
        p4 > 100 ||
        p200 > 100 ||
        ll < 0 ||
        ll > 100 ||
        pl < 0 ||
        pl > ll) {
      return 'تحقق من النسب: 0 ≤ P#200 ≤ P#4 ≤ 100، و0 ≤ PL ≤ LL ≤ 100.';
    }

    final fines = p200;
    final plasticityIndex = ll - pl;
    final aLine = .73 * (ll - 20);
    String group;
    String description;
    if (fines >= 50) {
      final highPlasticity = ll >= 50;
      if (plasticityIndex < 4 || plasticityIndex < aLine) {
        group = highPlasticity ? 'MH / OH' : 'ML / OL';
        description = highPlasticity
            ? 'غرين عالي اللدونة أو تربة عضوية (يتطلب فحصاً عضوياً للتمييز).'
            : 'غرين منخفض اللدونة أو تربة عضوية (يتطلب فحصاً عضوياً للتمييز).';
      } else if (plasticityIndex >= 7 && plasticityIndex >= aLine) {
        group = highPlasticity ? 'CH' : 'CL';
        description = highPlasticity
            ? 'طين غير عضوي عالي اللدونة.'
            : 'طين غير عضوي منخفض اللدونة.';
      } else {
        group = 'CL-ML';
        description = 'طين غريني منخفض اللدونة ضمن منطقة الحدود.';
      }
    } else {
      final gravelFraction = 100 - p4;
      final sandFraction = p4 - p200;
      final coarseSymbol = gravelFraction >= sandFraction ? 'G' : 'S';
      final soilName = coarseSymbol == 'G' ? 'حصوية' : 'رملية';
      if (fines < 5) {
        group = coarseSymbol == 'G' ? 'GP / GW' : 'SP / SW';
        description =
            'تربة $soilName نظيفة. لا يمكن تحديد التدرج جيد/رديء دون D10 وD30 وD60 وبيانات إضافية.';
      } else if (fines > 12) {
        final fineGroup = plasticityIndex < 4 || plasticityIndex < aLine
            ? 'M'
            : plasticityIndex >= 7
            ? 'C'
            : 'M-C';
        group = '$coarseSymbol$fineGroup';
        description = fineGroup == 'M'
            ? 'تربة $soilName مع ناعم غريني.'
            : fineGroup == 'C'
            ? 'تربة $soilName مع ناعم طيني.'
            : 'تربة $soilName مع ناعم غريني-طيني؛ تصنيف مزدوج.';
      } else {
        group = '${coarseSymbol}W/P-${coarseSymbol}M/C';
        description =
            'تربة $soilName بمنطقة fines انتقالية (5–12%)؛ يلزم توزيع أحجام الحبيبات لتثبيت الرمز المزدوج.';
      }
    }
    return '$group — $description';
  }

  List<_DryPoint> get _dryPoints {
    final points = <_DryPoint>[];
    for (final point in _points) {
      final moisture = _number(point.moisture);
      final wetDensity = _number(point.wetDensity);
      if (moisture == null ||
          wetDensity == null ||
          moisture < 0 ||
          wetDensity <= 0) {
        return const [];
      }
      points.add(_DryPoint(moisture, wetDensity / (1 + moisture / 100)));
    }
    points.sort((a, b) => a.moisture.compareTo(b.moisture));
    return points;
  }

  _DryPoint? get _optimum {
    final points = _dryPoints;
    if (points.isEmpty) return null;
    final peakIndex = points.indexed
        .reduce((a, b) => a.$2.dryDensity >= b.$2.dryDensity ? a : b)
        .$1;
    if (peakIndex == 0 || peakIndex == points.length - 1) {
      return points[peakIndex];
    }
    final p1 = points[peakIndex - 1];
    final p2 = points[peakIndex];
    final p3 = points[peakIndex + 1];
    final x1 = p1.moisture, x2 = p2.moisture, x3 = p3.moisture;
    final y1 = p1.dryDensity, y2 = p2.dryDensity, y3 = p3.dryDensity;
    final denominator = (x1 - x2) * (x1 - x3) * (x2 - x3);
    if (denominator.abs() < 1e-12) return p2;
    final a = (x3 * (y2 - y1) + x2 * (y1 - y3) + x1 * (y3 - y2)) / denominator;
    final b =
        (x3 * x3 * (y1 - y2) + x2 * x2 * (y3 - y1) + x1 * x1 * (y2 - y3)) /
        denominator;
    if (a >= 0) return p2;
    final xPeak = -b / (2 * a);
    if (!xPeak.isFinite || xPeak < x1 || xPeak > x3) return p2;
    final c =
        (x2 * x2 * (y3 - y1) + x3 * x3 * (y1 - y2) + x1 * x1 * (y2 - y3)) /
        denominator;
    return _DryPoint(xPeak, a * xPeak * xPeak + b * xPeak + c);
  }

  @override
  Widget build(BuildContext context) {
    final pi = (_number(_liquidLimit) ?? 0) - (_number(_plasticLimit) ?? 0);
    final points = _dryPoints;
    final optimum = _optimum;
    return LabPage(
      eyebrow: 'المرحلة الثالثة',
      title: 'مصنف التربة ومنحنى الرص',
      description:
          'التصنيف التمهيدي وفق USCS من نسب المناخل وحدود أتربرغ، وتحليل اختبارات بروكتر القياسية.',
      icon: Icons.terrain_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LabSectionTitle(
                  title: 'مصنف التربة USCS',
                  subtitle: 'Unified Soil Classification System',
                  icon: Icons.category_rounded,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _input(_pass4, 'المار من منخل #4', '%', 'uscs-pass4'),
                    _input(_pass200, 'المار من منخل #200', '%', 'uscs-pass200'),
                    _input(_liquidLimit, 'حد السيولة LL', '%', 'uscs-ll'),
                    _input(_plasticLimit, 'حد اللدونة PL', '%', 'uscs-pl'),
                  ],
                ),
                const SizedBox(height: 12),
                _metric('مؤشر اللدونة PI = LL − PL', pi, '%'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LabColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: LabColors.border),
                  ),
                  child: Text(
                    _classification,
                    style: const TextStyle(
                      color: LabColors.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'تصنيف تقريبي حسب البيانات المتاحة؛ التفريق بين W وP يحتاج منحنى تدرج كامل، وتحديد التربة العضوية يتطلب فحوصات إضافية.',
                  style: TextStyle(color: LabColors.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LabSectionTitle(
                  title: 'منحنى الرص بروكتر',
                  subtitle: 'Moisture–Dry Density Relationship',
                  icon: Icons.show_chart_rounded,
                ),
                const SizedBox(height: 8),
                const Text(
                  'أدخل محتوى الرطوبة w والكثافة الرطبة لكل نقطة؛ تحسب الكثافة الجافة γd = γwet / (1 + w/100).',
                  style: TextStyle(color: LabColors.muted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    headingRowHeight: 40,
                    dataRowMinHeight: 52,
                    dataRowMaxHeight: 60,
                    columns: const [
                      DataColumn(label: Text('النقطة')),
                      DataColumn(label: Text('محتوى الرطوبة w (%)')),
                      DataColumn(label: Text('الكثافة الرطبة (Mg/m³)')),
                      DataColumn(label: Text('الكثافة الجافة γd')),
                      DataColumn(label: Text('')),
                    ],
                    rows: [
                      for (var index = 0; index < _points.length; index++)
                        DataRow(
                          cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(
                              _proctorField(
                                _points[index].moisture,
                                'w-$index',
                              ),
                            ),
                            DataCell(
                              _proctorField(
                                _points[index].wetDensity,
                                'wet-$index',
                              ),
                            ),
                            DataCell(
                              Text(
                                index < points.length
                                    ? '${points[index].dryDensity.toStringAsFixed(3)} Mg/m³'
                                    : '—',
                                style: const TextStyle(color: LabColors.teal),
                              ),
                            ),
                            DataCell(
                              IconButton(
                                tooltip: 'حذف النقطة',
                                onPressed: _points.length > 3
                                    ? () => setState(
                                        () => _points.removeAt(index).dispose(),
                                      )
                                    : null,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: LabColors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _points.add(_ProctorPoint('', ''))),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('إضافة نقطة فحص'),
                  ),
                ),
                const SizedBox(height: 10),
                if (points.length != _points.length)
                  const Text(
                    'أدخل قيم رطوبة ≥ 0 وكثافة رطبة أكبر من صفر لكل نقطة.',
                    style: TextStyle(color: LabColors.red, fontSize: 11),
                  )
                else ...[
                  Container(
                    height: 280,
                    decoration: BoxDecoration(
                      color: LabColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LabColors.border),
                    ),
                    child: CustomPaint(
                      painter: _ProctorPainter(
                        points: points,
                        optimum: optimum,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (optimum != null)
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _metric('الرطوبة المثلى OMC', optimum.moisture, '%'),
                        _metric(
                          'الكثافة الجافة العظمى MDD',
                          optimum.dryDensity,
                          'Mg/m³',
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label,
    String unit,
    String key,
  ) => SizedBox(
    width: 200,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        key: ValueKey(key),
        controller: controller,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          suffixIcon: clearFieldButton(controller, () => setState(() {})),
        ),
      ),
    ),
  );

  Widget _proctorField(TextEditingController controller, String key) =>
      SizedBox(
        width: 135,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            key: ValueKey(key),
            controller: controller,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            decoration: InputDecoration(
              isDense: true,
              suffixIcon: clearFieldButton(controller, () => setState(() {})),
            ),
          ),
        ),
      );

  Widget _metric(String label, double value, String unit) => Container(
    constraints: const BoxConstraints(minWidth: 200),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: LabColors.background,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: LabColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(color: LabColors.muted, fontSize: 11),
        ),
        const SizedBox(width: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${value.toStringAsFixed(2)} $unit',
            style: const TextStyle(
              color: LabColors.teal,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ProctorPoint {
  _ProctorPoint(String moisture, String wetDensity)
    : moisture = TextEditingController(text: moisture),
      wetDensity = TextEditingController(text: wetDensity);

  final TextEditingController moisture;
  final TextEditingController wetDensity;

  void dispose() {
    moisture.dispose();
    wetDensity.dispose();
  }
}

class _DryPoint {
  const _DryPoint(this.moisture, this.dryDensity);

  final double moisture;
  final double dryDensity;
}

class _ProctorPainter extends CustomPainter {
  const _ProctorPainter({required this.points, required this.optimum});

  final List<_DryPoint> points;
  final _DryPoint? optimum;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.width <= 0 || size.height <= 0) return;
    const left = 54.0, right = 18.0, top = 20.0, bottom = 42.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    final minX = points.map((point) => point.moisture).reduce(math.min);
    final maxX = points.map((point) => point.moisture).reduce(math.max);
    final minY = points.map((point) => point.dryDensity).reduce(math.min);
    final maxY = points.map((point) => point.dryDensity).reduce(math.max);
    final dx = math.max(maxX - minX, 1);
    final dy = math.max(maxY - minY, .1);
    final x0 = minX - dx * .12, x1 = maxX + dx * .12;
    final y0 = minY - dy * .15, y1 = maxY + dy * .15;
    Offset map(double x, double y) => Offset(
      plot.left + (x - x0) / (x1 - x0) * plot.width,
      plot.bottom - (y - y0) / (y1 - y0) * plot.height,
    );
    final axis = Paint()
      ..color = LabColors.muted
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(plot.left, plot.top),
      Offset(plot.left, plot.bottom),
      axis,
    );
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      axis,
    );
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = map(points[i].moisture, points[i].dryDensity);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (final item in points) {
      canvas.drawCircle(
        map(item.moisture, item.dryDensity),
        4,
        Paint()..color = LabColors.teal,
      );
    }
    if (optimum case final peak?) {
      final point = map(peak.moisture, peak.dryDensity);
      canvas.drawCircle(point, 6, Paint()..color = LabColors.amber);
      canvas.drawLine(
        Offset(point.dx, plot.bottom),
        point,
        Paint()
          ..color = LabColors.amber.withValues(alpha: .6)
          ..strokeWidth = 1,
      );
    }
    _label(
      canvas,
      'w (%)',
      Offset(plot.center.dx - 18, size.height - 25),
      LabColors.text,
    );
    _label(canvas, 'γd', const Offset(8, 8), LabColors.text);
    _label(
      canvas,
      minX.toStringAsFixed(1),
      Offset(plot.left - 10, plot.bottom + 5),
      LabColors.muted,
    );
    _label(
      canvas,
      maxX.toStringAsFixed(1),
      Offset(plot.right - 20, plot.bottom + 5),
      LabColors.muted,
    );
  }

  static void _label(Canvas canvas, String text, Offset offset, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ProctorPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.optimum != optimum;
}
