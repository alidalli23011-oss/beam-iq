import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/surveying_calculations.dart';

class SurveyingGeomaticsScreen extends StatefulWidget {
  const SurveyingGeomaticsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<SurveyingGeomaticsScreen> createState() =>
      _SurveyingGeomaticsScreenState();
}

class _SurveyingGeomaticsScreenState extends State<SurveyingGeomaticsScreen> {
  final _benchmark = TextEditingController(text: '100.000');
  final _closingBenchmark = TextEditingController();
  final _allowableMisclosure = TextEditingController(text: '20');
  final List<_LevelInput> _levelInputs = [
    _LevelInput(station: 'BM1', chainage: '0', bs: '1.500', note: 'BM'),
    _LevelInput(station: 'TP1', chainage: '50', fs: '2.100', note: 'TP'),
    _LevelInput(station: 'TP1', chainage: '50', bs: '1.800', note: 'TP'),
    _LevelInput(station: 'P1', chainage: '100', isReading: '1.250'),
    _LevelInput(station: 'TP2', chainage: '150', fs: '2.000', note: 'TP'),
    _LevelInput(station: 'TP2', chainage: '150', bs: '1.600', note: 'TP'),
    _LevelInput(station: 'BM2', chainage: '200', fs: '1.300', note: 'BM'),
  ];
  LevelingMethod _levelingMethod = LevelingMethod.heightOfCollimation;
  bool _adjustMisclosure = false;

  final _spacingX = TextEditingController(text: '20');
  final _spacingY = TextEditingController(text: '20');
  final _formationLevel = TextEditingController(text: '99.50');
  final _spotLevels = List.generate(
    4,
    (index) => TextEditingController(
      text: ['100.20', '100.00', '99.80', '99.60'][index],
    ),
  );
  final List<_CrossSectionInput> _crossSections = [
    _CrossSectionInput('0', '20', '0', midCut: '22', midFill: '0'),
    _CrossSectionInput('50', '30', '0', midCut: '0', midFill: '15'),
    _CrossSectionInput('100', '0', '25', midCut: '0', midFill: '28'),
  ];
  bool _usePrismoidal = true;

  final _startEasting = TextEditingController(text: '500000');
  final _startNorthing = TextEditingController(text: '4000000');
  final List<_TraverseLegInput> _traverseLegs = [
    _TraverseLegInput('L1', '100', '0'),
    _TraverseLegInput('L2', '100', '90'),
    _TraverseLegInput('L3', '100', '180'),
    _TraverseLegInput('L4', '100', '270'),
  ];
  bool _useBearingInput = false;

  bool get _hasClosingBenchmark => _closingBenchmark.text.trim().isNotEmpty;
  String _t(String ar, String en) => context.beamText(ar, en);
  double? _parse(TextEditingController c) => double.tryParse(c.text.trim());
  double _number(TextEditingController c, [double fallback = 0]) =>
      _parse(c) ?? fallback;

  List<LevelingObservation> get _levelObservations => [
    for (final row in _levelInputs)
      LevelingObservation(
        station: row.station.text.trim().isEmpty
            ? 'P${_levelInputs.indexOf(row) + 1}'
            : row.station.text.trim(),
        chainage: _number(row.chainage, double.nan),
        backSight: _optional(row.bs),
        intermediateSight: _optional(row.isReading),
        foreSight: _optional(row.fs),
        note: row.note.text.trim(),
      ),
  ];

  double? _optional(TextEditingController c) =>
      c.text.trim().isEmpty ? null : _parse(c);

  LevelingResult? get _levelResult {
    try {
      final benchmark = _parse(_benchmark);
      if (benchmark == null) return null;
      final closing = _hasClosingBenchmark ? _parse(_closingBenchmark) : null;
      if (_hasClosingBenchmark && closing == null) return null;
      return calculateLeveling(
        benchmarkLevel: benchmark,
        observations: _levelObservations,
        method: _levelingMethod,
        closingBenchmarkLevel: closing,
        allowableMisclosureMm: _number(_allowableMisclosure, double.nan),
        adjustMisclosure: _adjustMisclosure,
      );
    } on ArgumentError {
      return null;
    } on StateError {
      return null;
    }
  }

  GridEarthworkResult? get _gridResult {
    try {
      final formation = _parse(_formationLevel);
      final levels = _spotLevels.map(_parse).toList();
      if (formation == null || levels.any((value) => value == null)) {
        return null;
      }
      return calculateGridEarthwork(
        spacingX: _number(_spacingX, double.nan),
        spacingY: _number(_spacingY, double.nan),
        formationLevel: formation,
        spotLevels: levels.cast<double>(),
      );
    } on ArgumentError {
      return null;
    }
  }

  EarthworkVolumeResult? get _crossSectionResult {
    try {
      return calculateCrossSectionVolumes(
        sections: [
          for (final section in _crossSections)
            CrossSection(
              chainage: _number(section.chainage, double.nan),
              cutArea: _number(section.cutArea, double.nan),
              fillArea: _number(section.fillArea, double.nan),
              midCutArea: _usePrismoidal
                  ? _number(section.midCut, double.nan)
                  : null,
              midFillArea: _usePrismoidal
                  ? _number(section.midFill, double.nan)
                  : null,
            ),
        ],
        prismoidal: _usePrismoidal,
      );
    } on ArgumentError {
      return null;
    }
  }

