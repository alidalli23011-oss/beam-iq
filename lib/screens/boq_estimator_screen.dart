import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/boq_calculations.dart';
import '../utils/calculation_pdf.dart';
import '../utils/download_bytes.dart';
import '../utils/local_projects.dart';
import '../utils/workspace_data.dart';
import '../widgets/local_market_boq_card.dart';

class BoqEstimatorScreen extends StatefulWidget {
  const BoqEstimatorScreen({super.key, this.initialWorkspace});

  final Map<String, dynamic>? initialWorkspace;

  @override
  State<BoqEstimatorScreen> createState() => _BoqEstimatorScreenState();
}

class _BoqEstimatorScreenState extends State<BoqEstimatorScreen>
    with SingleTickerProviderStateMixin {
  final _volume = TextEditingController(text: '10');
  final _length = TextEditingController(text: '10');
  final _width = TextEditingController(text: '5');
  final _thickness = TextEditingController(text: '0.2');
  final _rebarValue = TextEditingController(text: '100');
  final _wastage = TextEditingController(text: '5');
  final _wallArea = TextEditingController(text: '30');
  final _wallLength = TextEditingController(text: '10');
  final _wallHeight = TextEditingController(text: '3');
  final _openings = TextEditingController(text: '2');
  final Map<String, TextEditingController> _prices = {};
  late final TabController _tabs;
  String _element = 'slab';
  String _mix = '1:2:4';
  String _currency = 'IQD';
  String _mortarRatio = '1:3';
  double _wallThickness = 0.12;
  bool _useVolume = true;
  bool _directRebar = false;
  bool _useWallArea = false;
  bool _includePlaster = false;

  double _number(TextEditingController controller) {
    final value = double.tryParse(controller.text) ?? 0;
    return value.isFinite && value > 0 ? value : 0;
  }

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this)
      ..addListener(() => setState(() {}));
    Map<String, dynamic>? initialWorkspace = widget.initialWorkspace;
    if (initialWorkspace == null) {
      try {
        final project = workspaceFromCurrentUrl();
        if (project?['tool'] == 'boq_estimator') {
          initialWorkspace = project!['data'] as Map<String, dynamic>;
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
    if (initialWorkspace != null) {
      _loadWorkspace(initialWorkspace, rebuild: false);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final controller in [
      _volume,
      _length,
      _width,
      _thickness,
      _rebarValue,
      _wastage,
      _wallArea,
      _wallLength,
      _wallHeight,
      _openings,
      ..._prices.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  ConcreteEstimate get _concrete => estimateConcrete(
    mix: _mix,
    wastagePercent: _number(_wastage),
    volumeM3: _useVolume ? _number(_volume) : null,
    lengthM: _useVolume ? null : _number(_length),
    widthM: _useVolume ? null : _number(_width),
    thicknessM: _useVolume ? null : _number(_thickness),
    rebarRateKgPerM3: _directRebar ? 0 : _number(_rebarValue),
    directRebarKg: _directRebar ? _number(_rebarValue) : null,
  );

  MasonryEstimate get _masonry => estimateMasonry(
    wallAreaM2: _number(_wallArea),
    wallLengthM: _number(_wallLength),
    wallHeightM: _number(_wallHeight),
    useDirectArea: _useWallArea,
    wallThicknessM: _wallThickness,
    openingsM2: _number(_openings),
    mortarRatio: _mortarRatio,
    wastagePercent: _number(_wastage),
    includePlaster: _includePlaster,
  );

  Map<String, Object?> get _workspace => {
    'tab': _tabs.index,
    'element': _element,
    'mix': _mix,
    'currency': _currency,
    'mortarRatio': _mortarRatio,
    'wallThickness': _wallThickness,
    'useVolume': _useVolume,
    'directRebar': _directRebar,
    'useWallArea': _useWallArea,
    'includePlaster': _includePlaster,
    'volume': _volume.text,
    'length': _length.text,
    'width': _width.text,
    'thickness': _thickness.text,
    'rebarValue': _rebarValue.text,
    'wastage': _wastage.text,
    'wallArea': _wallArea.text,
    'wallLength': _wallLength.text,
    'wallHeight': _wallHeight.text,
    'openings': _openings.text,
    'prices': {
      for (final entry in _prices.entries) entry.key: entry.value.text,
    },
  };

  Future<void> _loadWorkspace(
    Map<String, dynamic> data, {
    bool rebuild = true,
  }) async {
    const mixes = {'1:2:4', '1:1.5:3', '1:3:6', 'C25', 'C30'};
    const elements = {'slab', 'foundation', 'column', 'beam', 'floor'};
    final mix = data['mix']?.toString();
    final element = data['element']?.toString();
    final currency = data['currency']?.toString();
    final mortarRatio = data['mortarRatio']?.toString();
    final thickness = double.tryParse(data['wallThickness']?.toString() ?? '');
    final tab = int.tryParse(data['tab']?.toString() ?? '') ?? 0;
    if ((mix != null && !mixes.contains(mix)) ||
        (element != null && !elements.contains(element)) ||
        (currency != null && !{'IQD', 'USD'}.contains(currency)) ||
        (mortarRatio != null && !{'1:3', '1:4'}.contains(mortarRatio)) ||
        (thickness != null && thickness != 0.12 && thickness != 0.24) ||
        tab < 0 ||
        tab > 2) {
      throw const FormatException('Invalid BOQ estimator project settings.');
    }
    void setText(TextEditingController controller, String key) {
      if (data[key] != null) controller.text = data[key].toString();
    }

    void update() {
      _element = element ?? _element;
      _mix = mix ?? _mix;
      _currency = currency ?? _currency;
      _mortarRatio = mortarRatio ?? _mortarRatio;
      _wallThickness = thickness ?? _wallThickness;
      _useVolume = data['useVolume'] is bool
          ? data['useVolume'] as bool
          : _useVolume;
      _directRebar = data['directRebar'] is bool
          ? data['directRebar'] as bool
          : _directRebar;
      _useWallArea = data['useWallArea'] is bool
          ? data['useWallArea'] as bool
          : _useWallArea;
      _includePlaster = data['includePlaster'] is bool
          ? data['includePlaster'] as bool
          : _includePlaster;
      setText(_volume, 'volume');
      setText(_length, 'length');
      setText(_width, 'width');
      setText(_thickness, 'thickness');
      setText(_rebarValue, 'rebarValue');
      setText(_wastage, 'wastage');
      setText(_wallArea, 'wallArea');
      setText(_wallLength, 'wallLength');
      setText(_wallHeight, 'wallHeight');
      setText(_openings, 'openings');
      final prices = data['prices'];
      if (prices is Map<String, dynamic>) {
        for (final entry in prices.entries) {
          _priceController(entry.key).text = entry.value.toString();
        }
      }
      _tabs.index = tab;
    }

    if (rebuild) {
      setState(update);
    } else {
      update();
    }
  }

  TextEditingController _priceController(String key) =>
      _prices.putIfAbsent(key, () => TextEditingController(text: '0'));

  List<_BoqLine> get _lines {
    final concrete = _concrete;
    final masonry = _masonry;
    return [
      _BoqLine(
        'concrete',
        _text('الخرسانة الجاهزة', 'Concrete'),
        'm³',
        concrete.volume,
      ),
      _BoqLine(
        'cement',
        _text('السمنت (كيس 50 كغم)', 'Cement (50 kg bag)'),
        _text('كيس', 'bag'),
        concrete.cementBags + masonry.totalCementBags,
      ),
      _BoqLine(
        'sand',
        _text('الرمل', 'Sand'),
        'm³',
        concrete.sandM3 + masonry.totalSandM3,
      ),
      _BoqLine('gravel', _text('الحصى', 'Gravel'), 'm³', concrete.gravelM3),
      _BoqLine('water', _text('الماء', 'Water'), 'L', concrete.waterLitres),
      _BoqLine(
        'rebar',
        _text('حديد التسليح', 'Reinforcement steel'),
        'kg',
        concrete.rebarKg,
      ),
      _BoqLine(
        'bricks',
        _text('الطابوق العراقي', 'Iraqi bricks'),
        _text('قطعة', 'piece'),
        masonry.brickCount.toDouble(),
      ),
    ];
  }

  double _lineTotal(_BoqLine line) =>
      line.quantity * _number(_priceController(line.key));

  double get _grandTotal =>
      _lines.fold(0, (total, line) => total + _lineTotal(line));

  String _text(String ar, String en) => context.beamText(ar, en);

  @override
  Widget build(BuildContext context) {
    return LabPage(
      eyebrow: _text(
        'المهندس الميداني · المرحلة الرابعة',
        'Field Engineer · Stage 4',
      ),
      title: _text('مُخمّن الكميات والتكاليف', 'BOQ & Cost Estimator'),
      description: _text(
        'حساب الصب والطابوق والتسعير بالعرف العراقي.',
        'Estimate concrete, brickwork, and local project costs.',
      ),
      icon: Icons.request_quote_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _saveProject,
                icon: const Icon(Icons.save_outlined),
                label: Text(_text('حفظ في مشاريعي', 'Save to My Projects')),
              ),
              OutlinedButton.icon(
                onPressed: _exportCsv,
                icon: const Icon(Icons.table_view_rounded),
                label: Text(_text('تصدير Excel (.csv)', 'Export Excel (.csv)')),
              ),
              OutlinedButton.icon(
                onPressed: _exportPdf,
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: Text(_text('تصدير تقرير PDF', 'Export PDF report')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TabBar(
            controller: _tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: _text('الخرسانة والتسليح', 'Concrete & Rebar')),
              Tab(text: _text('الطابوق واللبخ', 'Masonry & Plaster')),
              Tab(text: _text('جدول الكميات والتسعير', 'BOQ & Cost Table')),
            ],
          ),
          const SizedBox(height: 14),
          IndexedStack(
            index: _tabs.index,
            children: [_concreteTab(), _masonryTab(), _boqTab()],
          ),
        ],
      ),
    );
  }

  Widget _concreteTab() {
    final estimate = _concrete;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabSectionTitle(
                title: _text(
                  'تخمين كميات الخرسانة والتسليح',
                  'Concrete & Rebar Estimator',
                ),
                icon: Icons.foundation_rounded,
              ),
              const SizedBox(height: 12),
              _dropdown<String>(
                label: _text('نوع العنصر', 'Structural element'),
                value: _element,
                values: const ['slab', 'foundation', 'column', 'beam', 'floor'],
                labelFor: (value) => _text(
                  switch (value) {
                    'slab' => 'سقف',
                    'foundation' => 'أساس',
                    'column' => 'عمود',
                    'beam' => 'جسر',
                    _ => 'أرضية',
                  },
                  switch (value) {
                    'slab' => 'Slab',
                    'foundation' => 'Foundation',
                    'column' => 'Column',
                    'beam' => 'Beam',
                    _ => 'Floor',
                  },
                ),
                onChanged: (value) => setState(() => _element = value),
              ),
              const SizedBox(height: 8),
              _choiceRow(
                title: _text('طريقة إدخال الحجم', 'Volume input'),
                choices: [
                  _text('الحجم الكلي', 'Total volume'),
                  _text('الأبعاد', 'Dimensions'),
                ],
                selected: _useVolume ? 0 : 1,
                onSelected: (index) => setState(() => _useVolume = index == 0),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _useVolume
                    ? [
                        _field(
                          _volume,
                          _text('الحجم الكلي', 'Total volume'),
                          'm³',
                          key: 'boq-concrete-volume',
                        ),
                      ]
                    : [
                        _field(_length, _text('الطول', 'Length'), 'm'),
                        _field(_width, _text('العرض', 'Width'), 'm'),
                        _field(_thickness, _text('السمك', 'Thickness'), 'm'),
                      ],
              ),
              const SizedBox(height: 8),
              _dropdown<String>(
                label: _text('نسبة الخلط / المقاومة', 'Mix ratio / grade'),
                value: _mix,
                values: const ['1:2:4', '1:1.5:3', '1:3:6', 'C25', 'C30'],
                labelFor: (value) => value,
                onChanged: (value) => setState(() => _mix = value),
              ),
              const SizedBox(height: 8),
              _choiceRow(
                title: _text('تقدير حديد التسليح', 'Reinforcement input'),
                choices: [
                  _text('معدل kg/m³', 'Rate kg/m³'),
                  _text('وزن مباشر', 'Direct weight'),
                ],
                selected: _directRebar ? 1 : 0,
                onSelected: (index) =>
                    setState(() => _directRebar = index == 1),
              ),
              _field(
                _rebarValue,
                _directRebar
                    ? _text('وزن الحديد الكلي', 'Total rebar weight')
                    : _text('معدل التسليح التقريبي', 'Approx. rebar rate'),
                _directRebar ? 'kg' : 'kg/m³',
              ),
              const SizedBox(height: 8),
              _field(_wastage, _text('نسبة الهالك', 'Wastage'), '%'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _resultCard(
          title: _text(
            'الكميات التقديرية الفورية',
            'Instant quantity estimate',
          ),
          rows: [
            (
              _text('الخرسانة مع الهالك', 'Concrete incl. wastage'),
              estimate.volume,
              'm³',
            ),
            (
              _text('السمنت', 'Cement'),
              estimate.cementBags,
              _text('كيس', 'bag'),
            ),
            (
              _text('السمنت بالوزن', 'Cement by weight'),
              estimate.cementTonnes,
              't',
            ),
            (_text('الرمل', 'Sand'), estimate.sandM3, 'm³'),
            (_text('الحصى', 'Gravel'), estimate.gravelM3, 'm³'),
            (_text('الماء', 'Water'), estimate.waterLitres, 'L'),
            (_text('حديد التسليح', 'Reinforcement'), estimate.rebarKg, 'kg'),
            (
              _text('حديد التسليح بالطن', 'Reinforcement tonnes'),
              estimate.rebarTonnes,
              't',
            ),
          ],
        ),
        const SizedBox(height: 12),
        LocalMarketBoqCard(
          rebarTonnes: estimate.rebarTonnes,
          cementTonnes: estimate.cementTonnes,
          sandM3: estimate.sandM3,
          gravelM3: estimate.gravelM3,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _mix == 'C25' || _mix == 'C30'
                ? _text(
                    'للتقدير الأولي فقط: C25 = 400 kg cement/m³ وC30 = 450 kg/m³، ماء/سمنت 0.50، والرمل/الحصى 0.45/0.85 أو 0.42/0.82 m³ لكل m³. يجب اعتماد تصميم الخلطة المختبري للتنفيذ.',
                    'Preliminary estimates only: C25 uses 400 kg cement/m³; C30 uses 450 kg/m³, w/c = 0.50, and stated aggregate-volume assumptions. Use a laboratory mix design for construction.',
                  )
                : _text(
                    'افتراضات التقدير: معامل الحجم الجاف 1.54، كثافة السمنت السائبة 1440 kg/m³، والماء = 0.50 من وزن السمنت.',
                    'Estimate assumptions: dry-volume factor 1.54, bulk cement density 1440 kg/m³, and water = 0.50 × cement weight.',
                  ),
            style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _masonryTab() {
    final estimate = _masonry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabSectionTitle(
                title: _text(
                  'تخمين البناء بالطابوق واللبخ',
                  'Masonry & Plaster Estimator',
                ),
                icon: Icons.grid_on_rounded,
              ),
              const SizedBox(height: 12),
              _choiceRow(
                title: _text('طريقة إدخال الجدار', 'Wall input'),
                choices: [
                  _text('الطول × الارتفاع', 'Length × height'),
                  _text('المساحة الكلية', 'Wall area'),
                ],
                selected: _useWallArea ? 1 : 0,
                onSelected: (index) =>
                    setState(() => _useWallArea = index == 1),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _useWallArea
                    ? [
                        _field(
                          _wallArea,
                          _text('مساحة الجدران', 'Wall area'),
                          'm²',
                        ),
                      ]
                    : [
                        _field(
                          _wallLength,
                          _text('طول الجدار', 'Wall length'),
                          'm',
                        ),
                        _field(
                          _wallHeight,
                          _text('ارتفاع الجدار', 'Wall height'),
                          'm',
                        ),
                      ],
              ),
              const SizedBox(height: 8),
              _field(
                _openings,
                _text('مساحة الأبواب والشبابيك', 'Door/window area'),
                'm²',
              ),
              const SizedBox(height: 8),
              _choiceRow(
                title: _text('سمك الجدار', 'Wall thickness'),
                choices: [
                  _text('12 سم قاطع', '12 cm partition'),
                  _text('24 سم كامل', '24 cm full brick'),
                ],
                selected: _wallThickness == 0.12 ? 0 : 1,
                onSelected: (index) =>
                    setState(() => _wallThickness = index == 0 ? 0.12 : 0.24),
              ),
              _dropdown<String>(
                label: _text(
                  'نسبة مونة السمنت والرمل',
                  'Cement-sand mortar ratio',
                ),
                value: _mortarRatio,
                values: const ['1:3', '1:4'],
                labelFor: (value) => value,
                onChanged: (value) => setState(() => _mortarRatio = value),
              ),
              const SizedBox(height: 8),
              Material(
                color: LabColors.surface,
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _includePlaster,
                  onChanged: (value) =>
                      setState(() => _includePlaster = value ?? false),
                  title: Text(
                    _text(
                      'إضافة اللبخ/البياض للوجهين',
                      'Include plaster on both faces',
                    ),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              _field(_wastage, _text('نسبة الهالك', 'Wastage'), '%'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _resultCard(
          title: _text(
            'الكميات التقديرية الفورية',
            'Instant quantity estimate',
          ),
          rows: [
            (
              _text('مساحة الجدران الصافية', 'Net wall area'),
              estimate.netWallAreaM2,
              'm²',
            ),
            (
              _text('الطابوق مع الهالك', 'Bricks incl. wastage'),
              estimate.brickCount.toDouble(),
              _text('قطعة', 'piece'),
            ),
            (
              _text('الطابوق بالألف', 'Brick thousands'),
              estimate.brickCount / 1000,
              '× 1,000',
            ),
            (
              _text('السمنت للمونة واللبخ', 'Mortar and plaster cement'),
              estimate.totalCementBags,
              _text('كيس', 'bag'),
            ),
            (
              _text('الرمل للمونة واللبخ', 'Mortar and plaster sand'),
              estimate.totalSandM3,
              'm³',
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _text(
              'الطابوق العراقي محسوب على موديول تقريبي 25 × 8.5 سم مع مونة 10 mm؛ واللبخ (عند اختياره) بسماكة 15 mm على الوجهين. القيم تقديرية وتختلف حسب أبعاد الطابوق والتنفيذ.',
              'Brick count uses an approximate 25 × 8.5 cm Iraqi brick module with 10 mm joints. Optional plaster is 15 mm on both faces; actual dimensions and workmanship vary.',
            ),
            style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _boqTab() {
    final lines = _lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LabSectionTitle(
                      title: _text(
                        'جدول الكميات والتسعير النهائي',
                        'BOQ & Final Cost Table',
                      ),
                      icon: Icons.request_quote_rounded,
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: _dropdown<String>(
                      label: _text('العملة', 'Currency'),
                      value: _currency,
                      values: const ['IQD', 'USD'],
                      labelFor: (value) => value,
                      onChanged: (value) => setState(() => _currency = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 18,
                  columns: [
                    DataColumn(label: Text(_text('البند', 'Item'))),
                    DataColumn(label: Text(_text('الكمية', 'Quantity'))),
                    DataColumn(label: Text(_text('الوحدة', 'Unit'))),
                    DataColumn(label: Text(_text('سعر الوحدة', 'Unit price'))),
                    DataColumn(
                      label: Text(_text('الكلفة الجزئية', 'Subtotal')),
                    ),
                  ],
                  rows: [
                    for (final line in lines)
                      DataRow(
                        cells: [
                          DataCell(
                            SizedBox(width: 160, child: Text(line.label)),
                          ),
                          DataCell(_numberText(line.quantity)),
                          DataCell(Text(line.unit)),
                          DataCell(
                            SizedBox(
                              width: 120,
                              child: _field(
                                _priceController(line.key),
                                '',
                                _currency,
                                compact: true,
                                key: ValueKey('boq-price-${line.key}'),
                              ),
                            ),
                          ),
                          DataCell(_numberText(_lineTotal(line))),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: LabColors.selectedBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LabColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _text('الكلفة الإجمالية للمشروع', 'Total project cost'),
                      ),
                    ),
                    LtrText(
                      '${_grandTotal.toStringAsFixed(2)} $_currency',
                      style: TextStyle(
                        color: LabColors.teal,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _text(
                  'أدخل سعر الوحدة لكل بند؛ جميع الأسعار والإجماليات معروضة بالعملة المختارة.',
                  'Enter each unit rate; all unit prices and totals use the selected currency.',
                ),
                style: TextStyle(color: LabColors.muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _numberText(double value) => LtrText(value.toStringAsFixed(2));

  Widget _resultCard({
    required String title,
    required List<(String, double, String)> rows,
  }) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(title: title, icon: Icons.analytics_outlined),
        const SizedBox(height: 8),
        for (final (label, value, unit) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Expanded(child: Text(label)),
                LtrText(
                  '${value.toStringAsFixed(2)} $unit',
                  style: TextStyle(
                    color: LabColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    String unit, {
    Object? key,
    bool compact = false,
  }) => SizedBox(
    width: compact ? null : 180,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        key: key is Key
            ? key
            : key == null
            ? null
            : ValueKey(key),
        controller: controller,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        decoration: InputDecoration(
          labelText: label.isEmpty ? null : label,
          suffix: unit.isEmpty ? null : Text(unit),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
        ),
      ),
    ),
  );

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> values,
    required String Function(T value) labelFor,
    required ValueChanged<T> onChanged,
  }) => DropdownButtonFormField<T>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final item in values)
        DropdownMenuItem(value: item, child: Text(labelFor(item))),
    ],
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );

  Widget _choiceRow({
    required String title,
    required List<String> choices,
    required int selected,
    required ValueChanged<int> onSelected,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(color: LabColors.muted, fontSize: 11)),
      Wrap(
        spacing: 6,
        children: [
          for (var index = 0; index < choices.length; index++)
            ChoiceChip(
              label: Text(choices[index]),
              selected: selected == index,
              onSelected: (_) => onSelected(index),
            ),
        ],
      ),
    ],
  );

  Future<void> _saveProject() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) =>
          _SaveBoqProjectDialog(isArabic: context.isBeamArabic),
    );
    if (name == null || !mounted) return;
    if (name.trim().isEmpty) {
      _message(_text('أدخل اسم المشروع أولاً.', 'Enter a project name first.'));
      return;
    }
    await saveLocalProject(
      name: name.trim(),
      tool: 'boq_estimator',
      data: _workspace,
    );
    if (mounted) {
      _message(
        _text('حُفظ المشروع على هذا الجهاز.', 'Project saved on this device.'),
      );
    }
  }

  Future<void> _exportCsv() async {
    final rows = <List<String>>[
      [
        _text('البند', 'Item'),
        _text('الكمية', 'Quantity'),
        _text('الوحدة', 'Unit'),
        _text('سعر الوحدة', 'Unit price'),
        _text('الكلفة الجزئية', 'Subtotal'),
        _text('العملة', 'Currency'),
      ],
      for (final line in _lines)
        [
          line.label,
          line.quantity.toStringAsFixed(2),
          line.unit,
          _number(_priceController(line.key)).toStringAsFixed(2),
          _lineTotal(line).toStringAsFixed(2),
          _currency,
        ],
      [
        _text('الكلفة الإجمالية للمشروع', 'Total project cost'),
        '',
        '',
        '',
        _grandTotal.toStringAsFixed(2),
        _currency,
      ],
    ];
    await downloadBytesFile(
      'beam_boq_cost_estimate.csv',
      encodeBoqCsv(rows),
      'text/csv;charset=utf-8',
    );
  }

  Future<void> _exportPdf() => exportCalculationPdf(
    title: _text('مُخمّن الكميات والتكاليف', 'BOQ & Cost Estimate'),
    inputs: [
      '${_text('العنصر', 'Element')}: ${_text(_elementName(_element, true), _elementName(_element, false))}',
      '${_text('الخلطة', 'Mix')}: $_mix',
      '${_text('الحجم', 'Volume')}: ${_concrete.volume.toStringAsFixed(2)} m³',
      '${_text('الجدار الصافي', 'Net wall area')}: ${_masonry.netWallAreaM2.toStringAsFixed(2)} m²',
      '${_text('سماكة الجدار', 'Wall thickness')}: ${(_wallThickness * 100).round()} cm',
    ],
    steps: [
      'Dry concrete volume = wet volume × 1.54',
      'Net wall area = gross area - openings',
      'Brick module = 0.25 × 0.085 m; waste = ${_number(_wastage).toStringAsFixed(1)}%',
      '${_text('نسبة مونة البناء', 'Masonry mortar ratio')}: $_mortarRatio',
    ],
    results: [
      for (final line in _lines)
        '${line.label}: ${line.quantity.toStringAsFixed(2)} ${line.unit} · ${_lineTotal(line).toStringAsFixed(2)} $_currency',
      '${_text('الكلفة الإجمالية', 'Total cost')}: ${_grandTotal.toStringAsFixed(2)} $_currency',
    ],
    isArabic: context.isBeamArabic,
  );

  String _elementName(String value, bool arabic) => switch (value) {
    'slab' => arabic ? 'سقف' : 'Slab',
    'foundation' => arabic ? 'أساس' : 'Foundation',
    'column' => arabic ? 'عمود' : 'Column',
    'beam' => arabic ? 'جسر' : 'Beam',
    _ => arabic ? 'أرضية' : 'Floor',
  };

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _BoqLine {
  const _BoqLine(this.key, this.label, this.unit, this.quantity);

  final String key;
  final String label;
  final String unit;
  final double quantity;
}

class _SaveBoqProjectDialog extends StatefulWidget {
  const _SaveBoqProjectDialog({required this.isArabic});

  final bool isArabic;

  @override
  State<_SaveBoqProjectDialog> createState() => _SaveBoqProjectDialogState();
}

class _SaveBoqProjectDialogState extends State<_SaveBoqProjectDialog> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isArabic ? 'حفظ في مشاريعي' : 'Save to My Projects'),
    content: TextField(
      controller: _nameController,
      autofocus: true,
      decoration: InputDecoration(
        labelText: widget.isArabic ? 'اسم المشروع' : 'Project name',
      ),
      onSubmitted: (value) => Navigator.pop(context, value),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _nameController.text),
        child: Text(widget.isArabic ? 'حفظ' : 'Save'),
      ),
    ],
  );
}
