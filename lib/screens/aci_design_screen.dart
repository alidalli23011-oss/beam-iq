import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';

class AciDesignScreen extends StatefulWidget {
  const AciDesignScreen({super.key});
  @override
  State<AciDesignScreen> createState() => _AciDesignScreenState();
}

class _AciDesignScreenState extends State<AciDesignScreen> {
  final b = TextEditingController(text: '300');
  final d = TextEditingController(text: '500');
  final fc = TextEditingController(text: '28');
  final fy = TextEditingController(text: '420');
  final muController = TextEditingController(text: '432');
  final answer = TextEditingController();
  double _barDiameter = 16;
  bool checkMode = false;
  bool checked = false;
  double get _b => double.tryParse(b.text) ?? 0;
  double get _d => double.tryParse(d.text) ?? 0;
  double get _fc => double.tryParse(fc.text) ?? 0;
  double get _fy => double.tryParse(fy.text) ?? 0;

  @override
  void dispose() {
    for (final c in [b, d, fc, fy, muController, answer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _export(double mu, double rn, double rho, double requiredAs) =>
      exportCalculationPdf(
        title: 'ACI 318 reinforced concrete beam design',
        inputs: [
          'b = ${b.text} mm; d = ${d.text} mm',
          'fc = ${fc.text} MPa; fy = ${fy.text} MPa',
          'Mu = ${muController.text} kN.m',
        ],
        steps: [
          'Mu = 1.2 MD + 1.6 ML',
          'Rn = Mu * 10^6 / (0.9 b d^2)',
          'rho = 0.85 fc / fy * (1 - sqrt(1 - 2 Rn / (0.85 fc)))',
          'As = rho b d',
        ],
        results: [
          'Mu = ${mu.toStringAsFixed(2)} kN.m',
          'Rn = ${rn.toStringAsFixed(3)} MPa',
          'rho = ${(rho * 100).toStringAsFixed(3)} %',
          'As = ${requiredAs.toStringAsFixed(2)} mm2',
        ],
        isArabic: context.isBeamArabic,
      );

  @override
  Widget build(BuildContext context) {
    final mu = double.tryParse(muController.text) ?? 0;
    final valid = [
      _b,
      _d,
      _fc,
      _fy,
      mu,
    ].every((value) => value.isFinite && value > 0);
    final rn = valid ? mu * 1e6 / (0.9 * _b * _d * _d) : 0.0;
    final discriminant = 1 - 2 * rn / (0.85 * (_fc > 0 ? _fc : 1));
    final rho = valid && discriminant >= 0
        ? 0.85 * _fc / _fy * (1 - math.sqrt(discriminant))
        : 0.0;
    final requiredAs = rho * _b * _d;
    final rhoMin = _fy > 0 && _fc > 0 && _fc.isFinite
        ? math.max(0.25 * math.sqrt(_fc) / _fy, 1.4 / _fy)
        : 0.0;
    final beta1 =
        (_fc <= 28 ? 0.85 : (0.85 - 0.05 * (_fc - 28) / 7).clamp(0.65, 0.85))
            .toDouble();
    final rhoBalanced = 0.85 * beta1 * _fc / _fy * 600 / (600 + _fy);
    final rhoMax = 0.75 * rhoBalanced;
    final codeValid =
        valid && discriminant >= 0 && rho >= rhoMin && rho <= rhoMax && rho > 0;
    final entered = double.tryParse(answer.text);
    final checkedCorrect =
        entered != null &&
        requiredAs > 0 &&
        (entered - requiredAs).abs() / requiredAs <= .02;
    final barArea = math.pi * _barDiameter * _barDiameter / 4;
    final minimumAs = rhoMin * _b * _d;
    final suggestedBars = requiredAs > 0
        ? math.max(2, (math.max(requiredAs, minimumAs) / barArea).ceil())
        : 0;
    final providedAs = suggestedBars * barArea;
    final providedRho = _b * _d > 0 ? providedAs / (_b * _d) : 0.0;
    final providedPass = providedRho >= rhoMin && providedRho <= rhoMax;
    return LabPage(
      eyebrow: 'المرحلة الثالثة',
      title: 'مصمم المقاطع الخرسانية المسلحة ACI 318',
      description:
          'تصميم أولي لعتبة مستطيلة مسلحة أحادية التسليح وفحص نسب التسليح وحدودها وفق ACI 318.',
      icon: Icons.foundation_rounded,
      child: LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LabSectionTitle(
              title: 'مدخلات المقطع والأحمال',
              icon: Icons.tune_rounded,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _field(b, 'عرض المقطع b', 'mm'),
                _field(d, 'العمق الفعال d', 'mm'),
                _field(fc, 'f′c', 'MPa'),
                _field(fy, 'fy', 'MPa'),
                _field(muController, 'العزم المسلط Mu', 'kN·m'),
                _barSelector(),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    b.text = '300';
                    d.text = '500';
                    fc.text = '28';
                    fy.text = '420';
                    muController.text = '432';
                    checked = false;
                  }),
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(
                    context.beamText('تحميل مثال جامعي', 'Load sample'),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _export(mu, rn, rho, requiredAs),
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('تصدير تقرير PDF'),
                ),
                FilterChip(
                  label: const Text('Check My Work'),
                  selected: checkMode,
                  onSelected: (value) => setState(() {
                    checkMode = value;
                    checked = false;
                    answer.clear();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LtrText(
              'Mu = ${mu.toStringAsFixed(2)} kN·m',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: LabColors.teal,
              ),
            ),
            if (checkMode) ...[
              const SizedBox(height: 10),
              const Text('احسب مساحة التسليح As يدوياً ثم أدخل الناتج (mm²).'),
              const SizedBox(height: 6),
              _field(answer, 'ناتجك اليدوي As', 'mm²'),
              ElevatedButton(
                onPressed: () => setState(() => checked = true),
                child: const Text('تحقق من الحل'),
              ),
              if (checked)
                Text(
                  checkedCorrect
                      ? 'إجابة صحيحة ضمن سماحية 2%.'
                      : entered == null
                      ? 'أدخل قيمة رقمية صحيحة.'
                      : 'راجع الوحدات: التحويل من kN·m إلى N·mm يتطلب ×10⁶.',
                  style: TextStyle(
                    color: checkedCorrect ? LabColors.teal : LabColors.red,
                  ),
                ),
            ],
            const SizedBox(height: 8),
            _row('معامل المقاومة Rn', rn, 'MPa'),
            _row('نسبة التسليح ρ', rho * 100, '%'),
            if (!checkMode || checked)
              _row('مساحة الحديد المطلوبة As', requiredAs, 'mm²'),
            _row('ρmin', rhoMin * 100, '%'),
            _row('ρmax', rhoMax * 100, '%'),
            LtrText(
              suggestedBars > 0
                  ? 'اقتراح: $suggestedBars Ø${_barDiameter.toStringAsFixed(0)} mm · As,prov = ${providedAs.toStringAsFixed(1)} mm²'
                  : 'أدخل قيماً موجبة صالحة',
              style: TextStyle(color: LabColors.amber),
            ),
            const SizedBox(height: 8),
            if (suggestedBars > 0)
              Text(
                providedPass
                    ? 'التسليح المقترح ضمن حدود النسبة الدنيا والعليا.'
                    : 'تغيير عدد الأسياخ/قطرها مطلوب للوصول إلى حدود التسليح.',
                style: TextStyle(
                  color: providedPass ? LabColors.teal : LabColors.red,
                ),
              ),
            Text(
              codeValid
                  ? '✓ نسبة التسليح ضمن الحدود الحسابية'
                  : '⚠ المقطع/التسليح خارج الحدود أو يتطلب إعادة تصميم',
              style: TextStyle(
                color: codeValid ? LabColors.teal : LabColors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barSelector() => SizedBox(
    width: 190,
    child: DropdownButtonFormField<double>(
      initialValue: _barDiameter,
      decoration: const InputDecoration(
        labelText: 'قطر السيخ المقترح',
        suffixText: 'mm',
      ),
      items: const [12, 16, 20, 25, 28, 32]
          .map(
            (diameter) => DropdownMenuItem(
              value: diameter.toDouble(),
              child: Text('Ø$diameter mm'),
            ),
          )
          .toList(),
      onChanged: (diameter) {
        if (diameter != null) setState(() => _barDiameter = diameter);
      },
    ),
  );

  Widget _field(TextEditingController c, String label, String unit) => SizedBox(
    width: 190,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: c,
        onChanged: (_) => setState(() => checked = false),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: clearFieldButton(
            c,
            () => setState(() => checked = false),
          ),
          suffix: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(unit),
          ),
        ),
      ),
    ),
  );

  Widget _row(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        LtrText(
          '${value.toStringAsFixed(3)} $unit',
          style: TextStyle(color: LabColors.text),
        ),
      ],
    ),
  );
}
