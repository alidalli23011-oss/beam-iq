import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';

class SteelDesignScreen extends StatefulWidget {
  const SteelDesignScreen({super.key});
  @override
  State<SteelDesignScreen> createState() => _SteelDesignScreenState();
}

class _SteelDesignScreenState extends State<SteelDesignScreen> {
  final _ag = TextEditingController(text: '3000');
  final _ae = TextEditingController(text: '2700');
  final _fy = TextEditingController(text: '250');
  final _fu = TextEditingController(text: '400');
  final _k = TextEditingController(text: '1');
  final _length = TextEditingController(text: '3000');
  final _radius = TextEditingController(text: '40');
  final _e = TextEditingController(text: '200000');
  final _axialLoad = TextEditingController(text: '500');
  double _n(TextEditingController c) => double.tryParse(c.text) ?? 0;

  @override
  void dispose() {
    for (final c in [
      _ag,
      _ae,
      _fy,
      _fu,
      _k,
      _length,
      _radius,
      _e,
      _axialLoad,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ag = _n(_ag), ae = _n(_ae), fy = _n(_fy), fu = _n(_fu);
    final axialLoad = _n(_axialLoad);
    final tensileYield = .9 * fy * ag / 1000;
    final tensileRupture = .75 * fu * ae / 1000;
    final tension = math.min(tensileYield, tensileRupture);
    final slenderness = _n(_radius) <= 0
        ? 0.0
        : _n(_k) * _n(_length) / _n(_radius);
    final fe = slenderness <= 0
        ? 0.0
        : math.pi * math.pi * _n(_e) / (slenderness * slenderness);
    final fcr = fe <= 0 || fy <= 0
        ? 0.0
        : (fy / fe <= 2.25
              ? math.pow(.658, fy / fe).toDouble() * fy
              : .877 * fe);
    final compression = .9 * fcr * ag / 1000;
    final columnValid =
        ag > 0 &&
        fy > 0 &&
        _n(_k) > 0 &&
        _n(_length) > 0 &&
        _n(_radius) > 0 &&
        _n(_e) > 0 &&
        axialLoad >= 0 &&
        slenderness.isFinite &&
        fcr.isFinite;
    final demandCapacityRatio = columnValid && compression > 0
        ? axialLoad / compression
        : 0.0;
    final columnSafe = columnValid && demandCapacityRatio <= 1;
    return LabPage(
      eyebrow: 'المرحلة الرابعة',
      title: 'مختبر المنشآت الفولاذية — AISC',
      description: context.beamText(
        'تحقق من مقاومة الشد والضغط للفولاذ.',
        'Check steel members for tension and compression.',
      ),
      icon: Icons.account_tree_rounded,
      child: LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LabSectionTitle(
              title: 'خواص المقطع والمواد',
              icon: Icons.tune_rounded,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _field(_ag, 'المساحة الإجمالية Ag', 'mm²'),
                _field(_ae, 'المساحة الفعالة Ae', 'mm²'),
                _field(_fy, 'Fy', 'MPa'),
                _field(_fu, 'Fu', 'MPa'),
                _field(_k, 'معامل الطول K', ''),
                _field(_length, 'الطول غير المدعم L', 'mm'),
                _field(_radius, 'نصف قطر القصور r', 'mm'),
                _field(_e, 'معامل المرونة E', 'MPa'),
                _field(_axialLoad, 'الحمل المحوري Pu', 'kN'),
              ],
            ),
            const SizedBox(height: 14),
            _result('مقاومة الشد بالخضوع φt = 0.9FyAg', tensileYield, 'kN'),
            _result('مقاومة الشد بالتمزق φt = 0.75FuAe', tensileRupture, 'kN'),
            _result('مقاومة الشد الحاكمة', tension, 'kN'),
            _result('نسبة النحافة KL/r', slenderness, ''),
            _result('إجهاد أويلر Fe = π²E/(KL/r)²', fe, 'MPa'),
            _result('إجهاد الانبعاج الحرج Fcr', fcr, 'MPa'),
            _result('مقاومة الانضغاط φcPn (تقريب AISC)', compression, 'kN'),
            _result(
              'نسبة الطلب إلى المقاومة Pu / φcPn',
              demandCapacityRatio,
              '',
            ),
            Text(
              !columnValid
                  ? 'تحقق من مدخلات العمود والحمل المحوري.'
                  : columnSafe
                  ? '✓ العمود آمن للحمل المحوري المدخل ضمن هذا الفحص الأولي.'
                  : '⚠ العمود غير آمن للحمل المحوري المدخل؛ زد المقاومة أو غيّر المقطع.',
              style: TextStyle(
                color: columnSafe ? LabColors.teal : LabColors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'حسابات تعليمية مبسطة؛ يجب مراجعة حالات الانبعاج الموضعي، القص، الوصلات ومتطلبات إصدار AISC المعتمد.',
              style: TextStyle(color: LabColors.muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String unit) => SizedBox(
    width: 185,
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

  Widget _result(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        LtrText(
          '${value.isFinite ? value.toStringAsFixed(2) : '—'} $unit',
          style: TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}
