import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/navigation_history_controller.dart';

enum _ReportTab { brick, concrete, cement, aggregate }

class LabReportsScreen extends StatefulWidget {
  const LabReportsScreen({
    super.key,
    this.initialTabIndex = 1,
    this.onNavigation,
  });

  final int initialTabIndex;
  final NavigationStepCallback? onNavigation;
  @override
  State<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends State<LabReportsScreen> {
  final _cubeLoads = List.generate(
    3,
    (index) => TextEditingController(text: ['650', '670', '660'][index]),
  );
  final _cubeSize = TextEditingController(text: '150');
  final _target = TextEditingController(text: '25');
  final _sevenDayCubes = List.generate(
    3,
    (index) => TextEditingController(text: ['420', '435', '425'][index]),
  );
  final _brickDimensionSums = [
    TextEditingController(text: '576'),
    TextEditingController(text: '276'),
    TextEditingController(text: '180'),
  ];

  @override
  void initState() {
    super.initState();
    _tab = _ReportTab.values[widget.initialTabIndex.clamp(0, 3).toInt()];
  }

  final List<_BrickSample> _brickSamples = List.generate(
    5,
    (index) => _BrickSample(
      length: '24',
      width: '11.5',
      load: ['270', '275', '268', '280', '272'][index],
      dryMass: '2600',
      wetMass: ['2950', '2960', '2940', '2970', '2955'][index],
    ),
  );
  final _cementInitial = TextEditingController(text: '95');
  final _cementFinal = TextEditingController(text: '360');
  final _cementFineness = TextEditingController(text: '320');
  final _mixStrength = TextEditingController(text: '30');
  final _mixSlump = TextEditingController(text: '75');
  _ReportTab _tab = _ReportTab.concrete;
  String _aggregateType = '20 mm';
  final _sieveMass = List.generate(7, (_) => TextEditingController(text: '0'));
  static const _sieves = [10.0, 4.75, 2.36, 1.18, 0.6, 0.3, 0.15];
  static const _limits = [
    (100.0, 100.0),
    (90.0, 100.0),
    (60.0, 100.0),
    (30.0, 100.0),
    (15.0, 100.0),
    (5.0, 70.0),
    (0.0, 15.0),
  ];

  double _value(TextEditingController c) => double.tryParse(c.text) ?? 0;
  List<double> get _passing {
    final total = _sieveMass.fold<double>(0, (sum, c) => sum + _value(c));
    if (total <= 0) return List.filled(_sieves.length, 0);
    var retained = 0.0;
    return _sieveMass.map((c) {
      retained += _value(c);
      return (100 * (1 - retained / total)).clamp(0, 100).toDouble();
    }).toList();
  }

  List<double> get _strengths {
    final size = _value(_cubeSize);
    if (size <= 0) return List.filled(3, 0);
    return _cubeLoads.map((c) => _value(c) * 1000 / (size * size)).toList();
  }

  @override
  void dispose() {
    for (final c in [
      ..._cubeLoads,
      ..._sevenDayCubes,
      _cubeSize,
      _target,
      ..._brickDimensionSums,
      _cementInitial,
      _cementFinal,
      _cementFineness,
      _mixStrength,
      _mixSlump,
      ..._sieveMass,
    ]) {
      c.dispose();
    }
    for (final sample in _brickSamples) {
      sample.dispose();
    }
    super.dispose();
  }

  Future<void> _export() {
    final title = switch (_tab) {
      _ReportTab.brick => 'Brick laboratory report · IQS',
      _ReportTab.concrete => 'Concrete and aggregate laboratory report · IQS',
      _ReportTab.cement => 'Cement laboratory report · IQS',
      _ReportTab.aggregate => 'Aggregate gradation report · IQS',
    };
    final inputs = switch (_tab) {
      _ReportTab.brick => [
        for (var index = 0; index < _brickSamples.length; index++)
          'Specimen ${index + 1}: ${_brickSamples[index].length.text} × ${_brickSamples[index].width.text} cm, load ${_brickSamples[index].load.text} kN, dry/wet mass ${_brickSamples[index].dryMass.text}/${_brickSamples[index].wetMass.text} g',
      ],
      _ReportTab.concrete => [
        'Cube edge: ${_value(_cubeSize)} mm',
        'Target strength: ${_value(_target)} MPa',
        '7-day loads (kN): ${_sevenDayCubes.map((c) => c.text).join(', ')}',
        '28-day loads (kN): ${_cubeLoads.map((c) => c.text).join(', ')}',
      ],
      _ReportTab.cement => [
        'Initial setting time: ${_value(_cementInitial)} min',
        'Final setting time: ${_value(_cementFinal)} min',
        'Fineness: ${_value(_cementFineness)} m2/kg',
        'Mix strength/slump: ${_value(_mixStrength)} MPa / ${_value(_mixSlump)} mm',
      ],
      _ReportTab.aggregate => [
        'Aggregate nominal size: $_aggregateType',
        'Retained sieve masses (g): ${_sieveMass.map((c) => c.text).join(', ')}',
      ],
    };
    final steps = switch (_tab) {
      _ReportTab.brick => [
        'Compressive strength = failure load / loaded area',
        'Water absorption (%) = 100 × (wet mass - dry mass) / dry mass',
        'Acceptance limits: IQS brick class requirements',
      ],
      _ReportTab.concrete => [
        'fcu = breaking load (kN) × 1000 / loaded area (mm2)',
        'Mean compressive strength is compared with the specified target and IQS acceptance criteria.',
      ],
      _ReportTab.cement => [
        'Check setting times and fineness against applicable IQS requirements.',
        'Mix proportions are preliminary estimates based on entered strength and slump.',
      ],
      _ReportTab.aggregate => [
        'Cumulative passing = 100 × (1 - cumulative retained / total sample mass)',
        'Compare sieve passing with the displayed grading limits.',
      ],
    };
    final results = switch (_tab) {
      _ReportTab.brick => [
        for (var index = 0; index < _brickResults.length; index++)
          _brickResultReport(index),
      ],
      _ReportTab.concrete => [
        '7-day strengths (MPa): ${_cubeStrengths(_sevenDayCubes).map((value) => value.toStringAsFixed(2)).join(', ')}',
        '28-day strengths (MPa): ${_strengths.map((value) => value.toStringAsFixed(2)).join(', ')}',
        'Average 28-day strength: ${(_strengths.reduce((a, b) => a + b) / 3).toStringAsFixed(2)} MPa',
      ],
      _ReportTab.cement => [
        'Initial/final setting: ${_value(_cementInitial)} / ${_value(_cementFinal)} min',
        'Fineness: ${_value(_cementFineness)} m2/kg',
        'Estimated mix quantities: ${_mixQuantities.entries.map((entry) => '${entry.key} ${entry.value.toStringAsFixed(2)}').join(', ')}',
      ],
      _ReportTab.aggregate => [
        'Sieve passing (%): ${_passing.map((value) => value.toStringAsFixed(1)).join(', ')}',
        'Grading check: ${_sieveMass.fold<double>(0, (sum, c) => sum + _value(c)) > 0 ? 'calculated against IQS display limits' : 'no sample mass entered'}',
      ],
    };
    return exportCalculationPdf(
      title: title,
      inputs: inputs,
      steps: steps,
      results: results,
      isArabic: context.isBeamArabic,
    );
  }

  String _brickResultReport(int index) {
    final result = _brickResults[index];
    if (result == null) return 'Specimen ${index + 1}: invalid input';
    return 'Specimen ${index + 1}: ${result.compression.toStringAsFixed(2)} MPa, absorption ${result.absorption.toStringAsFixed(2)}%';
  }

  @override
  Widget build(BuildContext context) {
    final strengths = _strengths;
    final average = strengths.reduce((a, b) => a + b) / strengths.length;
    final cubePass = average >= _value(_target);
    final passing = _passing;
    final totalSieveMass = _sieveMass.fold<double>(
      0,
      (sum, c) => sum + _value(c),
    );
    final sievePass =
        totalSieveMass > 0 &&
        List.generate(
          passing.length,
          (i) => passing[i] >= _limits[i].$1 && passing[i] <= _limits[i].$2,
        ).every((v) => v);
    final sevenDayStrengths = _cubeStrengths(_sevenDayCubes);
    final sevenDayAverage =
        sevenDayStrengths.fold<double>(0, (sum, value) => sum + value) / 3;
    final brickDimensionsValid = _brickDimensionSums.every((controller) {
      final value = _value(controller);
      return value.isFinite && value > 0;
    });
    final brickDimensions = [
      for (final controller in _brickDimensionSums) _value(controller) / 24,
    ];
    final brickDimensionsPass =
        brickDimensionsValid &&
        (brickDimensions[0] - 24).abs() <= 24 * .03 &&
        (brickDimensions[1] - 11.5).abs() <= 11.5 * .03 &&
        (brickDimensions[2] - 7.5).abs() <= 7.5 * .04;
    final brickResults = _brickResults;
    final cementInitial = _value(_cementInitial);
    final cementFinal = _value(_cementFinal);
    final cementFineness = _value(_cementFineness);
    final cementValid =
        cementInitial.isFinite &&
        cementFinal.isFinite &&
        cementFineness.isFinite &&
        cementInitial >= 0 &&
        cementFinal >= cementInitial &&
        cementFineness > 0;
    final cementPass =
        cementValid &&
        cementInitial >= 45 &&
        cementFinal <= 600 &&
        cementFineness >= 250;
    final mix = _mixQuantities;
    return LabPage(
      eyebrow: context.beamText(
        'مختبر الفحوصات · IQS',
        'Materials testing · IQS',
      ),
      title: context.beamText(
        'مختبر الفحوصات المختبرية والمواصفة العراقية',
        'Materials Testing Laboratory · IQS',
      ),
      description: context.beamText(
        'فحوصات الطابوق والخرسانة والإسمنت والركام مع نتائج تفاعلية وفق متطلبات المواصفة القياسية العراقية ذات الصلة.',
        'Interactive brick, concrete, cement, and aggregate tests based on the applicable Iraqi Standard specifications.',
      ),
      icon: Icons.science_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: _export,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(
                context.isBeamArabic ? 'تصدير تقرير PDF' : 'Export PDF report',
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final tab in _ReportTab.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 7),
                    child: ChoiceChip(
                      label: Text(_tabTitle(tab)),
                      selected: _tab == tab,
                      onSelected: (_) {
                        if (_tab == tab) return;
                        widget.onNavigation?.call(
                          _tabTitleFor(tab, true),
                          _tabTitleFor(tab, false),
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
          const SizedBox(height: 10),
          if (_tab == _ReportTab.brick)
            _brickTab(
              brickDimensions,
              brickDimensionsValid,
              brickDimensionsPass,
              brickResults,
            )
          else if (_tab == _ReportTab.concrete)
            _concreteTab(
              sevenDayStrengths,
              sevenDayAverage,
              strengths,
              average,
              cubePass,
              mix,
            )
          else if (_tab == _ReportTab.cement)
            _cementTab(
              cementInitial,
              cementFinal,
              cementFineness,
              cementValid,
              cementPass,
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => setState(() {
                        const sample = [
                          '0',
                          '200',
                          '600',
                          '1000',
                          '1200',
                          '800',
                          '200',
                        ];
                        for (var i = 0; i < _sieveMass.length; i++) {
                          _sieveMass[i].text = sample[i];
                        }
                      }),
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(
                        context.beamText('تحميل مثال جامعي', 'Load sample'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _sieveCard(passing, sievePass, totalSieveMass),
              ],
            ),
        ],
      ),
    );
  }

  List<double> _cubeStrengths(List<TextEditingController> loads) {
    final size = _value(_cubeSize);
    if (size <= 0) return List.filled(loads.length, 0);
    return loads
        .map((controller) => _value(controller) * 1000 / (size * size))
        .toList();
  }

  List<_BrickResult?> get _brickResults =>
      _brickSamples.map(_brickResult).toList(growable: false);

  _BrickResult? _brickResult(_BrickSample sample) {
    final length = _value(sample.length);
    final width = _value(sample.width);
    final load = _value(sample.load);
    final dryMass = _value(sample.dryMass);
    final wetMass = _value(sample.wetMass);
    if (![
          length,
          width,
          load,
          dryMass,
          wetMass,
        ].every((value) => value.isFinite) ||
        length <= 0 ||
        width <= 0 ||
        load <= 0 ||
        dryMass <= 0 ||
        wetMass < dryMass) {
      return null;
    }
    return _BrickResult(
      compression: load * 1000 / (length * 10 * width * 10),
      absorption: 100 * (wetMass - dryMass) / dryMass,
    );
  }

  bool _brickClassPass(
    List<_BrickResult> results, {
    required double meanCompression,
    required double minimumCompression,
    required double meanAbsorption,
    required double maximumAbsorption,
  }) =>
      results.length == _brickSamples.length &&
      results.isNotEmpty &&
      results.fold<double>(0, (sum, item) => sum + item.compression) /
              results.length >=
          meanCompression &&
      results.map((item) => item.compression).reduce(math.min) >=
          minimumCompression &&
      results.fold<double>(0, (sum, item) => sum + item.absorption) /
              results.length <=
          meanAbsorption &&
      results.map((item) => item.absorption).reduce(math.max) <=
          maximumAbsorption;

  Map<String, double> get _mixQuantities {
    final strength = _value(_mixStrength);
    final slump = _value(_mixSlump);
    final aggregateAdjustment = switch (_aggregateType) {
      '10 mm' => 12.0,
      '40 mm' => -8.0,
      _ => 0.0,
    };
    final water = (185 + (slump - 75) * .25 + aggregateAdjustment)
        .clamp(120, 240)
        .toDouble();
    final waterCementRatio = (0.62 - (strength - 20) * .004)
        .clamp(.35, .62)
        .toDouble();
    final cement = water / waterCementRatio;
    final aggregateMass = math.max(0, 2400 - water - cement);
    final sand = aggregateMass * .42;
    final gravel = aggregateMass - sand;
    return {
      'water': water,
      'cement': cement,
      'sand': sand,
      'gravel': gravel,
      'wc': waterCementRatio,
      'sandRatio': sand / cement,
      'gravelRatio': gravel / cement,
      'sandVolume': sand / 1600,
      'gravelVolume': gravel / 1500,
      'cementVolume': cement / 1440,
      'waterVolume': water / 1000,
    };
  }

  String _tabTitle(_ReportTab tab) => switch ((tab, context.isBeamArabic)) {
    (_ReportTab.brick, true) => 'فحص الطابوق',
    (_ReportTab.concrete, true) => 'مختبر الخرسانة',
    (_ReportTab.cement, true) => 'فحص الإسمنت',
    (_ReportTab.aggregate, true) => 'فحص الركام',
    (_ReportTab.brick, false) => 'Brick testing',
    (_ReportTab.concrete, false) => 'Concrete testing',
    (_ReportTab.cement, false) => 'Cement testing',
    (_ReportTab.aggregate, false) => 'Aggregate testing',
  };

  String _tabTitleFor(_ReportTab tab, bool isArabic) =>
      switch ((tab, isArabic)) {
        (_ReportTab.brick, true) => 'فحص الطابوق',
        (_ReportTab.concrete, true) => 'مختبر الخرسانة',
        (_ReportTab.cement, true) => 'فحص الإسمنت',
        (_ReportTab.aggregate, true) => 'فحص الركام',
        (_ReportTab.brick, false) => 'Brick testing',
        (_ReportTab.concrete, false) => 'Concrete testing',
        (_ReportTab.cement, false) => 'Cement testing',
        (_ReportTab.aggregate, false) => 'Aggregate testing',
      };

  Widget _brickTab(
    List<double> dimensions,
    bool dimensionsValid,
    bool dimensionsPass,
    List<_BrickResult?> results,
  ) {
    final validResults = results.whereType<_BrickResult>().toList();
    final complete = validResults.length == _brickSamples.length;
    final meanCompression = complete
        ? validResults.fold<double>(0, (sum, item) => sum + item.compression) /
              validResults.length
        : 0.0;
    final weakestCompression = complete
        ? validResults.map((item) => item.compression).reduce(math.min)
        : 0.0;
    final meanAbsorption = complete
        ? validResults.fold<double>(0, (sum, item) => sum + item.absorption) /
              validResults.length
        : 0.0;
    final worstAbsorption = complete
        ? validResults.map((item) => item.absorption).reduce(math.max)
        : 0.0;
    final classA = _brickClassPass(
      validResults,
      meanCompression: 18,
      minimumCompression: 16,
      meanAbsorption: 17,
      maximumAbsorption: 22,
    );
    final classB = _brickClassPass(
      validResults,
      meanCompression: 13,
      minimumCompression: 11,
      meanAbsorption: 21,
      maximumAbsorption: 26,
    );
    final classC = _brickClassPass(
      validResults,
      meanCompression: 9,
      minimumCompression: 7,
      meanAbsorption: 25,
      maximumAbsorption: 28,
    );
    final classification = classA
        ? 'صنف أ'
        : classB
        ? 'صنف ب'
        : classC
        ? 'صنف ج'
        : 'غير مطابق للأصناف المدخلة';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LabSectionTitle(
                title: 'فحص أبعاد الطابوق الطيني',
                subtitle: 'IQS 24 & 25:1988 · مجموع 24 طابوقة',
                icon: Icons.straighten_rounded,
              ),
              const SizedBox(height: 8),
              Text(
                'أدخل مجموع القياسات لـ 24 طابوقة (cm). تُقارن المتوسطات بالأبعاد الاسمية: 24 × 11.5 × 7.5 cm.',
                style: TextStyle(color: LabColors.muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 9,
                runSpacing: 8,
                children: [
                  _field(
                    _brickDimensionSums[0],
                    'مجموع الأطوال L',
                    'cm',
                    key: 'brick-sum-length',
                  ),
                  _field(
                    _brickDimensionSums[1],
                    'مجموع العروض W',
                    'cm',
                    key: 'brick-sum-width',
                  ),
                  _field(
                    _brickDimensionSums[2],
                    'مجموع السماكات T',
                    'cm',
                    key: 'brick-sum-thickness',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < 3; i++)
                _metric(
                  ['متوسط الطول', 'متوسط العرض', 'متوسط السمك'][i],
                  dimensionsValid ? dimensions[i] : 0,
                  'cm',
                ),
              Text(
                !dimensionsValid
                    ? 'أدخل مجاميع أبعاد موجبة.'
                    : dimensionsPass
                    ? 'الأبعاد ضمن تفاوت الطول/العرض ±3% والسمك ±4%.'
                    : 'الأبعاد خارج حدود التفاوت المسموح بها.',
                style: TextStyle(
                  color: dimensionsPass ? LabColors.teal : LabColors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LabSectionTitle(
                title: 'مقاومة الانضغاط والامتصاص',
                subtitle: 'IQS 24 & 25:1988',
                icon: Icons.science_rounded,
              ),
              const SizedBox(height: 8),
              Text(
                'أدخل أبعاد سطح التحميل (cm)، حمل الكسر (kN)، والوزنين الجاف والرطب (g).',
                style: TextStyle(color: LabColors.muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 12,
                  headingRowHeight: 40,
                  dataRowMinHeight: 54,
                  dataRowMaxHeight: 62,
                  columns: const [
                    DataColumn(label: Text('عينة')),
                    DataColumn(label: Text('L (cm)')),
                    DataColumn(label: Text('W (cm)')),
                    DataColumn(label: Text('الحمل (kN)')),
                    DataColumn(label: Text('جاف (g)')),
                    DataColumn(label: Text('رطب (g)')),
                    DataColumn(label: Text('مقاومة (MPa)')),
                    DataColumn(label: Text('امتصاص (%)')),
                  ],
                  rows: [
                    for (var index = 0; index < _brickSamples.length; index++)
                      DataRow(
                        cells: [
                          DataCell(Text('${index + 1}')),
                          DataCell(
                            _brickField(
                              _brickSamples[index].length,
                              'brick-L-$index',
                            ),
                          ),
                          DataCell(
                            _brickField(
                              _brickSamples[index].width,
                              'brick-W-$index',
                            ),
                          ),
                          DataCell(
                            _brickField(
                              _brickSamples[index].load,
                              'brick-load-$index',
                            ),
                          ),
                          DataCell(
                            _brickField(
                              _brickSamples[index].dryMass,
                              'brick-dry-$index',
                            ),
                          ),
                          DataCell(
                            _brickField(
                              _brickSamples[index].wetMass,
                              'brick-wet-$index',
                            ),
                          ),
                          DataCell(
                            Text(
                              results[index] != null
                                  ? results[index]!.compression.toStringAsFixed(
                                      2,
                                    )
                                  : '—',
                            ),
                          ),
                          DataCell(
                            Text(
                              results[index] != null
                                  ? results[index]!.absorption.toStringAsFixed(
                                      2,
                                    )
                                  : '—',
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (!complete)
                Text(
                  'أدخل أبعاداً وأوزاناً صحيحة؛ يجب أن يكون الوزن الرطب ≥ الجاف.',
                  style: TextStyle(color: LabColors.red),
                )
              else ...[
                const SizedBox(height: 8),
                _metric('معدل مقاومة الانضغاط', meanCompression, 'MPa'),
                _metric('أقل مقاومة فردية', weakestCompression, 'MPa'),
                _metric('معدل الامتصاص', meanAbsorption, '%'),
                _metric('أعلى امتصاص فردي', worstAbsorption, '%'),
                const SizedBox(height: 8),
                Text(
                  'التصنيف: $classification',
                  style: TextStyle(
                    color: classification == 'غير مطابق للأصناف المدخلة'
                        ? LabColors.red
                        : LabColors.teal,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'تم فحص متوسط وأدنى مقاومة ومتوسط وأعلى امتصاص لكل عينة وفق حدود الأصناف المحددة.',
                  style: TextStyle(color: LabColors.muted, fontSize: 10),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _concreteTab(
    List<double> sevenDay,
    double sevenAverage,
    List<double> twentyEightDay,
    double twentyAverage,
    bool cubePass,
    Map<String, double> mix,
  ) {
    final validCube =
        _value(_cubeSize).isFinite &&
        _value(_target).isFinite &&
        _value(_cubeSize) > 0 &&
        _value(_target) > 0 &&
        [...sevenDay, ...twentyEightDay].every((value) => value.isFinite);
    final sevenPass = validCube && sevenAverage >= .65 * _value(_target);
    final mixInputValid =
        _value(_mixStrength) >= 15 &&
        _value(_mixStrength) <= 80 &&
        _value(_mixSlump) >= 0 &&
        _value(_mixSlump) <= 200;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LabSectionTitle(
                title: 'فحص مكعبات الخرسانة · م.ق.ع 5',
                subtitle: '3 specimens at 7 and 28 days',
                icon: Icons.square_foot_rounded,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _field(_cubeSize, 'طول ضلع المكعب', 'mm'),
                  _field(_target, 'المقاومة التصميمية f′c', 'MPa'),
                ],
              ),
              const SizedBox(height: 10),
              _cubeAgeRows('عمر 7 أيام', _sevenDayCubes, sevenDay),
              _metric('معدل مقاومة 7 أيام', sevenAverage, 'MPa'),
              Text(
                !validCube
                    ? 'أدخل أبعاداً ومقاومة تصميمية موجبة.'
                    : sevenPass
                    ? 'متوسط/قيم 7 أيام تحقق مؤشر 65% من f′c.'
                    : 'نتيجة 7 أيام أقل من مؤشر 65% من f′c (للاسترشاد).',
                style: TextStyle(
                  color: sevenPass ? LabColors.teal : LabColors.amber,
                ),
              ),
              const Divider(height: 24),
              _cubeAgeRows('عمر 28 يوماً', _cubeLoads, twentyEightDay),
              _metric('معدل مقاومة 28 يوماً', twentyAverage, 'MPa'),
              Text(
                cubePass
                    ? 'مطابق للمقاومة التصميمية المدخلة.'
                    : 'دون المقاومة التصميمية المدخلة.',
                style: TextStyle(
                  color: cubePass ? LabColors.teal : LabColors.red,
                ),
              ),
              Text(
                'الفحص مقارنة مباشرة بالهدف المدخل، ولا يحل محل قواعد القبول الإحصائية ومتطلبات أخذ العينات في النسخة المعتمدة من م.ق.ع 5.',
                style: TextStyle(color: LabColors.muted, fontSize: 10),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LabSectionTitle(
                title: 'حاسبة تصميم الخلطة الخرسانية',
                subtitle: 'Mix Design · تقدير أولي لكل 1 m³',
                icon: Icons.scale_rounded,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 9,
                runSpacing: 8,
                children: [
                  _field(_mixStrength, 'المقاومة المطلوبة f′c', 'MPa'),
                  _field(_mixSlump, 'قيمة الهطول Slump', 'mm'),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<String>(
                      initialValue: _aggregateType,
                      decoration: const InputDecoration(
                        labelText: 'المقاس الاسمي للركام',
                      ),
                      items: const [
                        DropdownMenuItem(value: '10 mm', child: Text('10 mm')),
                        DropdownMenuItem(value: '20 mm', child: Text('20 mm')),
                        DropdownMenuItem(value: '40 mm', child: Text('40 mm')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _aggregateType = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _metric('الماء', mix['water']!, 'kg/m³'),
                  _metric('السمنت', mix['cement']!, 'kg/m³'),
                  _metric('الرمل', mix['sand']!, 'kg/m³'),
                  _metric('الحصى', mix['gravel']!, 'kg/m³'),
                ],
              ),
              const SizedBox(height: 8),
              _metric('نسبة الماء/السمنت w/c', mix['wc']!, ''),
              if (!mixInputValid)
                Text(
                  'أدخل مقاومة بين 15 و80 MPa وهطولاً بين 0 و200 mm لإظهار نسب الخلطة.',
                  style: TextStyle(color: LabColors.red, fontSize: 11),
                )
              else ...[
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'وزنياً (سمنت:رمل:حصى) = 1 : ${mix['sandRatio']!.toStringAsFixed(2)} : ${mix['gravelRatio']!.toStringAsFixed(2)}  |  w/c = ${mix['wc']!.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: LabColors.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'حجمياً (سمنت:رمل:حصى) = 1 : ${(mix['sandVolume']! / mix['cementVolume']!).toStringAsFixed(2)} : ${(mix['gravelVolume']! / mix['cementVolume']!).toStringAsFixed(2)}',
                    style: TextStyle(color: LabColors.amber),
                  ),
                ),
              ],
              Text(
                'تقدير توضيحي أولي بمعاملات افتراضية للكثافة والركام، وليس تصميماً معتمداً لـ IQS/ACI. يجب إجراء خلطات تجريبية وتصحيح الرطوبة والامتصاص والتدرج قبل التنفيذ.',
                style: TextStyle(
                  color: LabColors.muted,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cubeAgeRows(
    String title,
    List<TextEditingController> controllers,
    List<double> strengths,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: TextStyle(color: LabColors.amber, fontWeight: FontWeight.w700),
      ),
      for (var index = 0; index < controllers.length; index++)
        Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Row(
            children: [
              Expanded(child: Text('المكعب ${index + 1}')),
              _field(controllers[index], 'قوة الكسر', 'kN'),
              const SizedBox(width: 8),
              LtrText('${strengths[index].toStringAsFixed(2)} MPa'),
            ],
          ),
        ),
    ],
  );

  Widget _cementTab(
    double initial,
    double finalTime,
    double fineness,
    bool valid,
    bool pass,
  ) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'فاحص الإسمنت البورتلاندي · م.ق.ع 5',
          subtitle: 'Vicat setting time & Blaine fineness',
          icon: Icons.timer_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          runSpacing: 8,
          children: [
            _field(_cementInitial, 'زمن التماسك الابتدائي', 'min'),
            _field(_cementFinal, 'زمن التماسك النهائي', 'min'),
            _field(_cementFineness, 'نعومة بلين', 'm²/kg'),
          ],
        ),
        const SizedBox(height: 10),
        _metric('الابتدائي', initial, 'min'),
        _metric('النهائي', finalTime, 'min'),
        _metric('بلين', fineness, 'm²/kg'),
        Text(
          !valid
              ? 'تحقق من زمن التماسك (النهائي بعد الابتدائي) والنعومة.'
              : pass
              ? 'مطابق للحدود التعليمية: ابتدائي ≥45 min، نهائي ≤600 min، بلين ≥250 m²/kg.'
              : 'غير مطابق لحد أو أكثر من الحدود التعليمية المعروضة.',
          style: TextStyle(
            color: valid && pass ? LabColors.teal : LabColors.red,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'حدود فحص إرشادية شائعة للإسمنت البورتلاندي. راجع نص م.ق.ع 5 ونوع الإسمنت وإصدار المواصفة المعتمد قبل إصدار شهادة مطابقة.',
          style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
        ),
      ],
    ),
  );

  Widget _brickField(TextEditingController controller, String key) => SizedBox(
    width: 84,
    child: TextField(
      key: ValueKey(key),
      controller: controller,
      onChanged: (_) => setState(() {}),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: InputDecoration(
        isDense: true,
        suffixIcon: clearFieldButton(controller, () => setState(() {})),
      ),
    ),
  );

  Widget _field(
    TextEditingController c,
    String label,
    String unit, {
    String? key,
  }) => SizedBox(
    width: 145,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        key: key == null ? null : ValueKey(key),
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

  Widget _sieveCard(
    List<double> passing,
    bool pass,
    double totalSieveMass,
  ) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'تحليل المناخل — IQS No. 45',
          subtitle: 'أدخل كتلة الركام المحتجزة على كل منخل',
          icon: Icons.stacked_bar_chart_rounded,
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _sieves.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(width: 64, child: LtrText('${_sieves[i]} mm')),
                Expanded(
                  child: TextField(
                    controller: _sieveMass[i],
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'المتبقي (g)',
                      isDense: true,
                      suffixIcon: clearFieldButton(
                        _sieveMass[i],
                        () => setState(() {}),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 86,
                  child: LtrText('${passing[i].toStringAsFixed(1)}%'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          height: 210,
          child: CustomPaint(
            painter: _GradationPainter(passing, _limits),
            size: Size.infinite,
          ),
        ),
        Text(
          totalSieveMass <= 0
              ? 'أدخل أوزان العينة لبدء المقارنة'
              : pass
              ? 'التدرج ضمن الحدود المعروضة'
              : 'التدرج خارج حد واحد أو أكثر من الحدود المعروضة',
          style: TextStyle(
            color: totalSieveMass > 0 && pass ? LabColors.teal : LabColors.red,
          ),
        ),
        Text(
          'مقارنة تعليمية؛ تحقّق من جدول المناخل المعتمد في نسخة المواصفة المحلية.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _metric(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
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

class _BrickSample {
  _BrickSample({
    required String length,
    required String width,
    required String load,
    required String dryMass,
    required String wetMass,
  }) : length = TextEditingController(text: length),
       width = TextEditingController(text: width),
       load = TextEditingController(text: load),
       dryMass = TextEditingController(text: dryMass),
       wetMass = TextEditingController(text: wetMass);

  final TextEditingController length;
  final TextEditingController width;
  final TextEditingController load;
  final TextEditingController dryMass;
  final TextEditingController wetMass;

  void dispose() {
    length.dispose();
    width.dispose();
    load.dispose();
    dryMass.dispose();
    wetMass.dispose();
  }
}

class _BrickResult {
  const _BrickResult({required this.compression, required this.absorption});

  final double compression;
  final double absorption;
}

class _GradationPainter extends CustomPainter {
  const _GradationPainter(this.values, this.limits);
  final List<double> values;
  final List<(double, double)> limits;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 24.0;
    final rect = Rect.fromLTWH(
      pad,
      pad,
      size.width - 2 * pad,
      size.height - 2 * pad,
    );
    final grid = Paint()
      ..color = LabColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = rect.top + rect.height * i / 4;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), grid);
    }
    final band = Path();
    for (var i = 0; i < limits.length; i++) {
      final x = rect.left + rect.width * i / (limits.length - 1);
      final y = rect.bottom - limits[i].$2 / 100 * rect.height;
      i == 0 ? band.moveTo(x, y) : band.lineTo(x, y);
    }
    for (var i = limits.length - 1; i >= 0; i--) {
      final x = rect.left + rect.width * i / (limits.length - 1);
      final y = rect.bottom - limits[i].$1 / 100 * rect.height;
      band.lineTo(x, y);
    }
    band.close();
    canvas.drawPath(
      band,
      Paint()..color = LabColors.teal.withValues(alpha: .10),
    );
    final curve = Path();
    for (var i = 0; i < values.length; i++) {
      final x = rect.left + rect.width * i / (values.length - 1);
      final y = rect.bottom - values[i] / 100 * rect.height;
      i == 0 ? curve.moveTo(x, y) : curve.lineTo(x, y);
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = LabColors.amber
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    for (var i = 0; i < values.length; i++) {
      final x = rect.left + rect.width * i / (values.length - 1);
      final y = rect.bottom - values[i] / 100 * rect.height;
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = LabColors.amber);
    }
    final label = TextPainter(
      text: TextSpan(
        text: 'Passing (%)',
        style: TextStyle(color: LabColors.muted, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(rect.left, 4));
  }

  @override
  bool shouldRepaint(covariant _GradationPainter oldDelegate) => true;
}
