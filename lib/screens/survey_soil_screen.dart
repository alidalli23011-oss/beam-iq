import 'package:flutter/material.dart';
import '../lab_theme.dart';

class SurveySoilScreen extends StatefulWidget {
  const SurveySoilScreen({super.key});
  @override
  State<SurveySoilScreen> createState() => _SurveySoilScreenState();
}

class _SurveySoilScreenState extends State<SurveySoilScreen> {
  final bm = TextEditingController(text: '35.50'),
      bs = TextEditingController(text: '1.45'),
      isv = TextEditingController(text: '1.80'),
      fs = TextEditingController(text: '2.15');
  final wet = TextEditingController(text: '220'),
      dry = TextEditingController(text: '180'),
      gamma = TextEditingController(text: '16'),
      qu = TextEditingController(text: '450'),
      fsf = TextEditingController(text: '3');
  double n(TextEditingController c) => double.tryParse(c.text) ?? 0;
  @override
  void dispose() {
    for (final c in [bm, bs, isv, fs, wet, dry, gamma, qu, fsf]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double hi = n(bm) + n(bs), newRl = hi - n(fs);
    final double w = n(dry) == 0 ? 0.0 : (n(wet) - n(dry)) / n(dry) * 100;
    final double gd = n(gamma) == 0
        ? 0.0
        : (n(gamma) / (1 + w / 100)).toDouble();
    final double qall = n(fsf) == 0 ? 0.0 : n(qu) / n(fsf);
    final double gdValue = gd, wValue = w, qallValue = qall;
    return LabPage(
      eyebrow: 'المرحلة الثانية والثالثة',
      title: 'مختبر المساحة والتربة',
      description:
          'حاسبات التسوية وخصائص التربة وقابلية التحمل وفق بيانات حقلية مبسطة.',
      icon: Icons.landscape_rounded,
      child: LayoutBuilder(
        builder: (c, x) {
          final first = _levelCard(hi, newRl);
          final second = _soilCard(wValue, gdValue, qallValue);
          return x.maxWidth < 850
              ? Column(children: [first, const SizedBox(height: 12), second])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: first),
                    const SizedBox(width: 12),
                    Expanded(child: second),
                  ],
                );
        },
      ),
    );
  }

  Widget _field(TextEditingController c, String l, String u) => SizedBox(
    width: 150,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: c,
        onChanged: (v) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l,
          suffix: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(u),
          ),
        ),
      ),
    ),
  );
  Widget _levelCard(double hi, double rl) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'حاسبة التسوية المساحية',
          icon: Icons.terrain_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _field(bm, 'BM', 'm'),
            _field(bs, 'BS', 'm'),
            _field(isv, 'IS', 'm'),
            _field(fs, 'FS', 'm'),
          ],
        ),
        const SizedBox(height: 12),
        _row('ارتفاع الجهاز HI', hi, 'm'),
        _row('منسوب النقطة الجديدة', rl, 'm'),
        const SizedBox(height: 8),
        const Text(
          'طريقة الحساب: HI = BM + BS، والمنسوب الجديد = HI − FS',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );
  Widget _soilCard(double w, double gd, double qall) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'خصائص التربة والأساسات',
          icon: Icons.science_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _field(wet, 'الوزن الرطب', 'g'),
            _field(dry, 'الوزن الجاف', 'g'),
            _field(gamma, 'γ (اختياري)', 'kN/m³'),
            _field(qu, 'qu', 'kPa'),
            _field(fsf, 'FS', ''),
          ],
        ),
        const SizedBox(height: 12),
        _row('المحتوى المائي w', w, '%'),
        _row('تقريب γd', gd, 'kN/m³'),
        _row('قابلية التحمل المسموح qall', qall, 'kPa'),
      ],
    ),
  );
  Widget _row(String l, double v, String u) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(
      children: [
        Expanded(child: Text(l)),
        LtrText(
          '${v.isFinite ? v.toStringAsFixed(2) : '—'} $u',
          style: const TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}
