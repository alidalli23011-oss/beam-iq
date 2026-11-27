import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../lab_theme.dart';

class FluidsHydraulicsScreen extends StatefulWidget {
  const FluidsHydraulicsScreen({super.key});
  @override
  State<FluidsHydraulicsScreen> createState() => _FluidsHydraulicsScreenState();
}

class _FluidsHydraulicsScreenState extends State<FluidsHydraulicsScreen> {
  final _width = TextEditingController(text: '2');
  final _depth = TextEditingController(text: '1');
  final _slope = TextEditingController(text: '0.001');
  final _roughness = TextEditingController(text: '0.015');
  final _diameter = TextEditingController(text: '0.1');
  final _velocity = TextEditingController(text: '1.5');
  final _kinematicViscosity = TextEditingController(text: '0.000001');
  double _n(TextEditingController c) => double.tryParse(c.text) ?? 0;

  @override
  void dispose() {
    for (final c in [
      _width,
      _depth,
      _slope,
      _roughness,
      _diameter,
      _velocity,
      _kinematicViscosity,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final area = _n(_width) * _n(_depth);
    final perimeter = _n(_width) + 2 * _n(_depth);
    final hydraulicRadius = perimeter <= 0 ? 0.0 : area / perimeter;
    final slope = _n(_slope);
    final n = _n(_roughness);
    final velocity = n <= 0 || slope <= 0
        ? 0.0
        : math.pow(hydraulicRadius, 2 / 3).toDouble() * math.sqrt(slope) / n;
    final discharge = velocity * area;
    final nu = _n(_kinematicViscosity);
    final reynolds = nu <= 0 ? 0.0 : _n(_velocity) * _n(_diameter) / nu;
    final flowType = reynolds < 2300
        ? 'جريان صفحي Laminar'
        : reynolds > 4000
        ? 'جريان مضطرب Turbulent'
        : 'منطقة انتقالية Transitional';

    return LabPage(
      eyebrow: 'المرحلة الثانية والثالثة',
      title: 'مختبر الموائع والهيدروليك',
      description:
          'قناة مستطيلة مفتوحة بمعادلة ماننغ، ورقم رينولدز لتصنيف الجريان.',
      icon: Icons.water_drop_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final manning = _manningCard(hydraulicRadius, velocity, discharge);
          final reynoldsCard = _reynoldsCard(reynolds, flowType);
          if (constraints.maxWidth < 850) {
            return Column(
              children: [manning, const SizedBox(height: 12), reynoldsCard],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: manning),
              const SizedBox(width: 12),
              Expanded(child: reynoldsCard),
            ],
          );
        },
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String unit) => SizedBox(
    width: 165,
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

  Widget _manningCard(double radius, double velocity, double discharge) =>
      LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LabSectionTitle(
              title: 'الجريان في القنوات المفتوحة',
              subtitle: 'Manning equation',
              icon: Icons.waves_rounded,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _field(_width, 'عرض القناة b', 'm'),
                _field(_depth, 'عمق الماء y', 'm'),
                _field(_slope, 'ميل الطاقة S', ''),
                _field(_roughness, 'معامل ماننغ n', ''),
              ],
            ),
            const SizedBox(height: 12),
            _result('نصف القطر الهيدروليكي R', radius, 'm'),
            _result('السرعة V = (1/n)R²⁄³S½', velocity, 'm/s'),
            _result('التصريف Q = VA', discharge, 'm³/s'),
          ],
        ),
      );

  Widget _reynoldsCard(double value, String flowType) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'رقم رينولدز',
          subtitle: 'Re = VD / ν',
          icon: Icons.speed_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _field(_velocity, 'السرعة V', 'm/s'),
            _field(_diameter, 'القطر/البعد D', 'm'),
            _field(_kinematicViscosity, 'اللزوجة الحركية ν', 'm²/s'),
          ],
        ),
        const SizedBox(height: 18),
        _result('Re', value, ''),
        Text(
          flowType,
          style: const TextStyle(
            color: LabColors.teal,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Text(
          'حدود 2300 و4000 إرشادية للجريان داخل الأنابيب الدائرية.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _result(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        LtrText(
          '${value.isFinite ? value.toStringAsFixed(3) : '—'} $unit',
          style: const TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}