  TraverseResult? get _traverseResult {
    try {
      return calculateTraverse(
        legs: [
          for (final leg in _traverseLegs)
            TraverseLeg(
              name: leg.name.text,
              length: _number(leg.length, double.nan),
              azimuthDegrees: parseSurveyDirection(
                leg.azimuth.text,
                bearing: _useBearingInput,
              ),
            ),
        ],
        startEasting: _number(_startEasting, double.nan),
        startNorthing: _number(_startNorthing, double.nan),
      );
    } on ArgumentError {
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _benchmark,
      _closingBenchmark,
      _allowableMisclosure,
      _spacingX,
      _spacingY,
      _formationLevel,
      ..._spotLevels,
      _startEasting,
      _startNorthing,
    ]) {
      controller.dispose();
    }
    for (final input in _levelInputs) {
      input.dispose();
    }
    for (final input in _crossSections) {
      input.dispose();
    }
    for (final input in _traverseLegs) {
      input.dispose();
    }
    super.dispose();
  }

  Future<void> _export({
    required String titleAr,
    required String titleEn,
    required List<String> inputs,
    required List<String> steps,
    required List<String> results,
  }) => exportCalculationPdf(
    title: _t(titleAr, titleEn),
    inputs: inputs,
    steps: steps,
    results: results,
    isArabic: context.isBeamArabic,
  );

  Future<void> _exportLeveling() {
    final result = _levelResult;
    return _export(
      titleAr: 'تقرير التسوية والمناسيب',
      titleEn: 'Leveling and Reduced Levels Report',
      inputs: [
        _t(
          'منسوب BM الابتدائي = ${_benchmark.text} m',
          'Initial benchmark RL = ${_benchmark.text} m',
        ),
        _t(
          'طريقة الحساب = ${_levelingMethod.name}',
          'Calculation method = ${_levelingMethod.name}',
        ),
        for (final row in _levelObservations)
          _t(
            '${row.station}؛ CH ${row.chainage} m؛ BS ${row.backSight ?? '-'}؛ IS ${row.intermediateSight ?? '-'}؛ FS ${row.foreSight ?? '-'}؛ ${row.note}',
            '${row.station}; CH ${row.chainage} m; BS ${row.backSight ?? '-'}; IS ${row.intermediateSight ?? '-'}; FS ${row.foreSight ?? '-'}; ${row.note}',
          ),
        if (_hasClosingBenchmark)
          'Closing benchmark RL = ${_closingBenchmark.text} m',
      ],
      steps: [
        _t(
          'طريقة HPC: HI = RL + BS، ثم RL = HI - IS أو FS.',
          'HPC method: HI = RL + BS, then RL = HI - IS or FS.',
        ),
        _t(
          'طريقة الارتفاع والانخفاض: تقارن مناسيب النقاط المتتالية وتحسب فروق Rise وFall.',
          'Rise and fall method compares successive point levels and sums rises and falls.',
        ),
        _t(
          'التدقيق: ΣBS - ΣFS = ΣRise - ΣFall = RL الأخير - RL الأول.',
          'Arithmetic check: ΣBS - ΣFS = ΣRise - ΣFall = Last RL - First RL.',
        ),
        _t(
          'توزيع خطأ الإغلاق المسموح خطياً على طول المسار بحسب Chainage.',
          'Allowable closure error is distributed linearly with chainage.',
        ),
      ],
      results: result == null
          ? [
              _t(
                'مدخلات غير مكتملة أو غير صالحة.',
                'Inputs are incomplete or invalid.',
              ),
            ]
          : [
              'ΣBS = ${result.sumBackSight.toStringAsFixed(3)} m; ΣFS = ${result.sumForeSight.toStringAsFixed(3)} m',
              'ΣRise = ${result.sumRise.toStringAsFixed(3)} m; ΣFall = ${result.sumFall.toStringAsFixed(3)} m',
              'Misclosure = ${result.closureError.toStringAsFixed(4)} m; Allowable = ${_number(_allowableMisclosure).toStringAsFixed(1)} mm; ${result.closureWithinTolerance ? 'PASS' : 'FAIL'}',
              for (final row in result.rows)
                '${row.station}; CH ${row.chainage.toStringAsFixed(2)} m; RL ${row.reducedLevel.toStringAsFixed(4)} m; Adjusted RL ${row.adjustedReducedLevel.toStringAsFixed(4)} m; Rise ${row.rise.toStringAsFixed(4)}; Fall ${row.fall.toStringAsFixed(4)}',
            ],
    );
  }

  Future<void> _exportEarthwork() {
    final grid = _gridResult;
    final cross = _crossSectionResult;
    return _export(
      titleAr: 'تقرير كميات الحفر والردم',
      titleEn: 'Cut and Fill Earthwork Quantity Report',
      inputs: [
        'Grid: ${_spacingX.text} m x ${_spacingY.text} m; formation RL = ${_formationLevel.text} m',
        'Spot levels: ${_spotLevels.map((c) => c.text).join(', ')} m',
        'Cross-sections: ${_crossSections.map((s) => 'CH ${s.chainage.text}: cut ${s.cutArea.text} m2, fill ${s.fillArea.text} m2').join('; ')}',
        'Volume rule = ${_usePrismoidal ? 'Prismoidal' : 'Trapezoidal'}',
      ],
      steps: [
        _t(
          'الشبكية: الحجم = متوسط عمق الحفر/الردم عند الأركان × مساحة الخلية.',
          'Grid: volume = average corner cut/fill depth x cell area.',
        ),
        _t(
          'شبه المنحرف: V = L(A1 + A2)/2.',
          'Trapezoidal rule: V = L(A1 + A2)/2.',
        ),
        _t(
          'سمبسون المنشوري: V = L(A1 + 4Am + A2)/6.',
          'Prismoidal rule: V = L(A1 + 4Am + A2)/6.',
        ),
      ],
      results: [
        if (grid != null)
          'Grid: cut = ${grid.cutVolume.toStringAsFixed(3)} m3; fill = ${grid.fillVolume.toStringAsFixed(3)} m3; net = ${grid.netVolume.toStringAsFixed(3)} m3',
        if (cross != null)
          'Cross sections: cut = ${cross.cutVolume.toStringAsFixed(3)} m3; fill = ${cross.fillVolume.toStringAsFixed(3)} m3; net = ${cross.netVolume.toStringAsFixed(3)} m3',
        if (grid == null && cross == null)
          _t(
            'مدخلات غير مكتملة أو غير صالحة.',
            'Inputs are incomplete or invalid.',
          ),
      ],
    );
  }

  Future<void> _exportTraverse() {
    final result = _traverseResult;
    return _export(
      titleAr: 'تقرير المضلع والإحداثيات والمساحة',
      titleEn: 'Traverse Coordinates and Area Report',
      inputs: [
        'Starting coordinate: E=${_startEasting.text} m, N=${_startNorthing.text} m',
        for (final leg in _traverseLegs)
          '${leg.name.text}: L=${leg.length.text} m; ${_useBearingInput ? 'bearing' : 'azimuth'}=${leg.azimuth.text}',
      ],
      steps: [
        _t(
          'ΔE = L sin(Az)، ΔN = L cos(Az)، والسمت يقاس مع عقارب الساعة من الشمال. تحوّل اتجاهات الأرباع مثل N30E إلى سمت.',
          'ΔE = L sin(Az), ΔN = L cos(Az), azimuth clockwise from north; quadrant bearings such as N30E are converted to azimuth.',
        ),
        _t(
          'تصحيح بوديتش: cE = -ΣΔE × Li/ΣL، وcN = -ΣΔN × Li/ΣL.',
          'Bowditch: cE = -ΣΔE x Li/ΣL, cN = -ΣΔN x Li/ΣL.',
        ),
        _t(
          'تحسب المساحة بطريقة الإحداثيات (Shoelace) بعد تصحيح الإغلاق.',
          'Area is calculated by the coordinate (shoelace) method after Bowditch adjustment.',
        ),
      ],
      results: result == null
          ? [
              _t(
                'أدخل ثلاثة أضلاع صالحة على الأقل.',
                'Enter at least three valid traverse legs.',
              ),
            ]
          : [
              'ΣL = ${result.totalLength.toStringAsFixed(3)} m',
              'ΣΔE = ${result.departureError.toStringAsFixed(4)} m; ΣΔN = ${result.latitudeError.toStringAsFixed(4)} m',
              'Linear misclosure = ${result.linearMisclosure.toStringAsFixed(4)} m; relative precision = 1:${result.relativePrecision.isFinite ? result.relativePrecision.toStringAsFixed(0) : '∞'}',
              'Bowditch-adjusted area = ${result.area.toStringAsFixed(3)} m2',
              for (final point in result.points)
                '${point.name}: E=${point.easting.toStringAsFixed(3)} m, N=${point.northing.toStringAsFixed(3)} m',
            ],
    );
  }

  void _loadLevelingSample() {
    setState(() {
      for (final row in _levelInputs) {
        row.dispose();
      }
      _levelInputs.clear();
      _benchmark.text = '100.000';
      _closingBenchmark.clear();
      _levelInputs.addAll([
        _LevelInput(station: 'BM1', chainage: '0', bs: '1.500', note: 'BM'),
        _LevelInput(station: 'TP1', chainage: '50', fs: '2.100', note: 'TP'),
        _LevelInput(station: 'TP1', chainage: '50', bs: '1.800', note: 'TP'),
        _LevelInput(station: 'P1', chainage: '100', isReading: '1.250'),
        _LevelInput(station: 'TP2', chainage: '150', fs: '2.000', note: 'TP'),
        _LevelInput(station: 'TP2', chainage: '150', bs: '1.600', note: 'TP'),
        _LevelInput(station: 'BM2', chainage: '200', fs: '1.300', note: 'BM'),
      ]);
    });
  }

  void _loadEarthworkSample() {
    setState(() {
      for (final section in _crossSections) {
        section.dispose();
      }
      _crossSections.clear();
      _spacingX.text = '20';
      _spacingY.text = '20';
      _formationLevel.text = '99.50';
      for (var index = 0; index < 4; index++) {
        _spotLevels[index].text = ['100.20', '100.00', '99.80', '99.60'][index];
      }
      _crossSections.addAll([
        _CrossSectionInput('0', '20', '0', midCut: '22', midFill: '0'),
        _CrossSectionInput('50', '30', '0', midCut: '0', midFill: '15'),
        _CrossSectionInput('100', '0', '25', midCut: '0', midFill: '28'),
      ]);
    });
  }

  void _loadTraverseSample() {
    setState(() {
      for (final leg in _traverseLegs) {
        leg.dispose();
      }
      _traverseLegs.clear();
      _startEasting.text = '500000';
      _startNorthing.text = '4000000';
      _traverseLegs.addAll([
        _TraverseLegInput('L1', '100', '0'),
        _TraverseLegInput('L2', '100', '90'),
        _TraverseLegInput('L3', '100', '180'),
        _TraverseLegInput('L4', '100', '270'),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: _t('التسوية والمناسيب', 'Leveling')),
            Tab(text: _t('الحفر والردم', 'Earthwork')),
            Tab(text: _t('المضلعات والإحداثيات', 'Traverse & Area')),
          ],
        ),
        SizedBox(
          height: 1280,
          child: TabBarView(
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: [_levelingTab(), _earthworkTab(), _traverseTab()],
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return DefaultTabController(length: 3, child: content);
    }

    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (context) => LabPage(
          eyebrow: _t('المرحلة الثانية', 'STAGE 2'),
          title: _t(
            'مختبر المساحة الهندسية (Surveying & Geomatics Lab)',
            'Surveying & Geomatics Lab',
          ),
          description: _t(
            'احسب المناسيب والإحداثيات وكميات الحفر.',
            'Calculate elevations, coordinates, and earthwork quantities.',
          ),
          icon: Icons.map_rounded,
          child: content,
        ),
      ),
    );
  }

  Widget _levelingTab() {
    final result = _levelResult;
    final arithmeticError = result == null
        ? double.infinity
        : (result.sumBackSight -
                  result.sumForeSight -
                  (result.rows.last.reducedLevel - _number(_benchmark)))
              .abs();
    return _tabScroll([
      _card(
        _t('بيانات التسوية الميدانية', 'Leveling field observations'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _field(
                  _benchmark,
                  _t('منسوب الروبير المرجعي RL', 'Benchmark RL'),
                  'm',
                ),
                _field(
                  _closingBenchmark,
                  _t(
                    'منسوب الروبير الختامي (اختياري)',
                    'Closing benchmark RL (optional)',
                  ),
                  'm',
                ),
                _field(
                  _allowableMisclosure,
                  _t('خطأ الإغلاق المسموح', 'Allowable misclosure'),
                  'mm',
                ),
                SegmentedButton<LevelingMethod>(
                  segments: [
                    ButtonSegment(
                      value: LevelingMethod.riseAndFall,
                      label: Text(_t('الارتفاع والانخفاض', 'Rise & Fall')),
                    ),
                    ButtonSegment(
                      value: LevelingMethod.heightOfCollimation,
                      label: Text(_t('منسوب سطح الميزان HPC', 'HPC')),
                    ),
                  ],
                  selected: {_levelingMethod},
                  onSelectionChanged: (value) =>
                      setState(() => _levelingMethod = value.first),
                ),
                FilterChip(
                  label: Text(_t('توزيع خطأ الإغلاق', 'Adjust misclosure')),
                  selected: _adjustMisclosure,
                  onSelected: (value) =>
                      setState(() => _adjustMisclosure = value),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _t(
                'لكل صف قراءة واحدة فقط. في نقطة التحويل TP سجّل FS ثم أضف صفاً تالياً لقراءة BS على النقطة نفسها.',
                'Enter one reading per row. At a turning point (TP), record FS then add a row for the BS on the same point.',
              ),
              style: TextStyle(color: LabColors.muted, fontSize: 11),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: DataTable(
                columnSpacing: 10,
                columns: [
                  DataColumn(label: Text(_t('المحطة', 'Station'))),
                  const DataColumn(label: Text('BS (m)')),
                  const DataColumn(label: Text('IS (m)')),
                  const DataColumn(label: Text('FS (m)')),
                  DataColumn(label: Text(_t('المسافة CH (m)', 'Chainage (m)'))),
                  DataColumn(label: Text(_t('ملاحظة', 'Note'))),
                  const DataColumn(label: Text('RL (m)')),
                  const DataColumn(label: Text('HI (m)')),
                  if (_levelingMethod == LevelingMethod.riseAndFall) ...[
                    DataColumn(label: Text(_t('ارتفاع (m)', 'Rise (m)'))),
                    DataColumn(label: Text(_t('انخفاض (m)', 'Fall (m)'))),
                  ],
                  DataColumn(label: Text(_t('حذف', 'Delete'))),
                ],
                rows: [
                  for (var index = 0; index < _levelInputs.length; index++)
                    DataRow(
                      cells: [
                        DataCell(
                          _smallField(
                            _levelInputs[index].station,
                            'S$index',
                            width: 75,
                          ),
                        ),
                        DataCell(
                          _smallField(_levelInputs[index].bs, 'BS$index'),
                        ),
                        DataCell(
                          _smallField(
                            _levelInputs[index].isReading,
                            'IS$index',
                          ),
                        ),
                        DataCell(
                          _smallField(_levelInputs[index].fs, 'FS$index'),
                        ),
                        DataCell(
                          _smallField(_levelInputs[index].chainage, 'CH$index'),
                        ),
                        DataCell(
                          _smallField(
                            _levelInputs[index].note,
                            'N$index',
                            width: 75,
                          ),
                        ),
                        DataCell(
                          Text(
                            result != null && index < result.rows.length
                                ? result.rows[index].reducedLevel
                                      .toStringAsFixed(3)
                                : '—',
                          ),
                        ),
                        DataCell(
                          Text(
                            result != null && index < result.rows.length
                                ? result.rows[index].heightOfCollimation
                                          ?.toStringAsFixed(3) ??
                                      '—'
                                : '—',
                          ),
                        ),
                        if (_levelingMethod == LevelingMethod.riseAndFall) ...[
                          DataCell(
                            Text(
                              result != null && index < result.rows.length
                                  ? result.rows[index].rise.toStringAsFixed(3)
                                  : '—',
                            ),
                          ),
                          DataCell(
                            Text(
                              result != null && index < result.rows.length
                                  ? result.rows[index].fall.toStringAsFixed(3)
                                  : '—',
                            ),
                          ),
                        ],
                        DataCell(
                          IconButton(
                            tooltip: _t('حذف المحطة', 'Delete station'),
                            onPressed: _levelInputs.length <= 1
                                ? null
                                : () => setState(
                                    () =>
                                        _levelInputs.removeAt(index).dispose(),
                                  ),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _levelInputs.add(_LevelInput())),
                  icon: const Icon(Icons.add),
                  label: Text(_t('إضافة محطة', 'Add station')),
                ),
                OutlinedButton.icon(
                  onPressed: _loadLevelingSample,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(_t('تحميل مثال جامعي', 'Load sample')),
                ),
                FilledButton.icon(
                  onPressed: _exportLeveling,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(_t('تصدير تقرير PDF', 'Export PDF report')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (result == null)
              _warning(
                _t(
                  'تأكد من صحة القراءات، ترتيب Chainage، ووجود قراءة BS قبل IS/FS.',
                  'Check readings, chainage order, and ensure a BS precedes IS/FS readings.',
                ),
              )
            else ...[
              _levelCheck(result, arithmeticError),
              if (_adjustMisclosure && !_hasClosingBenchmark)
                _warning(
                  _t(
                    'أدخل منسوب الروبير الختامي لتوزيع خطأ الإغلاق.',
                    'Enter a closing benchmark RL to distribute the closure error.',
                  ),
                ),
              const SizedBox(height: 8),
              _resultRow(
                'ΣBS - ΣFS',
                '${(result.sumBackSight - result.sumForeSight).toStringAsFixed(4)} m',
              ),
              _resultRow(
                'ΣRise - ΣFall',
                '${(result.sumRise - result.sumFall).toStringAsFixed(4)} m',
              ),
              _resultRow(
                'Last RL - First RL',
                '${(result.rows.last.reducedLevel - _number(_benchmark)).toStringAsFixed(4)} m',
              ),
              if (_hasClosingBenchmark)
                _resultRow(
                  'Misclosure',
                  '${result.closureError.toStringAsFixed(4)} m · ${result.closureWithinTolerance ? _t('ضمن السماحية', 'Within tolerance') : _t('يتجاوز السماحية', 'Exceeds tolerance')}',
                ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card(
        _t('المقطع الطولي للمناسيب', 'Longitudinal ground profile'),
        SizedBox(
          height: 240,
          child: CustomPaint(
            key: const ValueKey('survey-level-profile'),
            painter: _LevelProfilePainter(rows: result?.rows ?? const []),
            child: const SizedBox.expand(),
          ),
        ),
      ),
      const SizedBox(height: 8),
      _disclaimer(),
    ]);
  }

  Widget _levelCheck(LevelingResult result, double arithmeticError) {
    final arithmeticPass = arithmeticError <= 1e-6;
    final closurePass = result.closureWithinTolerance;
    final color = arithmeticPass && closurePass
        ? LabColors.teal
        : LabColors.red;
    return Container(
      key: const ValueKey('leveling-arithmetic-check'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${arithmeticPass ? '✓' : '⚠'} ${_t('التدقيق الحسابي', 'Arithmetic check')}: ${arithmeticPass ? _t('مطابق', 'Balanced') : _t('يوجد خطأ', 'Mismatch')} · ${_t('الإغلاق', 'Closure')}: ${closurePass ? _t('مطابق', 'Within tolerance') : _t('غير مطابق', 'Out of tolerance')}',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _earthworkTab() {
    final grid = _gridResult;
    final cross = _crossSectionResult;
    return _tabScroll([
      _card(
        _t('طريقة الشبكية · خلية مربعة/مستطيلة', 'Spot levels grid method'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _field(_spacingX, _t('تباعد الشبكة X', 'Grid spacing X'), 'm'),
                _field(_spacingY, _t('تباعد الشبكة Y', 'Grid spacing Y'), 'm'),
                _field(
                  _formationLevel,
                  _t('منسوب التسوية التصميمي', 'Formation level'),
                  'm',
                ),
                for (var i = 0; i < 4; i++)
                  _field(
                    _spotLevels[i],
                    '${_t('منسوب الركن', 'Corner RL')} ${i + 1}',
                    'm',
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (grid == null)
              _warning(
                _t(
                  'أدخل أبعاد خلية موجبة وأربعة مناسيب صالحة.',
                  'Enter positive cell dimensions and four valid spot levels.',
                ),
              )
            else ...[
              _resultRow(
                _t('مساحة الخلية', 'Cell area'),
                '${(_number(_spacingX) * _number(_spacingY)).toStringAsFixed(2)} m²',
              ),
              _resultRow(
                _t('حجم الحفر', 'Cut volume'),
                '${grid.cutVolume.toStringAsFixed(3)} m³',
              ),
              _resultRow(
                _t('حجم الردم', 'Fill volume'),
                '${grid.fillVolume.toStringAsFixed(3)} m³',
              ),
              _resultRow(
                _t('الصافي (حفر - ردم)', 'Net (cut - fill)'),
                '${grid.netVolume.toStringAsFixed(3)} m³',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card(
        _t(
          'طريقة المقاطع العرضية للطرق والقنوات',
          'Road and channel cross-sections',
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(_t('شبه المنحرف', 'Trapezoidal')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(_t('سمبسون المنشوري', 'Prismoidal / Simpson')),
                ),
              ],
              selected: {_usePrismoidal},
              onSelectionChanged: (value) =>
                  setState(() => _usePrismoidal = value.first),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: DataTable(
                columns: [
                  DataColumn(label: Text(_t('المحطة CH (m)', 'Chainage (m)'))),
                  DataColumn(
                    label: Text(_t('مساحة الحفر (m²)', 'Cut area (m²)')),
                  ),
                  DataColumn(
                    label: Text(_t('مساحة الردم (m²)', 'Fill area (m²)')),
                  ),
                  if (_usePrismoidal)
                    DataColumn(
                      label: Text(
                        _t(
                          'مساحة الوسط للحجم التالي',
                          'Mid-area to next section',
                        ),
                      ),
                    ),
                  DataColumn(label: Text(_t('حذف', 'Delete'))),
                ],
                rows: [
                  for (var index = 0; index < _crossSections.length; index++)
                    DataRow(
                      cells: [
                        DataCell(
                          _smallField(
                            _crossSections[index].chainage,
                            'c$index',
                          ),
                        ),
                        DataCell(
                          _smallField(
                            _crossSections[index].cutArea,
                            'cut$index',
                          ),
                        ),
                        DataCell(
                          _smallField(
                            _crossSections[index].fillArea,
                            'fill$index',
                          ),
                        ),
                        if (_usePrismoidal)
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _smallField(
                                  _crossSections[index].midCut,
                                  'midCut$index',
                                ),
                                const SizedBox(width: 4),
                                _smallField(
                                  _crossSections[index].midFill,
                                  'midFill$index',
                                ),
                              ],
                            ),
                          ),
                        DataCell(
                          IconButton(
                            onPressed: _crossSections.length <= 2
                                ? null
                                : () => setState(
                                    () => _crossSections
                                        .removeAt(index)
                                        .dispose(),
                                  ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setState(
                    () => _crossSections.add(_CrossSectionInput('', '', '')),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(_t('إضافة مقطع', 'Add section')),
                ),
                OutlinedButton.icon(
                  onPressed: _loadEarthworkSample,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(_t('تحميل مثال جامعي', 'Load sample')),
                ),
                FilledButton.icon(
                  onPressed: _exportEarthwork,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(_t('تصدير تقرير PDF', 'Export PDF report')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (cross == null)
              _warning(
                _t(
                  'راجع ترتيب المحطات والمساحات؛ تتطلب سمبسون مساحة وسطية لكل فترة.',
                  'Check station order and areas; Simpson requires a mid-area for each interval.',
                ),
              )
            else ...[
              _resultRow(
                _t('حجم الحفر', 'Cut volume'),
                '${cross.cutVolume.toStringAsFixed(3)} m³',
              ),
              _resultRow(
                _t('حجم الردم', 'Fill volume'),
                '${cross.fillVolume.toStringAsFixed(3)} m³',
              ),
              _resultRow(
                _t('صافي الحجم', 'Net volume'),
                '${cross.netVolume.toStringAsFixed(3)} m³',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 8),
      _disclaimer(),
    ]);
  }

  Widget _traverseTab() {
    final result = _traverseResult;
    return _tabScroll([
      _card(
        _t(
          'المضلع والإحداثيات · قاعدة بوديتش',
          'Traverse coordinates · Bowditch rule',
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _field(
                  _startEasting,
                  _t('الإحداثي الشرقي الابتدائي E', 'Starting easting E'),
                  'm',
                ),
                _field(
                  _startNorthing,
                  _t('الإحداثي الشمالي الابتدائي N', 'Starting northing N'),
                  'm',
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(_t('سمت Azimuth بالدرجات', 'Azimuth in degrees')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(_t('Bearing ربعي', 'Quadrant bearing')),
                ),
              ],
              selected: {_useBearingInput},
              onSelectionChanged: (value) =>
                  setState(() => _useBearingInput = value.first),
            ),
            Text(
              _useBearingInput
                  ? _t(
                      'استخدم صيغة الأرباع مثل N30E أو S45W.',
                      'Use quadrant notation such as N30E or S45W.',
                    )
                  : _t(
                      'أدخل السمت بالدرجات من الشمال باتجاه عقارب الساعة (0° شمال، 90° شرق).',
                      'Enter azimuth clockwise from north (0° north, 90° east).',
                    ),
              style: TextStyle(color: LabColors.muted, fontSize: 11),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: DataTable(
                columns: [
                  DataColumn(label: Text(_t('الضلع', 'Leg'))),
                  DataColumn(label: Text(_t('الطول (m)', 'Length (m)'))),
                  DataColumn(
                    label: Text(
                      _useBearingInput
                          ? 'Bearing'
                          : _t('السمت (°)', 'Azimuth (°)'),
                    ),
                  ),
                  DataColumn(label: Text('ΔE (m)')),
                  DataColumn(label: Text('ΔN (m)')),
                  DataColumn(label: Text(_t('حذف', 'Delete'))),
                ],
                rows: [
                  for (var index = 0; index < _traverseLegs.length; index++)
                    DataRow(
                      cells: [
                        DataCell(
                          _smallField(
                            _traverseLegs[index].name,
                            'leg$index',
                            width: 70,
                          ),
                        ),
                        DataCell(
                          _smallField(
                            _traverseLegs[index].length,
                            'length$index',
                          ),
                        ),
                        DataCell(
                          _smallField(
                            _traverseLegs[index].azimuth,
                            'azimuth$index',
                          ),
                        ),
                        DataCell(Text(_legDelta(_traverseLegs[index], true))),
                        DataCell(Text(_legDelta(_traverseLegs[index], false))),
                        DataCell(
                          IconButton(
                            onPressed: _traverseLegs.length <= 3
                                ? null
                                : () => setState(
                                    () =>
                                        _traverseLegs.removeAt(index).dispose(),
                                  ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _traverseLegs.add(_TraverseLegInput())),
                  icon: const Icon(Icons.add),
                  label: Text(_t('إضافة ضلع', 'Add leg')),
                ),
                OutlinedButton.icon(
                  onPressed: _loadTraverseSample,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(_t('تحميل مثال جامعي', 'Load sample')),
                ),
                FilledButton.icon(
                  onPressed: _exportTraverse,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(_t('تصدير تقرير PDF', 'Export PDF report')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (result == null)
              _warning(
                _t(
                  'أدخل ثلاثة أضلاع أو أكثر وأطوالاً موجبة.',
                  'Enter at least three legs with positive lengths.',
                ),
              )
            else ...[
              _resultRow(
                _t('خطأ الإغلاق ΔE / ΔN', 'Departure / latitude error'),
                '${result.departureError.toStringAsFixed(4)} / ${result.latitudeError.toStringAsFixed(4)} m',
              ),
              _resultRow(
                _t('خطأ الإغلاق الخطي', 'Linear misclosure'),
                '${result.linearMisclosure.toStringAsFixed(4)} m',
              ),
              _resultRow(
                _t('الدقة النسبية', 'Relative precision'),
                result.relativePrecision.isFinite
                    ? '1:${result.relativePrecision.toStringAsFixed(0)}'
                    : '1:∞',
              ),
              _resultRow(
                _t('المساحة المصححة', 'Adjusted area'),
                '${result.area.toStringAsFixed(3)} m²',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card(
        _t('مخطط المضلع والإحداثيات المصححة', 'Adjusted traverse polygon'),
        SizedBox(
          height: 300,
          child: CustomPaint(
            key: const ValueKey('survey-traverse-polygon'),
            painter: _TraversePainter(points: result?.points ?? const []),
            child: const SizedBox.expand(),
          ),
        ),
      ),
      if (result != null)
        _card(
          _t(
            'إحداثيات المحطات بعد تصحيح بوديتش',
            'Bowditch-adjusted station coordinates',
          ),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              for (final point in result.points)
                Text(
                  '${point.name}: E ${point.easting.toStringAsFixed(3)}, N ${point.northing.toStringAsFixed(3)}',
                ),
            ],
          ),
        ),
      _disclaimer(),
    ]);
  }

  String _legDelta(_TraverseLegInput leg, bool easting) {
    final length = _parse(leg.length);
    if (length == null) return '—';
    try {
      final azimuth = parseSurveyDirection(
        leg.azimuth.text,
        bearing: _useBearingInput,
      );
      final radians = azimuth * math.pi / 180;
      return (easting ? length * math.sin(radians) : length * math.cos(radians))
          .toStringAsFixed(3);
    } on FormatException {
      return '—';
    }
  }

  Widget _tabScroll(List<Widget> children) => SingleChildScrollView(
    physics: const ClampingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    padding: const EdgeInsets.only(top: 12, bottom: 120),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _card(String title, Widget child) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(title: title, icon: Icons.map_outlined),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );

  Widget _field(TextEditingController controller, String label, String unit) =>
      SizedBox(
        width: 220,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: controller,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(labelText: label, suffixText: unit),
          ),
        ),
      );

  Widget _smallField(
    TextEditingController controller,
    String keyName, {
    double width = 90,
  }) => SizedBox(
    width: width,
    child: TextField(
      key: ValueKey('survey-$keyName'),
      controller: controller,
      onChanged: (_) => setState(() {}),
      textAlign: TextAlign.center,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
    ),
  );

  Widget _resultRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Flexible(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: LabColors.teal,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _warning(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(message, style: TextStyle(color: LabColors.amber)),
  );

  Widget _disclaimer() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      _t(
        'نتائج تعليمية مساعدة، ويجب التحقق من القراءات والضوابط المساحية ومتطلبات المشروع قبل اعتمادها ميدانياً.',
        'Educational support results. Verify field observations, survey tolerances, and project requirements before field use.',
      ),
      style: TextStyle(color: LabColors.muted, fontSize: 11),
    ),
  );
}

class _LevelInput {
  _LevelInput({
    String station = '',
    String chainage = '',
    String bs = '',
    String isReading = '',
    String fs = '',
    String note = '',
  }) : station = TextEditingController(text: station),
       chainage = TextEditingController(text: chainage),
       bs = TextEditingController(text: bs),
       isReading = TextEditingController(text: isReading),
       fs = TextEditingController(text: fs),
       note = TextEditingController(text: note);

  final TextEditingController station;
  final TextEditingController chainage;
  final TextEditingController bs;
  final TextEditingController isReading;
  final TextEditingController fs;
  final TextEditingController note;

  void dispose() {
    for (final controller in [station, chainage, bs, isReading, fs, note]) {
      controller.dispose();
    }
  }
}

class _CrossSectionInput {
  _CrossSectionInput(
    String chainage,
    String cutArea,
    String fillArea, {
    String midCut = '0',
    String midFill = '0',
  }) : chainage = TextEditingController(text: chainage),
       cutArea = TextEditingController(text: cutArea),
       fillArea = TextEditingController(text: fillArea),
       midCut = TextEditingController(text: midCut),
       midFill = TextEditingController(text: midFill);

  final TextEditingController chainage;
  final TextEditingController cutArea;
  final TextEditingController fillArea;
  final TextEditingController midCut;
  final TextEditingController midFill;

  void dispose() {
    for (final controller in [chainage, cutArea, fillArea, midCut, midFill]) {
      controller.dispose();
    }
  }
}

class _TraverseLegInput {
  _TraverseLegInput([String name = '', String length = '', String azimuth = ''])
    : name = TextEditingController(text: name),
      length = TextEditingController(text: length),
      azimuth = TextEditingController(text: azimuth);

  final TextEditingController name;
  final TextEditingController length;
  final TextEditingController azimuth;

  void dispose() {
    name.dispose();
    length.dispose();
    azimuth.dispose();
  }
}

class _LevelProfilePainter extends CustomPainter {
  const _LevelProfilePainter({required this.rows});

  final List<LevelingResultRow> rows;

  @override
  void paint(Canvas canvas, Size size) {
    final left = 44.0;
    final right = size.width - 18;
    final top = 18.0;
    final bottom = size.height - 34;
    final axis = Paint()
      ..color = LabColors.muted
      ..strokeWidth = 1;
    canvas.drawLine(Offset(left, bottom), Offset(right, bottom), axis);
    canvas.drawLine(Offset(left, top), Offset(left, bottom), axis);
    if (rows.length < 2) {
      _label(
        canvas,
        'Add leveling observations',
        Offset(left + 8, top + 14),
        LabColors.muted,
      );
      return;
    }
    final minChainage = rows.map((row) => row.chainage).reduce(math.min);
    final maxChainage = rows.map((row) => row.chainage).reduce(math.max);
    final minLevel = rows
        .map((row) => row.adjustedReducedLevel)
        .reduce(math.min);
    final maxLevel = rows
        .map((row) => row.adjustedReducedLevel)
        .reduce(math.max);
    final dx = maxChainage - minChainage;
    final dy = maxLevel - minLevel;
    Offset point(LevelingResultRow row) => Offset(
      dx == 0
          ? (left + right) / 2
          : left + (row.chainage - minChainage) / dx * (right - left),
      dy == 0
          ? (top + bottom) / 2
          : bottom -
                (row.adjustedReducedLevel - minLevel) / dy * (bottom - top),
    );
    final path = Path()..moveTo(point(rows.first).dx, point(rows.first).dy);
    for (final row in rows.skip(1)) {
      path.lineTo(point(row).dx, point(row).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    for (final row in rows) {
      final position = point(row);
      canvas.drawCircle(position, 4, Paint()..color = LabColors.amber);
      _label(
        canvas,
        row.station,
        position + const Offset(4, -15),
        LabColors.text,
      );
    }
    _label(
      canvas,
      'CH ${minChainage.toStringAsFixed(1)} - ${maxChainage.toStringAsFixed(1)} m',
      Offset(left, size.height - 18),
      LabColors.muted,
    );
  }

  void _label(Canvas canvas, String text, Offset position, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 170);
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _LevelProfilePainter oldDelegate) =>
      !identical(rows, oldDelegate.rows) ||
      rows.length != oldDelegate.rows.length;
}

class _TraversePainter extends CustomPainter {
  const _TraversePainter({required this.points});

  final List<TraversePoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 4) return;
    final surveyed = points.take(points.length - 1).toList();
    final minE = surveyed.map((point) => point.easting).reduce(math.min);
    final maxE = surveyed.map((point) => point.easting).reduce(math.max);
    final minN = surveyed.map((point) => point.northing).reduce(math.min);
    final maxN = surveyed.map((point) => point.northing).reduce(math.max);
    const pad = 38.0;
    final rangeE = math.max(maxE - minE, 1e-6);
    final rangeN = math.max(maxN - minN, 1e-6);
    final scale = math.min(
      (size.width - 2 * pad) / rangeE,
      (size.height - 2 * pad) / rangeN,
    );
    final drawnWidth = rangeE * scale;
    final drawnHeight = rangeN * scale;
    final offsetX = (size.width - drawnWidth) / 2;
    final offsetY = (size.height - drawnHeight) / 2;
    Offset point(TraversePoint p) => Offset(
      offsetX + (p.easting - minE) * scale,
      size.height - offsetY - (p.northing - minN) * scale,
    );
    final path = Path()
      ..moveTo(point(surveyed.first).dx, point(surveyed.first).dy);
    for (final item in surveyed.skip(1)) {
      path.lineTo(point(item).dx, point(item).dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = LabColors.teal.withValues(alpha: .16)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (var index = 0; index < surveyed.length; index++) {
      final position = point(surveyed[index]);
      canvas.drawCircle(position, 5, Paint()..color = LabColors.amber);
      final label = TextPainter(
        text: TextSpan(
          text: 'P${index + 1}',
          style: TextStyle(color: LabColors.text, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, position + const Offset(6, -14));
    }
    final northPaint = Paint()
      ..color = LabColors.red
      ..strokeWidth = 2;
    final north = Offset(size.width - 28, 38);
    canvas.drawLine(north + const Offset(0, 18), north, northPaint);
    canvas.drawLine(north, north + const Offset(-5, 7), northPaint);
    canvas.drawLine(north, north + const Offset(5, 7), northPaint);
    final northLabel = TextPainter(
      text: TextSpan(
        text: 'N',
        style: TextStyle(color: LabColors.red, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    northLabel.paint(canvas, north + const Offset(-4, -17));
  }

  @override
  bool shouldRepaint(covariant _TraversePainter oldDelegate) =>
      !identical(points, oldDelegate.points) ||
      points.length != oldDelegate.points.length;
}
