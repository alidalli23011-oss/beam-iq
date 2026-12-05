import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../beam_language.dart';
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
  final _pipeDischarge = TextEditingController(text: '0.02');
  final _pipeSpeed = TextEditingController(text: '1.5');
  final _pipeDiameter = TextEditingController(text: '0.2');
  final _pipeLength = TextEditingController(text: '50');
  final _relativeRoughness = TextEditingController(text: '0.0001');
  final _pipeViscosity = TextEditingController(text: '0.000001');
  bool _useDischarge = true;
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
      _pipeDischarge,
      _pipeSpeed,
      _pipeDiameter,
      _pipeLength,
      _relativeRoughness,
      _pipeViscosity,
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
      description: context.beamText(
        'حلل الجريان واحسب فواقد القنوات والأنابيب.',
        'Analyze flow and calculate channel and pipe losses.',
      ),
      icon: Icons.water_drop_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final manning = _manningCard(hydraulicRadius, velocity, discharge);
          final reynoldsCard = _reynoldsCard(reynolds, flowType);
          final existingTools = constraints.maxWidth < 850
              ? Column(
                  children: [manning, const SizedBox(height: 12), reynoldsCard],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: manning),
                    const SizedBox(width: 12),
                    Expanded(child: reynoldsCard),
                  ],
                );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              existingTools,
              const SizedBox(height: 12),
              _pipeLossCard(),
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
          suffixIcon: clearFieldButton(c, () => setState(() {})),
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
          style: TextStyle(
            color: LabColors.teal,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          'حدود 2300 و4000 إرشادية للجريان داخل الأنابيب الدائرية.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _pipeLossCard() {
    final q = _n(_pipeDischarge);
    final inputVelocity = _n(_pipeSpeed);
    final diameter = _n(_pipeDiameter);
    final length = _n(_pipeLength);
    final relativeRoughness = _n(_relativeRoughness);
    final viscosity = _n(_pipeViscosity);
    final area = math.pi * diameter * diameter / 4;
    final inputsValid =
        diameter > 0 &&
        diameter.isFinite &&
        length >= 0 &&
        length.isFinite &&
        q.isFinite &&
        inputVelocity.isFinite &&
        relativeRoughness >= 0 &&
        relativeRoughness.isFinite &&
        relativeRoughness <= .1 &&
        viscosity > 0 &&
        viscosity.isFinite &&
        (_useDischarge ? q > 0 : inputVelocity > 0);
    final calculatedVelocity = inputsValid
        ? (_useDischarge ? q / area : inputVelocity)
        : 0.0;
    final calculatedReynolds = inputsValid
        ? calculatedVelocity * diameter / viscosity
        : 0.0;
    final valid =
        inputsValid &&
        area.isFinite &&
        area > 0 &&
        calculatedVelocity.isFinite &&
        calculatedVelocity > 0 &&
        calculatedReynolds.isFinite &&
        calculatedReynolds > 0;
    final velocity = valid ? calculatedVelocity : 0.0;
    final discharge = valid ? (_useDischarge ? q : velocity * area) : 0.0;
    final reynolds = valid ? calculatedReynolds : 0.0;
    final flowType = reynolds < 2300
        ? 'Laminar · جريان صفحي'
        : reynolds < 4000
        ? 'Transitional · منطقة انتقالية'
        : 'Turbulent · جريان مضطرب';
    final frictionFactor = valid
        ? _darcyFactor(reynolds, relativeRoughness)
        : 0.0;
    final headLoss = valid
        ? frictionFactor *
              length /
              diameter *
              velocity *
              velocity /
              (2 * 9.80665)
        : 0.0;

    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'حاسبة الجريان وخسائر الأنابيب',
            subtitle: 'Pipe Flow · Darcy–Weisbach',
            icon: Icons.water_drop_rounded,
          ),
          const SizedBox(height: 8),
          Text(
            'اختر إدخال التصريف Q أو السرعة V؛ تُحسب القيمة الأخرى تلقائياً. اللزوجة الحركية ν بوحدة m²/s.',
            style: TextStyle(color: LabColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('إدخال التصريف Q'),
                selected: _useDischarge,
                onSelected: (_) => setState(() => _useDischarge = true),
              ),
              ChoiceChip(
                label: const Text('إدخال السرعة V'),
                selected: !_useDischarge,
                onSelected: (_) => setState(() => _useDischarge = false),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_useDischarge)
                _field(_pipeDischarge, 'التصريف Q', 'm³/s')
              else
                _field(_pipeSpeed, 'السرعة V', 'm/s'),
              _field(_pipeDiameter, 'قطر الأنبوب D', 'm'),
              _field(_pipeLength, 'طول الأنبوب L', 'm'),
              _field(_relativeRoughness, 'الخشونة النسبية ε/D', ''),
              _field(_pipeViscosity, 'اللزوجة الحركية ν', 'm²/s'),
            ],
          ),
          const SizedBox(height: 14),
          if (!valid)
            Text(
              'تحقق من القيم: D وν موجبان، L غير سالب، 0 ≤ ε/D ≤ 0.1، وQ أو V موجب.',
              style: TextStyle(color: LabColors.red, fontSize: 11),
            )
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _resultMetric('التصريف Q', discharge, 'm³/s'),
                _resultMetric('السرعة V', velocity, 'm/s'),
                _resultMetric('رقم رينولدز Re', reynolds, ''),
                _resultMetric('معامل دارسي f', frictionFactor, ''),
                _resultMetric('فقد الحمل hf', headLoss, 'm'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$flowType — hf = f (L/D) V² / 2g',
              style: TextStyle(
                color: LabColors.teal,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'للتدفق المضطرب يُحل تقريب Colebrook–White تكرارياً. معامل الاحتكاك في المنطقة الانتقالية تقديري.',
              style: TextStyle(color: LabColors.muted, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  double _darcyFactor(double reynolds, double relativeRoughness) {
    if (reynolds < 2300) return 64 / reynolds;
    var factor = math
        .pow(
          -1.8 *
              math.log(
                math.pow(relativeRoughness / 3.7, 1.11) + 6.9 / reynolds,
              ) /
              math.ln10,
          -2,
        )
        .toDouble();
    for (var iteration = 0; iteration < 30; iteration++) {
      final inverseRoot =
          -2 *
          math.log(
            relativeRoughness / 3.7 + 2.51 / (reynolds * math.sqrt(factor)),
          ) /
          math.ln10;
      final next = 1 / (inverseRoot * inverseRoot);
      if ((next - factor).abs() < 1e-12) return next;
      factor = next;
    }
    return factor;
  }

  Widget _resultMetric(String label, double value, String unit) => Container(
    constraints: const BoxConstraints(minWidth: 140),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: LabColors.background,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: LabColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: LabColors.muted, fontSize: 10)),
        const SizedBox(height: 5),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${value.toStringAsPrecision(5)} $unit',
            style: TextStyle(
              color: LabColors.teal,
              fontWeight: FontWeight.w700,
            ),
          ),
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
          style: TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}
