import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/navigation_history_controller.dart';
import '../widgets/workspace_actions.dart';

enum _MaterialsTab { field, hardened, cement, brick, sieve }

enum _SlumpShape { trueSlump, shear, collapse }

enum _SpecimenShape { cube, cylinder }

enum _TestAge { sevenDays, twentyEightDays }

enum _HammerAngle { horizontal, downward, upward }

enum _Efflorescence { nil, slight, moderate, heavy }

class ConstructionMaterialsLabScreen extends StatefulWidget {
  const ConstructionMaterialsLabScreen({
    super.key,
    this.initialWorkspace,
    this.initialTabIndex,
    this.onNavigation,
    this.onOpenHeritage,
  });

  final Map<String, dynamic>? initialWorkspace;
  final int? initialTabIndex;
  final NavigationStepCallback? onNavigation;
  final VoidCallback? onOpenHeritage;

  @override
  State<ConstructionMaterialsLabScreen> createState() =>
      _ConstructionMaterialsLabScreenState();
}

class _ConstructionMaterialsLabScreenState
    extends State<ConstructionMaterialsLabScreen> {
  static const _sieveSizes = [4.75, 2.36, 1.18, 0.60, 0.30, 0.15];
  static const _sieveLimits = [
    (90.0, 100.0),
    (60.0, 100.0),
    (30.0, 100.0),
    (15.0, 100.0),
    (5.0, 70.0),
    (0.0, 15.0),
  ];

  final _slump = TextEditingController(text: '75');
  final _cementTemp = TextEditingController(text: '30');
  final _cementMass = TextEditingController(text: '350');
  final _waterTemp = TextEditingController(text: '25');
  final _waterMass = TextEditingController(text: '180');
  final _sandTemp = TextEditingController(text: '32');
  final _sandMass = TextEditingController(text: '750');
  final _gravelTemp = TextEditingController(text: '30');
  final _gravelMass = TextEditingController(text: '1050');
  final _iceTarget = TextEditingController(text: '15');
  final _failureLoad = TextEditingController(text: '650');
  final _designStrength = TextEditingController(text: '25');
  final _rebound = TextEditingController(text: '35');
  final _cementWater = TextEditingController(text: '28');
  final _initialSet = TextEditingController(text: '95');
  final _finalSet = TextEditingController(text: '360');
  final _brickLoad = TextEditingController(text: '270');
  final _brickLength = TextEditingController(text: '240');
  final _brickWidth = TextEditingController(text: '115');
  final _brickDryMass = TextEditingController(text: '2600');
  final _brickWetMass = TextEditingController(text: '2950');
  final _panMass = TextEditingController(text: '40');
  final _sieveMass = List.generate(
    6,
    (index) => TextEditingController(
      text: ['5', '20', '70', '125', '120', '55'][index],
    ),
  );

  _MaterialsTab _tab = _MaterialsTab.field;
  _SlumpShape _slumpShape = _SlumpShape.trueSlump;
  _SpecimenShape _specimenShape = _SpecimenShape.cube;
  _TestAge _testAge = _TestAge.twentyEightDays;
  _HammerAngle _hammerAngle = _HammerAngle.horizontal;
  _Efflorescence _efflorescence = _Efflorescence.nil;
  int _element = 0;

  Map<String, Object?> get _workspace => {
    for (var index = 0; index < _allControllers.length; index++)
      'input$index': _allControllers[index].text,
    'tab': _tab.name,
    'slumpShape': _slumpShape.name,
    'specimenShape': _specimenShape.name,
    'testAge': _testAge.name,
    'hammerAngle': _hammerAngle.name,
    'efflorescence': _efflorescence.name,
    'element': _element,
  };

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final controllers = _allControllers;
    for (var index = 0; index < controllers.length; index++) {
      if (data['input$index'] is! String) {
        throw FormatException(
          'Invalid materials workspace field: input$index.',
        );
      }
    }
    final tab = data['tab'];
    final slumpShape = data['slumpShape'];
    final specimenShape = data['specimenShape'];
    final testAge = data['testAge'];
    final hammerAngle = data['hammerAngle'];
    final efflorescence = data['efflorescence'];
    final element = data['element'];
    if (tab is! String ||
        slumpShape is! String ||
        specimenShape is! String ||
        testAge is! String ||
        hammerAngle is! String ||
        efflorescence is! String ||
        element is! int ||
        element < 0 ||
        element > 3) {
      throw const FormatException('Invalid materials workspace options.');
    }
    final parsedTab = _MaterialsTab.values.byName(tab);
    final parsedSlumpShape = _SlumpShape.values.byName(slumpShape);
    final parsedSpecimenShape = _SpecimenShape.values.byName(specimenShape);
    final parsedTestAge = _TestAge.values.byName(testAge);
    final parsedHammerAngle = _HammerAngle.values.byName(hammerAngle);
    final parsedEfflorescence = _Efflorescence.values.byName(efflorescence);
    final selectedTab = widget.initialTabIndex == null
        ? parsedTab
        : _MaterialsTab.values[widget.initialTabIndex!.clamp(0, 4).toInt()];
    setState(() {
      for (var index = 0; index < controllers.length; index++) {
        controllers[index].text = data['input$index'] as String;
      }
      _tab = selectedTab;
      _slumpShape = parsedSlumpShape;
      _specimenShape = parsedSpecimenShape;
      _testAge = parsedTestAge;
      _hammerAngle = parsedHammerAngle;
      _efflorescence = parsedEfflorescence;
      _element = element;
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialTabIndex case final index?) {
      _tab = _MaterialsTab.values[index.clamp(0, 4).toInt()];
    }
    if (widget.initialWorkspace case final data?) _applyWorkspace(data);
  }

  List<TextEditingController> get _allControllers => [
    _slump,
    _cementTemp,
    _cementMass,
    _waterTemp,
    _waterMass,
    _sandTemp,
    _sandMass,
    _gravelTemp,
    _gravelMass,
    _iceTarget,
    _failureLoad,
    _designStrength,
    _rebound,
    _cementWater,
    _initialSet,
    _finalSet,
    _brickLoad,
    _brickLength,
    _brickWidth,
    _brickDryMass,
    _brickWetMass,
    _panMass,
    ..._sieveMass,
  ];

  double _n(TextEditingController controller) =>
      double.tryParse(controller.text.trim()) ?? double.nan;

  double get _slumpValue => _n(_slump);
  double get _mixTemperature {
    final masses = [
      _n(_cementMass),
      _n(_waterMass),
      _n(_sandMass),
      _n(_gravelMass),
    ];
    final temperatures = [
      _n(_cementTemp),
      _n(_waterTemp),
      _n(_sandTemp),
      _n(_gravelTemp),
    ];
    final total = masses.fold<double>(0, (sum, value) => sum + value);
    if (total <= 0 ||
        !total.isFinite ||
        masses.any((value) => !value.isFinite || value < 0) ||
        temperatures.any((value) => !value.isFinite)) {
      return double.nan;
    }
    return List.generate(
          masses.length,
          (index) => masses[index] * temperatures[index],
        ).fold<double>(0, (sum, value) => sum + value) /
        total;
  }

  double get _iceNeeded {
    final waterMass = _n(_waterMass);
    final waterTemp = _n(_waterTemp);
    final target = _n(_iceTarget);
    if (![waterMass, waterTemp, target].every((value) => value.isFinite) ||
        waterMass <= 0 ||
        target < 0 ||
        target >= waterTemp) {
      return double.nan;
    }
    return waterMass * 4.186 * (waterTemp - target) / (334 + 4.186 * target);
  }

  double get _loadedArea {
    if (_specimenShape == _SpecimenShape.cube) return 150 * 150;
    return math.pi * 150 * 150 / 4;
  }

  double get _measuredStrength {
    final load = _n(_failureLoad);
    if (!load.isFinite || load < 0) return double.nan;
    return load * 1000 / _loadedArea;
  }

  double get _convertedStrength =>
      _measuredStrength / (_testAge == _TestAge.sevenDays ? .70 : 1);

  double get _correctedRebound {
    final rebound = _n(_rebound);
    if (!rebound.isFinite) return double.nan;
    return rebound +
        switch (_hammerAngle) {
          _HammerAngle.horizontal => 0,
          _HammerAngle.downward => -2,
          _HammerAngle.upward => 2,
        };
  }

  double get _schmidtEstimate => math.max(0, .8 * _correctedRebound - 5);
  double get _brickStrength {
    final length = _n(_brickLength);
    final width = _n(_brickWidth);
    final load = _n(_brickLoad);
    if (![length, width, load].every((value) => value.isFinite) ||
        length <= 0 ||
        width <= 0 ||
        load < 0) {
      return double.nan;
    }
    return load * 1000 / (length * width);
  }

  double get _brickAbsorption {
    final dry = _n(_brickDryMass);
    final wet = _n(_brickWetMass);
    if (![dry, wet].every((value) => value.isFinite) || dry <= 0 || wet < dry) {
      return double.nan;
    }
    return 100 * (wet - dry) / dry;
  }

  double get _sieveTotal {
    final values = [..._sieveMass.map(_n), _n(_panMass)];
    if (values.any((value) => !value.isFinite || value < 0)) return double.nan;
    return values.fold<double>(0, (sum, value) => sum + value);
  }

  List<double> get _passing {
    final total = _sieveTotal;
    if (!total.isFinite || total <= 0) {
      return List<double>.filled(_sieveSizes.length, double.nan);
    }
    var cumulativeRetained = 0.0;
    return _sieveMass.map((controller) {
      cumulativeRetained += _n(controller);
      return (100 * (1 - cumulativeRetained / total)).clamp(0, 100).toDouble();
    }).toList();
  }

  double get _finenessModulus {
    final total = _sieveTotal;
    if (!total.isFinite || total <= 0) return double.nan;
    var cumulativeRetained = 0.0;
    var sum = 0.0;
    for (final controller in _sieveMass) {
      cumulativeRetained += _n(controller);
      sum += 100 * cumulativeRetained / total;
    }
    return sum / 100;
  }

  bool get _sieveGradingPass {
    final passing = _passing;
    return passing.every((value) => value.isFinite) &&
        List.generate(
          passing.length,
          (index) =>
              passing[index] >= _sieveLimits[index].$1 &&
              passing[index] <= _sieveLimits[index].$2,
        ).every((value) => value);
  }

  @override
  void dispose() {
    for (final controller in _allControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _loadQuickTestSample() {
    setState(() {
      _slump.text = '90';
      _failureLoad.text = '780';
      _designStrength.text = '25';
      _rebound.text = '38';
      _cementWater.text = '28';
      _initialSet.text = '110';
      _finalSet.text = '280';
      _brickLoad.text = '320';
      _brickLength.text = '240';
      _brickWidth.text = '115';
      _brickDryMass.text = '2650';
      _brickWetMass.text = '2920';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_t(
          'تم تحميل قيم فحوصات الخرسانة والمواد وفق IQS No. 5 وقابلة لتصدير PDF!',
          'Loaded Quick Test sample per IQS No. 5 with official PDF export ready!',
        )),
        backgroundColor: const Color(0xFF0284C7),
      ),
    );
  }

  String _t(String ar, String en) => context.beamText(ar, en);

  @override
  Widget build(BuildContext context) => LabPage(
    eyebrow: _t('المرحلة الأولى · مختبر المواد', 'STAGE 1 · MATERIALS LAB'),
    title: _t('مختبر مواد البناء العملي', 'Construction Materials Lab'),
    description: _t(
      'افحص الخرسانة والإسمنت والطابوق والركام.',
      'Test concrete, cement, bricks, and aggregates.',
    ),
    icon: Icons.science_rounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.onOpenHeritage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: LabColors.teal.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LabColors.teal.withValues(alpha: .2)),
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance_rounded, color: LabColors.teal, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _t(
                      'أداة مستقلة: الهندسة الإنشائية التراثية العراقية (الزقورات، الأقواس، والقير)',
                      'Independent Tool: Iraqi Heritage Engineering (Ziggurats, Arches & Bitumen)',
                    ),
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onOpenHeritage,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(_t('استكشف الأداة', 'Explore Tool')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        WorkspaceActions(
          tool: 'construction_materials',
          data: _workspace,
          onImport: _applyWorkspace,
          isArabic: context.isBeamArabic,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const ValueKey('materials-quick-test-btn'),
              onPressed: _loadQuickTestSample,
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: Text(_t('جرّب مثال جاهز', 'Quick Test')),
              style: FilledButton.styleFrom(
                backgroundColor: LabColors.teal,
                foregroundColor: Colors.black,
              ),
            ),
            FilledButton.icon(
              onPressed: _exportReport,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(
                _t('تصدير تقرير PDF رسمي', 'Export official PDF report'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final tab in _MaterialsTab.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 7),
                  child: ChoiceChip(
                    label: Text(_tabName(tab)),
                    selected: _tab == tab,
                    onSelected: (_) {
                      if (_tab == tab) return;
                      final (arabic, english) = switch (tab) {
                        _MaterialsTab.field => (
                          'فحوصات الخرسانة الطرية (الهطول والحرارة)',
                          'Fresh Concrete · Slump & Temperature',
                        ),
                        _MaterialsTab.hardened => (
                          'الخرسانة المتصلدة',
                          'Hardened Concrete Tests',
                        ),
                        _MaterialsTab.cement => (
                          'فحوصات الإسمنت',
                          'Cement Tests',
                        ),
                        _MaterialsTab.brick => (
                          'فحوصات الطابوق',
                          'Brick Tests',
                        ),
                        _MaterialsTab.sieve => (
                          'التحليل المنخلي',
                          'Sieve Analysis',
                        ),
                      };
                      widget.onNavigation?.call(
                        arabic,
                        english,
                        tab.index,
                        () => setState(() => _tab = tab),
                      );
                      setState(() => _tab = tab);
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _tabContent,
        const SizedBox(height: 12),
        LabCard(
          child: Text(
            _t(
              'ملاحظة فنية: حدود الهطول والتدرج والتصنيف المعروضة إرشادية/تعليمية. لا تستبدل نص IQS/ASTM/ACI المعتمد أو اعتماد مهندس المختبر.',
              'Technical note: displayed slump, grading, and classification limits are indicative/educational. They do not replace the adopted IQS/ASTM/ACI text or laboratory engineer approval.',
            ),
            style: TextStyle(color: LabColors.muted, fontSize: 12, height: 1.5),
          ),
        ),
      ],
    ),
  );

  String _tabName(_MaterialsTab tab) => switch ((tab, context.isBeamArabic)) {
    (_MaterialsTab.field, true) => 'فحوصات الصبة بالموقع',
    (_MaterialsTab.hardened, true) => 'الخرسانة المتصلدة',
    (_MaterialsTab.cement, true) => 'فحوصات الإسمنت',
    (_MaterialsTab.brick, true) => 'فحوصات الطابوق',
    (_MaterialsTab.sieve, true) => 'التحليل المنخلي',
    (_MaterialsTab.field, false) => 'Fresh concrete',
    (_MaterialsTab.hardened, false) => 'Hardened concrete',
    (_MaterialsTab.cement, false) => 'Cement lab',
    (_MaterialsTab.brick, false) => 'Brick lab',
    (_MaterialsTab.sieve, false) => 'Sieve analysis',
  };

  Widget get _tabContent => switch (_tab) {
    _MaterialsTab.field => _fieldTab,
    _MaterialsTab.hardened => _hardenedTab,
    _MaterialsTab.cement => _cementTab,
    _MaterialsTab.brick => _brickTab,
    _MaterialsTab.sieve => _sieveTab,
  };

  Widget _numberField(
    TextEditingController controller,
    String ar,
    String en, {
    String unit = '',
  }) => SizedBox(
    width: 205,
    child: TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: _t(ar, en),
        suffixText: unit.isEmpty ? null : unit,
      ),
    ),
  );

  Widget _select<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required String ar,
    required String en,
    required ValueChanged<T?> onChanged,
  }) => SizedBox(
    width: 230,
    child: DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: _t(ar, en)),
      items: items,
      onChanged: onChanged,
    ),
  );

  DropdownMenuItem<T> _option<T>(T value, String ar, String en) =>
      DropdownMenuItem<T>(value: value, child: Text(_t(ar, en)));

  Widget _fields(List<Widget> children) =>
      Wrap(spacing: 10, runSpacing: 10, children: children);

  Widget _section(
    String ar,
    String en,
    String subAr,
    String subEn,
    IconData icon,
  ) => LabSectionTitle(
    title: _t(ar, en),
    subtitle: _t(subAr, subEn),
    icon: icon,
  );

  Widget _result({
    required String arTitle,
    required String enTitle,
    required String value,
    required String unit,
    required bool pass,
    String? arNote,
    String? enNote,
  }) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(arTitle, enTitle),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '$value $unit',
            style: TextStyle(
              color: pass ? LabColors.teal : LabColors.red,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _t(
            arNote ?? (pass ? 'مطابق للحدود المرجعية' : 'خارج الحدود المرجعية'),
            enNote ??
                (pass ? 'Within reference limits' : 'Outside reference limits'),
          ),
          style: TextStyle(color: pass ? LabColors.teal : LabColors.red),
        ),
      ],
    ),
  );

  Widget get _fieldTab {
    final slump = _slumpValue;
    final slumpRange = switch (_element) {
      0 => (25.0, 75.0),
      1 => (50.0, 100.0),
      2 => (75.0, 100.0),
      _ => (75.0, 150.0),
    };
    final slumpValid = slump.isFinite && slump >= 0 && slump <= 300;
    final slumpPass =
        slumpValid &&
        slump >= slumpRange.$1 &&
        slump <= slumpRange.$2 &&
        _slumpShape == _SlumpShape.trueSlump;
    final mixTemp = _mixTemperature;
    final tempValid = mixTemp.isFinite;
    final tempPass = tempValid && mixTemp <= 32;
    final tempRejected = tempValid && mixTemp > 35;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section(
                'محاكي فحص الهطول',
                'Slump test simulator',
                'ASTM C143 · مدى تشغيل استرشادي حسب العنصر',
                'ASTM C143 · indicative workability range by member',
                Icons.waterfall_chart_rounded,
              ),
              const SizedBox(height: 12),
              _fields([
                _numberField(_slump, 'قيمة الهطول', 'Slump', unit: 'mm'),
                _select<int>(
                  value: _element,
                  ar: 'العنصر الإنشائي',
                  en: 'Structural member',
                  items: [
                    _option(0, 'أسس', 'Footings'),
                    _option(1, 'جدران', 'Walls'),
                    _option(2, 'سقوف وعتبات', 'Slabs and beams'),
                    _option(3, 'أعمدة', 'Columns'),
                  ],
                  onChanged: (value) => setState(() => _element = value ?? 0),
                ),
                _select<_SlumpShape>(
                  value: _slumpShape,
                  ar: 'شكل الهطول المرصود',
                  en: 'Observed slump shape',
                  items: [
                    _option(_SlumpShape.trueSlump, 'حقيقي', 'True'),
                    _option(_SlumpShape.shear, 'قصي', 'Shear'),
                    _option(_SlumpShape.collapse, 'انهيار', 'Collapse'),
                  ],
                  onChanged: (value) => setState(
                    () => _slumpShape = value ?? _SlumpShape.trueSlump,
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              SizedBox(
                height: 220,
                child: CustomPaint(
                  painter: _SlumpPainter(
                    slump: slump.isFinite ? slump : 0,
                    shape: _slumpShape,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t(
                  'النطاق المرجعي لهذا العنصر: ${slumpRange.$1.toStringAsFixed(0)}–${slumpRange.$2.toStringAsFixed(0)} mm',
                  'Indicative range for this member: ${slumpRange.$1.toStringAsFixed(0)}–${slumpRange.$2.toStringAsFixed(0)} mm',
                ),
                style: TextStyle(color: LabColors.muted),
              ),
              if (!slumpValid)
                Text(
                  _t(
                    'أدخل هطولاً بين 0 و300 مم.',
                    'Enter a slump from 0 to 300 mm.',
                  ),
                  style: TextStyle(color: LabColors.red),
                ),
              const SizedBox(height: 8),
              _result(
                arTitle: 'تقييم الهطول',
                enTitle: 'Slump assessment',
                value: slumpValid ? slump.toStringAsFixed(0) : '—',
                unit: 'mm',
                pass: slumpPass,
                arNote: !slumpValid
                    ? 'قراءة غير صالحة'
                    : _slumpShape == _SlumpShape.collapse
                    ? 'انهيار؛ أعد الفحص ولا تعتمد القراءة'
                    : _slumpShape == _SlumpShape.shear
                    ? 'هطول قصي؛ أعد الفحص'
                    : slumpPass
                    ? 'هطول حقيقي ضمن النطاق الاسترشادي'
                    : 'خارج النطاق الاسترشادي للعنصر',
                enNote: !slumpValid
                    ? 'Invalid reading'
                    : _slumpShape == _SlumpShape.collapse
                    ? 'Collapse; repeat the test and reject this reading'
                    : _slumpShape == _SlumpShape.shear
                    ? 'Shear slump; repeat the test'
                    : slumpPass
                    ? 'True slump within the indicative range'
                    : 'Outside the indicative member range',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section(
                'حرارة الخلطة الخرسانية',
                'Concrete mix temperature',
                'ACI 305R · متوسط موزون بالكتلة، بافتراض سعات حرارية متقاربة',
                'ACI 305R · mass-weighted estimate assuming similar heat capacities',
                Icons.device_thermostat_rounded,
              ),
              const SizedBox(height: 12),
              _fields([
                _numberField(
                  _cementTemp,
                  'حرارة الإسمنت',
                  'Cement temperature',
                  unit: '°C',
                ),
                _numberField(
                  _cementMass,
                  'وزن الإسمنت',
                  'Cement mass',
                  unit: 'kg',
                ),
                _numberField(
                  _waterTemp,
                  'حرارة الماء',
                  'Water temperature',
                  unit: '°C',
                ),
                _numberField(_waterMass, 'وزن الماء', 'Water mass', unit: 'kg'),
                _numberField(
                  _sandTemp,
                  'حرارة الركام الناعم',
                  'Fine aggregate temperature',
                  unit: '°C',
                ),
                _numberField(
                  _sandMass,
                  'وزن الركام الناعم',
                  'Fine aggregate mass',
                  unit: 'kg',
                ),
                _numberField(
                  _gravelTemp,
                  'حرارة الركام الخشن',
                  'Coarse aggregate temperature',
                  unit: '°C',
                ),
                _numberField(
                  _gravelMass,
                  'وزن الركام الخشن',
                  'Coarse aggregate mass',
                  unit: 'kg',
                ),
              ]),
              const SizedBox(height: 10),
              _result(
                arTitle: 'درجة حرارة الخلطة المحسوبة',
                enTitle: 'Estimated mix temperature',
                value: tempValid ? mixTemp.toStringAsFixed(1) : '—',
                unit: '°C',
                pass: tempPass,
                arNote: !tempValid
                    ? 'تحقق من الأوزان والدرجات المدخلة'
                    : tempRejected
                    ? 'مرفوضة: تتجاوز 35°C'
                    : mixTemp > 32
                    ? 'تنبيه: أجواء حارة؛ تتجاوز 32°C'
                    : 'ضمن حد التنبيه الحراري (≤32°C)',
                enNote: !tempValid
                    ? 'Check entered masses and temperatures'
                    : tempRejected
                    ? 'Reject: exceeds 35°C'
                    : mixTemp > 32
                    ? 'Warning: hot-weather threshold exceeded (32°C)'
                    : 'Within the warning threshold (≤32°C)',
              ),
              const SizedBox(height: 12),
              Text(
                _t(
                  'حاسبة الثلج المجروش لتبريد ماء الخلط',
                  'Crushed ice estimate for mixing water',
                ),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _fields([
                _numberField(
                  _iceTarget,
                  'حرارة الماء المستهدفة',
                  'Target water temperature',
                  unit: '°C',
                ),
              ]),
              const SizedBox(height: 8),
              Text(
                _iceNeeded.isFinite
                    ? _t(
                        'الثلج المطلوب تقريباً: ${_iceNeeded.toStringAsFixed(1)} kg (على أساس ماء عند 0°C وحرارة انصهار 334 kJ/kg).',
                        'Approximate ice required: ${_iceNeeded.toStringAsFixed(1)} kg (ice at 0°C; latent heat 334 kJ/kg).',
                      )
                    : _t(
                        'أدخل هدفاً أقل من حرارة الماء الحالية وكتلة ماء موجبة.',
                        'Enter a target below the current water temperature and a positive water mass.',
                      ),
                style: TextStyle(
                  color: _iceNeeded.isFinite ? LabColors.teal : LabColors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget get _hardenedTab {
    final measured = _measuredStrength;
    final target = _n(_designStrength);
    final valid = measured.isFinite && target.isFinite && target > 0;
    final pass = valid && _convertedStrength >= target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section(
                'مقاومة الانضغاط',
                'Compressive strength',
                'قوة الكسر ÷ مساحة التحميل · تحويل 7 أيام تقريبي',
                'Breaking load ÷ loaded area · approximate 7-day conversion',
                Icons.compress_rounded,
              ),
              const SizedBox(height: 12),
              _fields([
                _select<_SpecimenShape>(
                  value: _specimenShape,
                  ar: 'شكل النموذج',
                  en: 'Specimen shape',
                  items: [
                    _option(
                      _SpecimenShape.cube,
                      'مكعب 150×150 مم',
                      '150×150 mm cube',
                    ),
                    _option(
                      _SpecimenShape.cylinder,
                      'أسطوانة 150×300 مم',
                      '150×300 mm cylinder',
                    ),
                  ],
                  onChanged: (value) => setState(
                    () => _specimenShape = value ?? _SpecimenShape.cube,
                  ),
                ),
                _numberField(
                  _failureLoad,
                  'قوة الكسر',
                  'Failure load',
                  unit: 'kN',
                ),
                _select<_TestAge>(
                  value: _testAge,
                  ar: 'عمر الفحص',
                  en: 'Test age',
                  items: [
                    _option(_TestAge.sevenDays, '7 أيام', '7 days'),
                    _option(_TestAge.twentyEightDays, '28 يوماً', '28 days'),
                  ],
                  onChanged: (value) => setState(
                    () => _testAge = value ?? _TestAge.twentyEightDays,
                  ),
                ),
                _numberField(
                  _designStrength,
                  'المقاومة التصميمية',
                  'Design strength',
                  unit: 'MPa',
                ),
              ]),
              const SizedBox(height: 12),
              _result(
                arTitle: 'إجهاد الانضغاط',
                enTitle: 'Compressive stress',
                value: measured.isFinite ? measured.toStringAsFixed(2) : '—',
                unit: 'MPa',
                pass: valid && _convertedStrength >= target,
                arNote: _t(
                  'المقاس عند عمر الفحص؛ المساحة ${_loadedArea.toStringAsFixed(0)} mm²',
                  'Measured at test age; loaded area ${_loadedArea.toStringAsFixed(0)} mm²',
                ),
                enNote:
                    'Measured at test age; loaded area ${_loadedArea.toStringAsFixed(0)} mm²',
              ),
              const SizedBox(height: 8),
              Text(
                valid
                    ? _t(
                        'معامل التحويل إلى 28 يوماً: ${_testAge == _TestAge.sevenDays ? '1.43' : '1.00'} · المقاومة المحولة ${_convertedStrength.toStringAsFixed(2)} MPa — ${pass ? 'مطابقة للهدف المدخل' : 'أقل من الهدف المدخل'}.',
                        '28-day conversion factor: ${_testAge == _TestAge.sevenDays ? '1.43' : '1.00'} · converted strength ${_convertedStrength.toStringAsFixed(2)} MPa — ${pass ? 'meets entered target' : 'below entered target'}.',
                      )
                    : _t(
                        'أدخل حملاً ومقاومة تصميمية صالحة.',
                        'Enter a valid load and design strength.',
                      ),
                style: TextStyle(
                  color: pass ? LabColors.teal : LabColors.muted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t(
                  'تحويل عمر 7 أيام إلى 28 يوماً باستخدام نسبة تقريبية 0.70؛ استخدم بيانات المشروع/المختبر للفحص الرسمي.',
                  'The 7-to-28-day conversion assumes an approximate 0.70 ratio; use project/laboratory data for official acceptance.',
                ),
                style: TextStyle(color: LabColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section(
                'مطرقة شميدت غير الإتلافي',
                'Schmidt rebound hammer',
                'تقدير أولي فقط؛ يلزم منحنى معايرة خاص بالمطرقة والخرسانة',
                'Indicative estimate only; use a calibration curve for the hammer and concrete',
                Icons.gavel_rounded,
              ),
              const SizedBox(height: 12),
              _fields([
                _numberField(
                  _rebound,
                  'متوسط رقم الارتداد',
                  'Mean rebound number',
                  unit: 'R',
                ),
                _select<_HammerAngle>(
                  value: _hammerAngle,
                  ar: 'زاوية الفحص',
                  en: 'Test orientation',
                  items: [
                    _option(_HammerAngle.horizontal, 'أفقي', 'Horizontal'),
                    _option(
                      _HammerAngle.downward,
                      'عمودي للأسفل',
                      'Vertical downward',
                    ),
                    _option(
                      _HammerAngle.upward,
                      'عمودي للأعلى',
                      'Vertical upward',
                    ),
                  ],
                  onChanged: (value) => setState(
                    () => _hammerAngle = value ?? _HammerAngle.horizontal,
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              _result(
                arTitle: 'المقاومة التقديرية غير المعايرة',
                enTitle: 'Uncalibrated indicative strength',
                value: _schmidtEstimate.isFinite
                    ? _schmidtEstimate.toStringAsFixed(1)
                    : '—',
                unit: 'MPa',
                pass: _schmidtEstimate.isFinite,
                arNote: 'تقدير تعليمي فقط — لا يعتمد للقبول',
                enNote: 'Educational estimate only — not for acceptance',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget get _cementTab {
    final initial = _n(_initialSet);
    final finalTime = _n(_finalSet);
    final waterPercent = _n(_cementWater);
    final valid = [
      initial,
      finalTime,
      waterPercent,
    ].every((value) => value.isFinite);
    final pass =
        valid &&
        waterPercent > 0 &&
        initial >= 45 &&
        finalTime >= initial &&
        finalTime <= 600;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(
            'جهاز فيكات · القوام وزمن الشك',
            'Vicat apparatus · consistency and setting time',
            'IQS No. 5 · الشك الابتدائي ≥45 دقيقة والنهائي ≤10 ساعات',
            'IQS No. 5 · initial set ≥45 min; final set ≤10 hours',
            Icons.timer_rounded,
          ),
          const SizedBox(height: 12),
          _fields([
            _numberField(
              _cementWater,
              'ماء القوام القياسي',
              'Standard-consistency water',
              unit: '% من وزن الإسمنت',
            ),
            _numberField(
              _initialSet,
              'زمن الشك الابتدائي',
              'Initial setting time',
              unit: 'min',
            ),
            _numberField(
              _finalSet,
              'زمن الشك النهائي',
              'Final setting time',
              unit: 'min',
            ),
          ]),
          const SizedBox(height: 12),
          _result(
            arTitle: 'مطابقة أزمنة الشك',
            enTitle: 'Setting-time compliance',
            value: valid && initial.isFinite && finalTime.isFinite
                ? '${initial.toStringAsFixed(0)} / ${finalTime.toStringAsFixed(0)}'
                : '—',
            unit: 'min (ابتدائي / نهائي)',
            pass: pass,
            arNote: pass
                ? 'مطابق للحدود الزمنية المدخلة من IQS No. 5'
                : 'غير مطابق أو مدخلات غير صالحة',
            enNote: pass
                ? 'Within the IQS No. 5 time limits entered'
                : 'Non-compliant or invalid input',
          ),
          const SizedBox(height: 8),
          Text(
            _t(
              'ماء القوام القياسي: ${waterPercent.isFinite ? waterPercent.toStringAsFixed(1) : '—'}% من وزن الإسمنت (قراءة اختبارية؛ يعتمد حد القوام على إجراء المختبر).',
              'Standard-consistency water: ${waterPercent.isFinite ? waterPercent.toStringAsFixed(1) : '—'}% of cement mass (test reading; consistency limit depends on the laboratory procedure).',
            ),
            style: TextStyle(color: LabColors.muted),
          ),
        ],
      ),
    );
  }

  Widget get _brickTab {
    final strength = _brickStrength;
    final absorption = _brickAbsorption;
    final valid = strength.isFinite && absorption.isFinite;
    final efflorescencePass =
        _efflorescence == _Efflorescence.nil ||
        _efflorescence == _Efflorescence.slight;
    final className = !valid || !efflorescencePass
        ? _t('مرفوض', 'Rejected')
        : strength >= 18 && absorption <= 17
        ? _t('صنف أ', 'Class A')
        : strength >= 13 && absorption <= 21
        ? _t('صنف ب', 'Class B')
        : strength >= 9 && absorption <= 25
        ? _t('صنف ج', 'Class C')
        : _t('مرفوض', 'Rejected');
    final pass = className != _t('مرفوض', 'Rejected');
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(
            'مقاومة الطابوق والامتصاص والتزهر',
            'Brick strength, absorption, and efflorescence',
            'IQS No. 25 · الغمر 24 ساعة · الحدود المعروضة تصنيف استرشادي',
            'IQS No. 25 · 24-hour immersion · displayed class limits are indicative',
            Icons.view_module_rounded,
          ),
          const SizedBox(height: 12),
          _fields([
            _numberField(
              _brickLength,
              'طول سطح التحميل',
              'Loaded length',
              unit: 'mm',
            ),
            _numberField(
              _brickWidth,
              'عرض سطح التحميل',
              'Loaded width',
              unit: 'mm',
            ),
            _numberField(_brickLoad, 'قوة الكسر', 'Failure load', unit: 'kN'),
            _numberField(_brickDryMass, 'الوزن الجاف', 'Dry mass', unit: 'g'),
            _numberField(
              _brickWetMass,
              'الوزن بعد الغمر 24 ساعة',
              'Mass after 24 h immersion',
              unit: 'g',
            ),
            _select<_Efflorescence>(
              value: _efflorescence,
              ar: 'التزهر المرصود',
              en: 'Observed efflorescence',
              items: [
                _option(_Efflorescence.nil, 'لا يوجد', 'Nil'),
                _option(_Efflorescence.slight, 'طفيف', 'Slight'),
                _option(_Efflorescence.moderate, 'متوسط', 'Moderate'),
                _option(_Efflorescence.heavy, 'شديد', 'Heavy'),
              ],
              onChanged: (value) =>
                  setState(() => _efflorescence = value ?? _Efflorescence.nil),
            ),
          ]),
          const SizedBox(height: 12),
          _result(
            arTitle: 'مقاومة الانضغاط',
            enTitle: 'Compressive strength',
            value: strength.isFinite ? strength.toStringAsFixed(2) : '—',
            unit: 'MPa',
            pass: valid && strength >= 9,
          ),
          const SizedBox(height: 8),
          _result(
            arTitle: 'امتصاص الماء',
            enTitle: 'Water absorption',
            value: absorption.isFinite ? absorption.toStringAsFixed(2) : '—',
            unit: '%',
            pass: valid && absorption <= 25,
          ),
          const SizedBox(height: 8),
          Text(
            _t(
              'التصنيف التلقائي للطابوقة: $className',
              'Automatic brick classification: $className',
            ),
            style: TextStyle(
              color: pass ? LabColors.teal : LabColors.red,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _t(
              'التصنيف يستخدم عتبات فرز تعليمية مبدئية (أ: ≥18 MPa وامتصاص ≤17%؛ ب: ≥13 MPa و≤21%؛ ج: ≥9 MPa و≤25%)، ويرفض التزهر المتوسط/الشديد.',
              'Classification uses preliminary educational screening limits (A: ≥18 MPa and ≤17% absorption; B: ≥13 MPa and ≤21%; C: ≥9 MPa and ≤25%), and rejects moderate/heavy efflorescence.',
            ),
            style: TextStyle(color: LabColors.muted, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget get _sieveTab {
    final total = _sieveTotal;
    final passing = _passing;
    final valid =
        total.isFinite && total > 0 && passing.every((v) => v.isFinite);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section(
                'التحليل المنخلي للركام الناعم',
                'Fine aggregate sieve analysis',
                'IQS No. 45 · كتلة متبقية لكل منخل ووعاء تجميع',
                'IQS No. 45 · retained mass per sieve and pan',
                Icons.stacked_bar_chart_rounded,
              ),
              const SizedBox(height: 10),
              for (var index = 0; index < _sieveSizes.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 78,
                        child: Text(
                          '${_sieveSizes[index]} mm',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(color: LabColors.teal),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _sieveMass[index],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                          ],
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: _t('الوزن المتبقي', 'Retained mass'),
                            suffixText: 'g',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              _numberField(
                _panMass,
                'المار إلى الوعاء (اختياري)',
                'Pan mass (optional)',
                unit: 'g',
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 270,
                child: CustomPaint(
                  painter: _SieveChartPainter(
                    passing: passing,
                    sizes: _sieveSizes,
                    limits: _sieveLimits,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _t(
                  'الكتلة الكلية: ${total.isFinite ? total.toStringAsFixed(1) : '—'} g · معامل النعومة: ${_finenessModulus.isFinite ? _finenessModulus.toStringAsFixed(2) : '—'}',
                  'Total sample mass: ${total.isFinite ? total.toStringAsFixed(1) : '—'} g · Fineness modulus: ${_finenessModulus.isFinite ? _finenessModulus.toStringAsFixed(2) : '—'}',
                ),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (var index = 0; index < passing.length; index++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    _t(
                      '${_sieveSizes[index]} mm: المار ${passing[index].isFinite ? passing[index].toStringAsFixed(1) : '—'}% (حدود ${_sieveLimits[index].$1.toStringAsFixed(0)}–${_sieveLimits[index].$2.toStringAsFixed(0)}%)',
                      '${_sieveSizes[index]} mm: ${passing[index].isFinite ? passing[index].toStringAsFixed(1) : '—'}% passing (limits ${_sieveLimits[index].$1.toStringAsFixed(0)}–${_sieveLimits[index].$2.toStringAsFixed(0)}%)',
                    ),
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: LabColors.muted),
                  ),
                ),
              const SizedBox(height: 8),
              _result(
                arTitle: 'مطابقة التدرج الحبيبي المرجعي',
                enTitle: 'Reference grading check',
                value: valid
                    ? _t('مجموع المار', 'Within range')
                    : _t('مدخلات ناقصة', 'Incomplete'),
                unit: '',
                pass: valid && _sieveGradingPass,
                arNote: !valid
                    ? 'أدخل كتلًا موجبة أو صفراً لجميع المناخل'
                    : _sieveGradingPass
                    ? 'جميع نسب المار ضمن الحدود المرجعية المعروضة'
                    : 'نسبة مار واحدة أو أكثر خارج الحدود المرجعية',
                enNote: !valid
                    ? 'Enter valid non-negative mass for all sieves'
                    : _sieveGradingPass
                    ? 'All passing values are within displayed reference limits'
                    : 'One or more passing values are outside reference limits',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _exportReport() {
    final mixTemp = _mixTemperature;
    final ice = _iceNeeded;
    final slump = _slumpValue;
    final slumpRange = switch (_element) {
      0 => (25.0, 75.0),
      1 => (50.0, 100.0),
      2 => (75.0, 100.0),
      _ => (75.0, 150.0),
    };
    final slumpPass =
        slump.isFinite &&
        slump >= slumpRange.$1 &&
        slump <= slumpRange.$2 &&
        _slumpShape == _SlumpShape.trueSlump;
    final strength = _measuredStrength;
    final target = _n(_designStrength);
    final reportInputs = [
      _t(
        'فحص الهطول: ${_slump.text} mm · $_elementName · $_slumpShapeName',
        'Slump test: ${_slump.text} mm · $_elementName · $_slumpShapeName',
      ),
      _t(
        'درجات الحرارة (°C): إسمنت ${_cementTemp.text}، ماء ${_waterTemp.text}، ناعم ${_sandTemp.text}، خشن ${_gravelTemp.text}',
        'Temperatures (°C): cement ${_cementTemp.text}, water ${_waterTemp.text}, fine aggregate ${_sandTemp.text}, coarse aggregate ${_gravelTemp.text}',
      ),
      _t(
        'الأوزان (kg): إسمنت ${_cementMass.text}، ماء ${_waterMass.text}، ناعم ${_sandMass.text}، خشن ${_gravelMass.text}',
        'Masses (kg): cement ${_cementMass.text}, water ${_waterMass.text}, fine aggregate ${_sandMass.text}, coarse aggregate ${_gravelMass.text}',
      ),
      _t(
        'نموذج الخرسانة: $_specimenShapeName · الحمل ${_failureLoad.text} kN · العمر $_testAgeName · الهدف ${_designStrength.text} MPa',
        'Concrete specimen: $_specimenShapeName · load ${_failureLoad.text} kN · age $_testAgeName · target ${_designStrength.text} MPa',
      ),
      _t(
        'شميدت: R=${_rebound.text} · الاتجاه $_hammerAngleName',
        'Schmidt: R=${_rebound.text} · orientation $_hammerAngleName',
      ),
      _t(
        'فيكات: ماء ${_cementWater.text}% · ابتدائي ${_initialSet.text} min · نهائي ${_finalSet.text} min',
        'Vicat: water ${_cementWater.text}% · initial ${_initialSet.text} min · final ${_finalSet.text} min',
      ),
      _t(
        'الطابوق: ${_brickLength.text}×${_brickWidth.text} mm · ${_brickLoad.text} kN · جاف/مبلل ${_brickDryMass.text}/${_brickWetMass.text} g · التزهر $_efflorescenceName',
        'Brick: ${_brickLength.text}×${_brickWidth.text} mm · ${_brickLoad.text} kN · dry/wet ${_brickDryMass.text}/${_brickWetMass.text} g · efflorescence $_efflorescenceName',
      ),
      _t(
        'كتل المناخل (g) من 4.75 إلى 0.15 mm: ${_sieveMass.map((item) => item.text).join(', ')} · الوعاء ${_panMass.text}',
        'Sieve masses (g), 4.75 to 0.15 mm: ${_sieveMass.map((item) => item.text).join(', ')} · pan ${_panMass.text}',
      ),
    ];
    final reportSteps = [
      _t(
        'حرارة الخلطة = مجموع (الكتلة × الحرارة) ÷ مجموع الكتل؛ الثلج محسوب من اتزان حرارة الماء وحرارة الانصهار.',
        'Mix temperature = sum(mass × temperature) ÷ total mass; ice estimate uses water heat balance and latent heat of fusion.',
      ),
      _t(
        'مقاومة الانضغاط = الحمل (kN) × 1000 ÷ مساحة التحميل (mm²). تحويل 7 أيام يفترض 70% من مقاومة 28 يوماً.',
        'Compressive strength = load (kN) × 1000 ÷ loaded area (mm²). The 7-day conversion assumes 70% of 28-day strength.',
      ),
      _t(
        'امتصاص الطابوق = 100 × (الوزن المبلل − الجاف) ÷ الجاف؛ المار التراكمي = 100 × (1 − المتبقي التراكمي ÷ الكتلة الكلية).',
        'Brick absorption = 100 × (wet − dry mass) ÷ dry mass; cumulative passing = 100 × (1 − cumulative retained ÷ total sample mass).',
      ),
      _t(
        'تقدير شميدت إرشادي غير معاير؛ عتبات التدرج وتصنيف الطابوق ونطاق الهطول لا تغني عن نصوص المواصفة والمشروع.',
        'Schmidt estimate is uncalibrated; grading, brick classification, and slump screening limits do not replace the adopted standards and project specifications.',
      ),
    ];
    final reportResults = [
      _t(
        'الهطول: ${slump.isFinite ? '${slump.toStringAsFixed(0)} mm' : '—'} · ${slumpPass ? 'ضمن النطاق' : 'إعادة فحص/خارج النطاق'}',
        'Slump: ${slump.isFinite ? '${slump.toStringAsFixed(0)} mm' : '—'} · ${slumpPass ? 'within range' : 'repeat/out of range'}',
      ),
      _t(
        'حرارة الخلطة: ${mixTemp.isFinite ? '${mixTemp.toStringAsFixed(1)} °C' : '—'} · ${!mixTemp.isFinite
            ? 'بيانات غير صالحة'
            : mixTemp > 35
            ? 'رفض (>35°C)'
            : mixTemp > 32
            ? 'تنبيه (>32°C)'
            : 'ضمن الحد'} · الثلج: ${ice.isFinite ? '${ice.toStringAsFixed(1)} kg' : '—'}',
        'Mix temperature: ${mixTemp.isFinite ? '${mixTemp.toStringAsFixed(1)} °C' : '—'} · ${!mixTemp.isFinite
            ? 'invalid data'
            : mixTemp > 35
            ? 'reject (>35°C)'
            : mixTemp > 32
            ? 'warning (>32°C)'
            : 'within limit'} · ice: ${ice.isFinite ? '${ice.toStringAsFixed(1)} kg' : '—'}',
      ),
      _t(
        'الانضغاط: ${strength.isFinite ? '${strength.toStringAsFixed(2)} MPa' : '—'} · محول إلى 28 يوماً ${_convertedStrength.isFinite ? '${_convertedStrength.toStringAsFixed(2)} MPa' : '—'} · ${strength.isFinite && target.isFinite && _convertedStrength >= target ? 'مطابق للهدف المدخل' : 'دون الهدف/بيانات غير صالحة'}',
        'Compression: ${strength.isFinite ? '${strength.toStringAsFixed(2)} MPa' : '—'} · converted to 28 days ${_convertedStrength.isFinite ? '${_convertedStrength.toStringAsFixed(2)} MPa' : '—'} · ${strength.isFinite && target.isFinite && _convertedStrength >= target ? 'meets entered target' : 'below target/invalid data'}',
      ),
      _t(
        'شميدت: ${_schmidtEstimate.isFinite ? '${_schmidtEstimate.toStringAsFixed(1)} MPa (غير معاير)' : '—'}',
        'Schmidt: ${_schmidtEstimate.isFinite ? '${_schmidtEstimate.toStringAsFixed(1)} MPa (uncalibrated)' : '—'}',
      ),
      _t(
        'فيكات: ${_initialSet.text} / ${_finalSet.text} min · ${_n(_initialSet) >= 45 && _n(_finalSet) <= 600 && _n(_finalSet) >= _n(_initialSet) ? 'مطابق زمنياً' : 'غير مطابق/مدخلات غير صالحة'}',
        'Vicat: ${_initialSet.text} / ${_finalSet.text} min · ${_n(_initialSet) >= 45 && _n(_finalSet) <= 600 && _n(_finalSet) >= _n(_initialSet) ? 'time limits met' : 'non-compliant/invalid data'}',
      ),
      _t(
        'الطابوق: مقاومة ${_brickStrength.isFinite ? _brickStrength.toStringAsFixed(2) : '—'} MPa · امتصاص ${_brickAbsorption.isFinite ? _brickAbsorption.toStringAsFixed(2) : '—'}% · $_brickClass',
        'Brick: strength ${_brickStrength.isFinite ? _brickStrength.toStringAsFixed(2) : '—'} MPa · absorption ${_brickAbsorption.isFinite ? _brickAbsorption.toStringAsFixed(2) : '—'}% · $_brickClass',
      ),
      _t(
        'الركام: معامل نعومة ${_finenessModulus.isFinite ? _finenessModulus.toStringAsFixed(2) : '—'} · ${_sieveGradingPass ? 'مطابق للحدود المرجعية المعروضة' : 'خارج الحدود المرجعية/مدخلات غير صالحة'}',
        'Aggregate: fineness modulus ${_finenessModulus.isFinite ? _finenessModulus.toStringAsFixed(2) : '—'} · ${_sieveGradingPass ? 'within displayed reference limits' : 'outside reference limits/invalid data'}',
      ),
    ];
    return exportCalculationPdf(
      title: _t(
        'تقرير مختبر مواد البناء · المرحلة الأولى',
        'Construction Materials Laboratory Report · Stage 1',
      ),
      inputs: reportInputs,
      steps: reportSteps,
      results: reportResults,
      isArabic: context.isBeamArabic,
    );
  }

  String get _elementName => _t(
    const ['أسس', 'جدران', 'سقوف وعتبات', 'أعمدة'][_element],
    const ['Footings', 'Walls', 'Slabs and beams', 'Columns'][_element],
  );

  String get _slumpShapeName => switch (_slumpShape) {
    _SlumpShape.trueSlump => _t('حقيقي', 'True'),
    _SlumpShape.shear => _t('قصي', 'Shear'),
    _SlumpShape.collapse => _t('انهيار', 'Collapse'),
  };
  String get _specimenShapeName => _specimenShape == _SpecimenShape.cube
      ? _t('مكعب', 'Cube')
      : _t('أسطوانة', 'Cylinder');
  String get _testAgeName => _testAge == _TestAge.sevenDays
      ? _t('7 أيام', '7 days')
      : _t('28 يوماً', '28 days');
  String get _hammerAngleName => switch (_hammerAngle) {
    _HammerAngle.horizontal => _t('أفقي', 'Horizontal'),
    _HammerAngle.downward => _t('عمودي للأسفل', 'Vertical downward'),
    _HammerAngle.upward => _t('عمودي للأعلى', 'Vertical upward'),
  };
  String get _efflorescenceName => switch (_efflorescence) {
    _Efflorescence.nil => _t('لا يوجد', 'Nil'),
    _Efflorescence.slight => _t('طفيف', 'Slight'),
    _Efflorescence.moderate => _t('متوسط', 'Moderate'),
    _Efflorescence.heavy => _t('شديد', 'Heavy'),
  };
  String get _brickClass {
    final strength = _brickStrength;
    final absorption = _brickAbsorption;
    if (!strength.isFinite ||
        !absorption.isFinite ||
        _efflorescence == _Efflorescence.moderate ||
        _efflorescence == _Efflorescence.heavy) {
      return _t('مرفوض', 'Rejected');
    }
    if (strength >= 18 && absorption <= 17) return _t('صنف أ', 'Class A');
    if (strength >= 13 && absorption <= 21) return _t('صنف ب', 'Class B');
    if (strength >= 9 && absorption <= 25) return _t('صنف ج', 'Class C');
    return _t('مرفوض', 'Rejected');
  }
}

class _SlumpPainter extends CustomPainter {
  const _SlumpPainter({required this.slump, required this.shape});

  final double slump;
  final _SlumpShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final baseY = size.height - 36;
    const coneWidth = 110.0;
    const coneHeight = 155.0;
    final outlinePaint = Paint()
      ..color = LabColors.muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final concretePaint = Paint()
      ..color = LabColors.teal.withValues(alpha: .72)
      ..style = PaintingStyle.fill;
    final left = center - coneWidth / 2;
    final right = center + coneWidth / 2;
    final top = baseY - coneHeight;

    final dashedCone = Path()
      ..moveTo(left, baseY)
      ..lineTo(center - 27, top)
      ..moveTo(center + 27, top)
      ..lineTo(right, baseY)
      ..moveTo(left, baseY)
      ..lineTo(right, baseY);
    for (final metric in dashedCone.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 14) {
        canvas.drawPath(
          metric.extractPath(distance, distance + 7),
          outlinePaint,
        );
      }
    }

    final heightFactor = (1 - slump.clamp(0, 250) / 280)
        .clamp(.12, 1.0)
        .toDouble();
    final moundHeight = coneHeight * heightFactor;
    final moundTop = baseY - moundHeight;
    final concrete = Path();
    if (shape == _SlumpShape.collapse) {
      concrete
        ..moveTo(center - 92, baseY)
        ..quadraticBezierTo(center - 56, baseY - 38, center, baseY - 32)
        ..quadraticBezierTo(center + 62, baseY - 34, center + 94, baseY)
        ..close();
    } else if (shape == _SlumpShape.shear) {
      concrete
        ..moveTo(center - 60, baseY)
        ..lineTo(center - 38, moundTop + 18)
        ..lineTo(center + 22, moundTop + 32)
        ..lineTo(center + 61, baseY)
        ..close();
    } else {
      concrete
        ..moveTo(center - 57, baseY)
        ..lineTo(center - 29, moundTop + 13)
        ..quadraticBezierTo(center, moundTop - 1, center + 29, moundTop + 13)
        ..lineTo(center + 57, baseY)
        ..close();
    }
    canvas.drawPath(concrete, concretePaint);
    canvas.drawLine(
      Offset(center - 110, baseY),
      Offset(center + 110, baseY),
      outlinePaint,
    );
    final label = switch (shape) {
      _SlumpShape.trueSlump => 'TRUE SLUMP · ${slump.toStringAsFixed(0)} mm',
      _SlumpShape.shear => 'SHEAR SLUMP · repeat test',
      _SlumpShape.collapse => 'COLLAPSE · invalid result',
    };
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: shape == _SlumpShape.trueSlump
              ? LabColors.teal
              : LabColors.red,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    painter.paint(canvas, Offset((size.width - painter.width) / 2, 8));
  }

  @override
  bool shouldRepaint(covariant _SlumpPainter oldDelegate) =>
      slump != oldDelegate.slump || shape != oldDelegate.shape;
}

class _SieveChartPainter extends CustomPainter {
  const _SieveChartPainter({
    required this.passing,
    required this.sizes,
    required this.limits,
  });

  final List<double> passing;
  final List<double> sizes;
  final List<(double, double)> limits;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 43.0;
    const right = 10.0;
    const top = 18.0;
    const bottom = 40.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      math.max(left + 20, size.width - right),
      math.max(top + 20, size.height - bottom),
    );
    final grid = Paint()
      ..color = LabColors.border
      ..strokeWidth = 1;
    final axis = Paint()
      ..color = LabColors.muted
      ..strokeWidth = 1.3;
    for (var percent = 0; percent <= 100; percent += 20) {
      final y = plot.bottom - plot.height * percent / 100;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _drawLabel(canvas, '$percent%', Offset(0, y - 7), color: LabColors.muted);
    }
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
    final lower = <Offset>[];
    final upper = <Offset>[];
    final actual = <Offset>[];
    for (var index = 0; index < sizes.length; index++) {
      final x = _x(sizes[index], plot);
      lower.add(Offset(x, _y(limits[index].$1, plot)));
      upper.add(Offset(x, _y(limits[index].$2, plot)));
      if (index < passing.length && passing[index].isFinite) {
        actual.add(Offset(x, _y(passing[index], plot)));
      }
      _drawLabel(
        canvas,
        sizes[index] >= 1
            ? sizes[index].toStringAsFixed(1)
            : sizes[index].toStringAsFixed(2),
        Offset(x - 15, plot.bottom + 5),
        color: LabColors.muted,
      );
    }
    _drawLine(canvas, lower, LabColors.amber, dashed: true);
    _drawLine(canvas, upper, LabColors.amber, dashed: true);
    _drawLine(canvas, actual, LabColors.teal);
    final point = Paint()..color = LabColors.teal;
    for (final offset in actual) {
      canvas.drawCircle(offset, 3.5, point);
    }
    _drawLabel(
      canvas,
      'SIEVE SIZE (mm)  ·  IQS No. 45 limits / passing',
      Offset(plot.left + 5, size.height - 14),
      color: LabColors.muted,
    );
  }

  double _x(double sieve, Rect plot) {
    final maximum = math.log(sizes.first);
    final minimum = math.log(sizes.last);
    final fraction = (maximum - math.log(sieve)) / (maximum - minimum);
    return plot.left + plot.width * fraction;
  }

  double _y(double percent, Rect plot) =>
      plot.bottom - plot.height * percent / 100;

  void _drawLine(
    Canvas canvas,
    List<Offset> points,
    Color color, {
    bool dashed = false,
  }) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = dashed ? 1.5 : 2.5
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    if (!dashed) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 9) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
      }
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset, {
    required Color color,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _SieveChartPainter oldDelegate) =>
      !listEquals(passing, oldDelegate.passing) ||
      !listEquals(sizes, oldDelegate.sizes) ||
      !listEquals(limits, oldDelegate.limits);
}
