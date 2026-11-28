import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../lab_theme.dart';

class SiteEstimatorScreen extends StatefulWidget {
  const SiteEstimatorScreen({super.key});
  @override
  State<SiteEstimatorScreen> createState() => _SiteEstimatorScreenState();
}

class _SiteEstimatorScreenState extends State<SiteEstimatorScreen> {
  final _volume = TextEditingController(text: '10');
  final _length = TextEditingController(text: '10');
  final _height = TextEditingController(text: '3');
  final _openings = TextEditingController(text: '2');
  final _diameter = TextEditingController(text: '16');
  final _bars = TextEditingController(text: '20');
  final _barLength = TextEditingController(text: '6');
  String _mix = '1:2:4';
  String _masonry = 'طابوق عراقي';
  double _n(TextEditingController c) => double.tryParse(c.text) ?? 0;

  @override
  void dispose() {
    for (final c in [
      _volume,
      _length,
      _height,
      _openings,
      _diameter,
      _bars,
      _barLength,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratio = _mix.split(':').map(double.parse).toList();
    final total = ratio.reduce((a, b) => a + b);
    final dryVolume = _n(_volume) * 1.54;
    final cementKg = dryVolume * ratio[0] / total * 1440;
    final cementBags = cementKg / 50;
    final sand = dryVolume * ratio[1] / total;
    final gravel = dryVolume * ratio[2] / total;
    final wallArea = math.max(0.0, _n(_length) * _n(_height) - _n(_openings));
    final moduleArea = _masonry == 'طابوق عراقي' ? .25 * .085 : .41 * .21;
    final units = wallArea / moduleArea * 1.05;
    final weight =
        math.pow(_n(_diameter), 2) / 162 * _n(_bars) * _n(_barLength);
    return LabPage(
      eyebrow: 'المرحلة الرابعة · التدريب الصيفي',
      title: 'حاسبة التخمين والكميات الميدانية',
      description:
          'تقدير أولي لمكونات الخلطة، أعمال المباني، وأوزان حديد التسليح.',
      icon: Icons.construction_rounded,
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () => setState(() {
                _volume.text = '10';
                _mix = '1:2:4';
                _length.text = '10';
                _height.text = '3';
                _openings.text = '2';
                _masonry = 'طابوق عراقي';
                _diameter.text = '16';
                _bars.text = '20';
                _barLength.text = '6';
              }),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('تحميل مثال جامعي'),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                _concreteCard(cementBags, sand, gravel),
                _masonryCard(wallArea, units),
                _rebarCard(weight.toDouble()),
              ];
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final card in cards)
                    SizedBox(
                      width: constraints.maxWidth < 850
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 24) / 3,
                      child: card,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String unit) => SizedBox(
    width: 150,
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

  Widget _concreteCard(double bags, double sand, double gravel) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'مكونات الخلطة الخرسانية',
          icon: Icons.view_in_ar_rounded,
        ),
        const SizedBox(height: 10),
        _field(_volume, 'حجم الخرسانة', 'm³'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _mix,
          decoration: const InputDecoration(labelText: 'نسبة الخلط'),
          items: const [
            DropdownMenuItem(value: '1:2:4', child: Text('1:2:4')),
            DropdownMenuItem(value: '1:1.5:3', child: Text('1:1.5:3')),
          ],
          onChanged: (v) => setState(() => _mix = v ?? _mix),
        ),
        _metric('أكياس السمنت (50 kg)', bags, 'كيس'),
        _metric('الرمل', sand, 'm³'),
        _metric('الحصى', gravel, 'm³'),
        const Text(
          'اعتمد معامل حجم جاف 1.54 وكثافة سائبة للسمنت 1440 kg/m³.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _masonryCard(double area, double units) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'حاسبة الطابوق والبلوك',
          icon: Icons.grid_on_rounded,
        ),
        const SizedBox(height: 10),
        _field(_length, 'طول الجدار', 'm'),
        _field(_height, 'ارتفاع الجدار', 'm'),
        _field(_openings, 'مساحة الفتحات', 'm²'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _masonry,
          decoration: const InputDecoration(labelText: 'نوع البناء'),
          items: const [
            DropdownMenuItem(
              value: 'طابوق عراقي',
              child: Text('طابوق عراقي 24×11.5×7.5 cm'),
            ),
            DropdownMenuItem(value: 'بلوك', child: Text('بلوك 40×20×20 cm')),
          ],
          onChanged: (v) => setState(() => _masonry = v ?? _masonry),
        ),
        _metric('مساحة البناء الصافية', area, 'm²'),
        _metric('العدد مع هالك 5%', units, 'وحدة'),
        const Text(
          'حُسبت المونة الاسمية بسماكة 10 mm ضمن أبعاد الموديول.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _rebarCard(double weight) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'وزن حديد التسليح',
          icon: Icons.straighten_rounded,
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _diameter.text,
          decoration: const InputDecoration(labelText: 'قطر السيخ'),
          items: const ['10', '12', '16', '20', '25']
              .map(
                (d) => DropdownMenuItem(
                  value: d,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('Ø$d mm'),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _diameter.text = v ?? '16'),
        ),
        _field(_bars, 'عدد الأسياخ', 'سيخ'),
        _field(_barLength, 'طول السيخ الواحد', 'm'),
        _metric('الوزن الكلي', weight, 'kg'),
        _metric('الوزن بالطن', weight / 1000, 'Ton'),
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            'W = D² / 162 × L',
            style: TextStyle(color: LabColors.amber),
          ),
        ),
      ],
    ),
  );

  Widget _metric(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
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
