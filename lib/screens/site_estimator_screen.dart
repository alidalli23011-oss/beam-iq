import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/workspace_data.dart';
import '../widgets/local_market_boq_card.dart';
import '../widgets/workspace_actions.dart';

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
  void initState() {
    super.initState();
    try {
      final project = workspaceFromCurrentUrl();
      if (project?['tool'] == 'site_estimator') {
        _applyWorkspace(project!['data'] as Map<String, dynamic>);
      }
    } on FormatException catch (error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Invalid project link: ${error.message}')),
          );
        }
      });
    }
  }

  Map<String, Object?> get _workspace => {
    'volume': _volume.text,
    'mix': _mix,
    'length': _length.text,
    'height': _height.text,
    'openings': _openings.text,
    'diameter': _diameter.text,
    'bars': _bars.text,
    'barLength': _barLength.text,
    'masonry': _masonry,
  };

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final mix = data['mix']?.toString();
    final masonry = data['masonry']?.toString();
    final diameter = int.tryParse(data['diameter']?.toString() ?? '');
    if ((mix != null && !['1:2:4', '1:1.5:3'].contains(mix)) ||
        (masonry != null && !['طابوق عراقي', 'بلوك'].contains(masonry)) ||
        (diameter != null && ![10, 12, 16, 20, 25].contains(diameter))) {
      throw const FormatException('Invalid site-estimator settings.');
    }
    setState(() {
      _volume.text = data['volume']?.toString() ?? '';
      _mix = mix ?? '1:2:4';
      _length.text = data['length']?.toString() ?? '';
      _height.text = data['height']?.toString() ?? '';
      _openings.text = data['openings']?.toString() ?? '';
      _diameter.text = diameter?.toString() ?? '16';
      _bars.text = data['bars']?.toString() ?? '';
      _barLength.text = data['barLength']?.toString() ?? '';
      _masonry = masonry ?? 'طابوق عراقي';
    });
  }

  Future<void> _exportReport({
    required double cementBags,
    required double sand,
    required double gravel,
    required double wallArea,
    required double units,
    required double weight,
  }) => exportCalculationPdf(
    title: context.beamText(
      'تقرير تقدير الكميات الميدانية',
      'Site Quantity Estimate',
    ),
    inputs: [
      'Concrete volume: ${_volume.text} m3',
      'Mix ratio: $_mix',
      'Wall dimensions: ${_length.text} × ${_height.text} m',
      'Opening area: ${_openings.text} m2',
      'Rebar: Ø${_diameter.text} mm × ${_bars.text} bars × ${_barLength.text} m',
    ],
    steps: [
      'Dry concrete volume = wet volume × 1.54',
      'Net wall area = length × height - openings',
      'Steel weight = D² / 162 × count × length',
    ],
    results: [
      'Cement: ${cementBags.toStringAsFixed(2)} bags',
      'Sand: ${sand.toStringAsFixed(2)} m3',
      'Gravel: ${gravel.toStringAsFixed(2)} m3',
      'Net wall area: ${wallArea.toStringAsFixed(2)} m2',
      'Masonry units (incl. 5% waste): ${units.toStringAsFixed(0)}',
      'Rebar weight: ${weight.toStringAsFixed(2)} kg',
    ],
    isArabic: context.isBeamArabic,
  );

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
    final arabic = context.isBeamArabic;
    return LabPage(
      eyebrow: context.beamText(
        'المرحلة الرابعة · التدريب الصيفي',
        'Stage 4 · Field practice',
      ),
      title: context.beamText(
        'حاسبة التخمين والكميات الميدانية',
        'Site Quantity Estimator',
      ),
      description: context.beamText(
        'قدّر مكونات الخلطة والطابوق وأوزان التسليح.',
        'Estimate mix materials, brickwork, and reinforcement weights.',
      ),
      icon: Icons.construction_rounded,
      child: Column(
        children: [
          WorkspaceActions(
            tool: 'site_estimator',
            data: _workspace,
            onImport: _applyWorkspace,
            isArabic: arabic,
          ),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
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
                label: Text(arabic ? 'تحميل مثال جامعي' : 'Load sample'),
              ),
              OutlinedButton.icon(
                onPressed: () => _exportReport(
                  cementBags: cementBags,
                  sand: sand,
                  gravel: gravel,
                  wallArea: wallArea,
                  units: units,
                  weight: weight.toDouble(),
                ),
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: Text(arabic ? 'تصدير تقرير PDF' : 'Export PDF report'),
              ),
            ],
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
          const SizedBox(height: 12),
          LocalMarketBoqCard(
            rebarTonnes: weight.toDouble() / 1000,
            cementTonnes: cementBags * 50 / 1000,
            sandM3: sand,
            gravelM3: gravel,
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
        Text(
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
        Text(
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
        Directionality(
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
          style: TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}
