import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../lab_theme.dart';

enum _FootingShape { square, rectangular }

class FoundationDesignScreen extends StatefulWidget {
  const FoundationDesignScreen({super.key});

  @override
  State<FoundationDesignScreen> createState() => _FoundationDesignScreenState();
}

class _FoundationDesignScreenState extends State<FoundationDesignScreen> {
  final _load = TextEditingController(text: '900');
  final _cohesion = TextEditingController(text: '20');
  final _frictionAngle = TextEditingController(text: '30');
  final _unitWeight = TextEditingController(text: '18');
  final _depth = TextEditingController(text: '1');
  final _factorOfSafety = TextEditingController(text: '3');
  final _width = TextEditingController(text: '2');
  final _length = TextEditingController(text: '3');
  final _columnX = TextEditingController(text: '350');
  final _columnY = TextEditingController(text: '350');
  final _effectiveDepth = TextEditingController(text: '450');
  final _concreteStrength = TextEditingController(text: '28');
  _FootingShape _shape = _FootingShape.square;

  double? _value(TextEditingController controller) {
    final value = double.tryParse(controller.text);
    return value != null && value.isFinite ? value : null;
  }

  @override
  void dispose() {
    for (final controller in [
      _load,
      _cohesion,
      _frictionAngle,
      _unitWeight,
      _depth,
      _factorOfSafety,
      _width,
      _length,
      _columnX,
      _columnY,
      _effectiveDepth,
      _concreteStrength,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final load = _value(_load) ?? 0;
    final cohesion = _value(_cohesion) ?? 0;
    final phi = _value(_frictionAngle) ?? 0;
    final gamma = _value(_unitWeight) ?? 0;
    final embedment = _value(_depth) ?? 0;
    final fs = _value(_factorOfSafety) ?? 0;
    final b = _value(_width) ?? 0;
    final lEntered = _value(_length) ?? 0;
    final length = _shape == _FootingShape.square ? b : lEntered;
    final c1 = _value(_columnX) ?? 0;
    final c2 = _value(_columnY) ?? 0;
    final effectiveDepth = _value(_effectiveDepth) ?? 0;
    final fc = _value(_concreteStrength) ?? 0;
    final valid =
        load > 0 &&
        cohesion >= 0 &&
        phi >= 0 &&
        phi < 45 &&
        gamma > 0 &&
        embedment >= 0 &&
        fs > 1 &&
        b > 0 &&
        length >= b &&
        c1 > 0 &&
        c2 > 0 &&
        effectiveDepth > 0 &&
        fc > 0 &&
        b.isFinite &&
        length.isFinite;

    final phiRad = phi * math.pi / 180;
    final nQ = phi == 0
        ? 1.0
        : math.exp(math.pi * math.tan(phiRad)) *
              math.pow(math.tan(math.pi / 4 + phiRad / 2), 2);
    final nC = phi == 0 ? 5.7 : (nQ - 1) / math.tan(phiRad);
    final nGamma = phi == 0 ? 0.0 : 1.5 * (nQ - 1) * math.tan(phiRad);
    final ratio = valid ? b / length : 0.0;
    final surcharge = gamma * embedment;
    final ultimate = valid
        ? 1.3 * cohesion * nC +
              surcharge * nQ +
              .5 * gamma * b * nGamma * (1 - .2 * ratio)
        : 0.0;
    final allowable = valid ? ultimate / fs : 0.0;
    final area = b * length;
    final soilPressure = valid ? load / area : 0.0;
    final allowableLoad = allowable * area;
    final requiredSquare = valid && allowable > 0
        ? math.sqrt(load / allowable)
        : 0.0;
    final punchingPerimeter = 2 * (c1 + c2 + 2 * effectiveDepth);
    final criticalArea = (c1 + effectiveDepth) * (c2 + effectiveDepth);
    final punchingDemand = valid
        ? math.max(0.0, load - soilPressure * criticalArea / 1e6).toDouble()
        : 0.0;
    final punchingCapacity = valid
        ? .75 * .33 * math.sqrt(fc) * punchingPerimeter * effectiveDepth / 1000
        : 0.0;
    final bearingSafe = valid && soilPressure <= allowable;
    final punchingSafe = valid && punchingDemand <= punchingCapacity;

    return LabPage(
      eyebrow: 'المرحلة الرابعة',
      title: 'هندسة الأسس وقابلية التحمل',
      description:
          'تقدير أولي لقابلية تحمل التربة بمعادلة ترزاكي، أبعاد الأساس المنفصل، وفحص القص الثاقب حول العمود.',
      icon: Icons.foundation_rounded,
      child: LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LabSectionTitle(
              title: 'الأساس المنفصل · Terzaghi',
              subtitle: 'Square and rectangular isolated footings',
              icon: Icons.grid_on_rounded,
            ),
            const SizedBox(height: 8),
            const Text(
              'مدخلات التربة والأحمال',
              style: TextStyle(
                color: LabColors.amber,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                _field(_load, 'الحمل الخدمي P', 'kN'),
                _field(_cohesion, 'التماسك c', 'kPa'),
                _field(_frictionAngle, 'زاوية الاحتكاك φ', '°'),
                _field(_unitWeight, 'الوزن الحجمي γ', 'kN/m³'),
                _field(_depth, 'عمق التأسيس Df', 'm'),
                _field(_factorOfSafety, 'معامل الأمان FS', ''),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'أبعاد الأساس والعمود',
              style: TextStyle(
                color: LabColors.amber,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 205,
                  child: DropdownButtonFormField<_FootingShape>(
                    initialValue: _shape,
                    decoration: const InputDecoration(labelText: 'شكل الأساس'),
                    items: const [
                      DropdownMenuItem(
                        value: _FootingShape.square,
                        child: Text('مربع'),
                      ),
                      DropdownMenuItem(
                        value: _FootingShape.rectangular,
                        child: Text('مستطيل'),
                      ),
                    ],
                    onChanged: (shape) {
                      if (shape != null) setState(() => _shape = shape);
                    },
                  ),
                ),
                _field(_width, 'العرض B', 'm'),
                if (_shape == _FootingShape.rectangular)
                  _field(_length, 'الطول L', 'm'),
                _field(_columnX, 'بعد العمود c1', 'mm'),
                _field(_columnY, 'بعد العمود c2', 'mm'),
                _field(_effectiveDepth, 'العمق الفعال d', 'mm'),
                _field(_concreteStrength, 'مقاومة الخرسانة f′c', 'MPa'),
              ],
            ),
            const SizedBox(height: 14),
            if (!valid)
              const Text(
                'تحقق من المدخلات: الأبعاد والأحمال موجبة، c ≥ 0، 0 ≤ φ < 45°، وFS > 1.',
                style: TextStyle(color: LabColors.red, fontSize: 11),
              )
            else ...[
              const Text(
                'عوامل التحمل وخطوات الحل',
                style: TextStyle(
                  color: LabColors.amber,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 24,
                  headingRowHeight: 38,
                  dataRowMinHeight: 38,
                  dataRowMaxHeight: 44,
                  columns: const [
                    DataColumn(label: Text('المعامل/النتيجة')),
                    DataColumn(label: Text('القيمة')),
                    DataColumn(label: Text('خطوة الحساب')),
                  ],
                  rows: [
                    _row(
                      'Nq',
                      nQ.toStringAsFixed(3),
                      'e^(π tanφ) tan²(45° + φ/2)',
                    ),
                    _row(
                      'Nc',
                      nC.toStringAsFixed(3),
                      'φ=0: 5.7؛ وإلا (Nq−1)/tanφ',
                    ),
                    _row('Nγ', nGamma.toStringAsFixed(3), '1.5(Nq−1)tanφ'),
                    _row(
                      'q_ult',
                      '${ultimate.toStringAsFixed(2)} kPa',
                      '1.3cNc + γDfNq + 0.5γBNγ(1−0.2B/L)',
                    ),
                    _row(
                      'q_allow',
                      '${allowable.toStringAsFixed(2)} kPa',
                      'q_ult / FS',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _metric('الضغط أسفل القاعدة q', soilPressure, 'kPa'),
                  _metric('الحمل المسموح للقاعدة', allowableLoad, 'kN'),
                  _metric('عرض مربع مبدئي Breq', requiredSquare, 'm'),
                ],
              ),
              const SizedBox(height: 8),
              _status(
                bearingSafe
                    ? 'فحص تحمل التربة: آمن (q ≤ q_allow).'
                    : 'فحص تحمل التربة: غير آمن؛ زد أبعاد الأساس أو حسّن التربة.',
                bearingSafe,
              ),
              const Divider(height: 24),
              const Text(
                'فحص القص الثاقب حول العمود',
                style: TextStyle(
                  color: LabColors.amber,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              _metric('محيط القص bo', punchingPerimeter, 'mm'),
              _metric('طلب القص Vu', punchingDemand, 'kN'),
              _metric('مقاومة القص φVc', punchingCapacity, 'kN'),
              _status(
                punchingSafe
                    ? 'فحص القص الثاقب: آمن وفق تقدير φVc = 0.75·0.33√f′c·bo·d.'
                    : 'فحص القص الثاقب: غير آمن؛ زد السمك/العمق الفعال أو أبعاد العمود.',
                punchingSafe,
              ),
            ],
            const SizedBox(height: 10),
            const Text(
              'حسابات تعليمية أولية: عوامل ترزاكي مستنتجة من φ، مع عوامل شكل مستطيل مبسطة. لا تشمل المياه الجوفية أو اللامركزية أو الانهيار بالقص أحادي الاتجاه؛ يلزم تحقق مهندس وفق الكود المحلي.',
              style: TextStyle(
                color: LabColors.muted,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  DataRow _row(String label, String value, String equation) => DataRow(
    cells: [
      DataCell(Text(label)),
      DataCell(Text(value, style: const TextStyle(color: LabColors.teal))),
      DataCell(Text(equation)),
    ],
  );

  Widget _field(TextEditingController controller, String label, String unit) =>
      SizedBox(
        width: 180,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: controller,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              suffixText: unit,
              suffixIcon: clearFieldButton(controller, () => setState(() {})),
            ),
          ),
        ),
      );

  Widget _metric(String label, double value, String unit) => Container(
    constraints: const BoxConstraints(minWidth: 175),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: LabColors.background,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: LabColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: LabColors.muted, fontSize: 10),
        ),
        const SizedBox(height: 5),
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

  Widget _status(String message, bool safe) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      message,
      style: TextStyle(
        color: safe ? LabColors.teal : LabColors.red,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
