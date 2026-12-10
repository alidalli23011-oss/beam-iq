import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/footing_design_calculations.dart';
import '../utils/rc_design_profile.dart';

class FootingDesignScreen extends StatefulWidget {
  const FootingDesignScreen({super.key});

  @override
  State<FootingDesignScreen> createState() => _FootingDesignScreenState();
}

class _FootingDesignScreenState extends State<FootingDesignScreen> {
  final _p1 = TextEditingController(text: '900');
  final _p2 = TextEditingController(text: '700');
  final _m1 = TextEditingController(text: '0');
  final _m2 = TextEditingController(text: '0');
  final _column1Length = TextEditingController(text: '400');
  final _column1Width = TextEditingController(text: '400');
  final _column2Length = TextEditingController(text: '400');
  final _column2Width = TextEditingController(text: '400');
  final _spacing = TextEditingController(text: '4');
  final _qAllow = TextEditingController(text: '200');
  final _fc = TextEditingController(text: '28');
  final _fy = TextEditingController(text: '420');
  final _depth = TextEditingController(text: '500');
  final _cover = TextEditingController(text: '75');
  final _barDiameter = TextEditingController(text: '16');

  FootingMode _mode = FootingMode.isolated;
  RcDesignCode _code = RcDesignCode.aci318m;

  String _t(String ar, String en) => context.beamText(ar, en);

  double _value(TextEditingController controller) =>
      double.tryParse(controller.text.trim()) ?? double.nan;

  FootingDesignInput get _input => FootingDesignInput(
    mode: _mode,
    code: _code,
    p1: _value(_p1),
    p2: _value(_p2),
    m1: _value(_m1),
    m2: _value(_m2),
    column1Length: _value(_column1Length),
    column1Width: _value(_column1Width),
    column2Length: _value(_column2Length),
    column2Width: _value(_column2Width),
    columnSpacing: _value(_spacing),
    allowableBearing: _value(_qAllow),
    fc: _value(_fc),
    fy: _value(_fy),
    depth: _value(_depth),
    cover: _value(_cover),
    barDiameter: _value(_barDiameter),
  );

  FootingDesignResult? get _result {
    try {
      return designFooting(_input);
    } on ArgumentError {
      return null;
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _p1,
      _p2,
      _m1,
      _m2,
      _column1Length,
      _column1Width,
      _column2Length,
      _column2Width,
      _spacing,
      _qAllow,
      _fc,
      _fy,
      _depth,
      _cover,
      _barDiameter,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LabPage(
    eyebrow: _t('المرحلة الرابعة', 'Stage 4'),
    title: _t(
      'تصميم الأسس المنفصلة والمشتركة | ACI 318M / SBC 304',
      'Footing Design (ACI 318M / SBC 304)',
    ),
    description: _t(
      'تصميم أولي للأساس الخرساني مع فحوص التحمل والقص والتسليح.',
      'Preliminary concrete footing design with bearing, shear, and reinforcement checks.',
    ),
    icon: Icons.foundation_rounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabSectionTitle(
                title: _t('نوع الأساس والكود', 'Footing type and code'),
                icon: Icons.tune_rounded,
              ),
              const SizedBox(height: 12),
              SegmentedButton<FootingMode>(
                segments: [
                  ButtonSegment(
                    value: FootingMode.isolated,
                    label: Text(_t('أساس منفصل', 'Isolated footing')),
                    icon: const Icon(Icons.crop_square_rounded),
                  ),
                  ButtonSegment(
                    value: FootingMode.combined,
                    label: Text(
                      _t('أساس مشترك لعمودين', 'Combined footing · 2 columns'),
                    ),
                    icon: const Icon(Icons.view_week_rounded),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) =>
                    setState(() => _mode = selection.first),
              ),
              const SizedBox(height: 12),
              SegmentedButton<RcDesignCode>(
                segments: [
                  ButtonSegment(
                    value: RcDesignCode.aci318m,
                    label: const Text('ACI 318M'),
                  ),
                  ButtonSegment(
                    value: RcDesignCode.iraqiSbc304,
                    label: const Text('Iraqi SBC 304'),
                  ),
                ],
                selected: {_code},
                onSelectionChanged: (selection) =>
                    setState(() => _code = selection.first),
              ),
              const SizedBox(height: 18),
              _sectionLabel(_t('الأحمال والأعمدة', 'Loads and columns')),
              const SizedBox(height: 9),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _field(_p1, _t('الحمل المحوري P1', 'Axial load P1'), 'kN'),
                  _field(_m1, _t('العزم M1', 'Moment M1'), 'kN·m'),
                  _field(
                    _column1Length,
                    _t('طول العمود 1', 'Column 1 length'),
                    'mm',
                  ),
                  _field(
                    _column1Width,
                    _t('عرض العمود 1', 'Column 1 width'),
                    'mm',
                  ),
                  if (_mode == FootingMode.combined) ...[
                    _field(_p2, _t('الحمل المحوري P2', 'Axial load P2'), 'kN'),
                    _field(_m2, _t('العزم M2', 'Moment M2'), 'kN·m'),
                    _field(
                      _column2Length,
                      _t('طول العمود 2', 'Column 2 length'),
                      'mm',
                    ),
                    _field(
                      _column2Width,
                      _t('عرض العمود 2', 'Column 2 width'),
                      'mm',
                    ),
                    _field(
                      _spacing,
                      _t('المسافة بين المحورين', 'Column center spacing'),
                      'm',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              _sectionLabel(
                _t('التربة والمواد والأبعاد', 'Soil, materials, and depth'),
              ),
              const SizedBox(height: 9),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _field(
                    _qAllow,
                    _t('تحمل التربة المسموح q_all', 'Allowable soil pressure'),
                    'kPa',
                  ),
                  _field(_fc, "f'c", 'MPa'),
                  _field(_fy, 'fy', 'MPa'),
                  _field(_depth, _t('عمق الأساس الكلي', 'Footing depth'), 'mm'),
                  _field(_cover, _t('الغطاء الخرساني', 'Concrete cover'), 'mm'),
                  _field(
                    _barDiameter,
                    _t('قطر قضيب التسليح', 'Rebar diameter'),
                    'mm',
                  ),
                ],
              ),
              if (_result == null) ...[
                const SizedBox(height: 12),
                Text(
                  _t(
                    'تحقق من القيم: الأحمال والأبعاد والمقاومات موجبة، والعمق أكبر من الغطاء ونصف قطر القضيب.',
                    'Check inputs: loads, dimensions, and strengths must be positive; depth must exceed cover plus half the bar diameter.',
                  ),
                  style: TextStyle(color: LabColors.red, fontSize: 11),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_result case final result?) ...[
          _resultsCard(result),
          const SizedBox(height: 14),
          _previewCard(result),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => _export(result),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(
                _t('تصدير ورقة الحسابات (PDF)', 'Export Calculation Sheet (PDF)'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _t(
              'حساب تعليمي أولي وليس بديلاً عن مراجعة مهندس إنشائي. يفترض حملًا خدميًا رأسيًا، ضغط تربة خطيًا، ومعامل حمل 1.4 للأحمال الرأسية؛ لا يفصل الأحمال الميتة والحية، ولا يغطي الزلازل أو الانزلاق أو الهبوط أو تفاصيل التثبيت. في الأساس المشترك، يلزم التحقق منفصلًا من تداخل محيط القص الثاقب وسلوك العارضة ثنائية الاتجاه. يجب اعتماد تركيبات الأحمال والتفاصيل النهائية من الكود والمصمم المسؤول.',
              'Preliminary educational design only, not a substitute for an engineer. Assumes service vertical loads, linear soil pressure, and a 1.4 strength load factor; dead/live loads are not separated. Seismic, sliding, settlement, and anchorage checks are excluded. For combined footings, separately check overlapping punching perimeters and detailed two-way beam behavior. Verify load combinations and final detailing against the governing code.',
            ),
            style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
          ),
        ],
      ],
    ),
  );

  Widget _sectionLabel(String label) => Text(
    label,
    style: TextStyle(color: LabColors.amber, fontWeight: FontWeight.w700),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    String unit,
  ) => SizedBox(
    width: 185,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: controller,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          suffixIcon: clearFieldButton(controller, () => setState(() {})),
        ),
      ),
    ),
  );

  Widget _resultsCard(FootingDesignResult result) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t('نتائج التصميم والفحوصات', 'Design results and checks'),
          icon: Icons.rule_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            _metric(
              _t('الطول L × العرض B', 'Length L × width B'),
              '${result.length.toStringAsFixed(2)} × ${result.width.toStringAsFixed(2)}',
              'm',
            ),
            _metric(_t('مساحة الأساس', 'Footing area'), result.area, 'm²'),
            _metric(
              _t('الضغط الصافي المتوسط', 'Average net pressure'),
              result.pressureAverage,
              'kPa',
            ),
            _metric(
              _t('ضغط التربة الأدنى / الأقصى', 'Minimum / maximum pressure'),
              '${result.pressureMinimum.toStringAsFixed(1)} / ${result.pressureMaximum.toStringAsFixed(1)}',
              'kPa',
            ),
            _metric(
              _t('العمق الفعال d', 'Effective depth d'),
              result.effectiveDepth,
              'mm',
            ),
          ],
        ),
        const SizedBox(height: 12),
        _status(
          _t(
            'تحمل التربة: qmax ≤ q_all و qmin ≥ 0',
            'Soil bearing: qmax ≤ q_all and qmin ≥ 0',
          ),
          result.bearingPasses,
        ),
        _status(
          _t('قص باتجاه الطول', 'One-way shear · length direction'),
          result.oneWayLength.passes,
          detail: _checkValue(
            result.oneWayLength.demand,
            result.oneWayLength.capacity,
          ),
        ),
        _status(
          _t('قص باتجاه العرض', 'One-way shear · width direction'),
          result.oneWayWidth.passes,
          detail: _checkValue(
            result.oneWayWidth.demand,
            result.oneWayWidth.capacity,
          ),
        ),
        for (var index = 0; index < result.punchingChecks.length; index++)
          _status(
            _t(
              'القص الثاقب حول العمود ${index + 1}',
              'Punching shear · column ${index + 1}',
            ),
            result.punchingChecks[index].passes,
            detail: _checkValue(
              result.punchingChecks[index].demand,
              result.punchingChecks[index].capacity,
            ),
          ),
        const Divider(height: 24),
        _steelRow(
          _t('تسليح باتجاه L', 'Reinforcement along L'),
          result.lengthSteel,
        ),
        const SizedBox(height: 8),
        _steelRow(
          _t('تسليح باتجاه B', 'Reinforcement along B'),
          result.widthSteel,
        ),
        _status(
          _t('مقاومة الانحناء باتجاه L', 'Flexural strength · L direction'),
          result.lengthSteel.strengthPasses,
          detail: _flexureValue(result.lengthSteel),
        ),
        _status(
          _t('مقاومة الانحناء باتجاه B', 'Flexural strength · B direction'),
          result.widthSteel.strengthPasses,
          detail: _flexureValue(result.widthSteel),
        ),
        const SizedBox(height: 10),
        Text(
          _t(
            "قص أحادي الاتجاه وفق φVc = 0.75·0.17√f'c·b·d. القص الثاقب يستخدم محيطًا عند d/2 ومعاملات ACI للعمود الداخلي. التسليح الأدنى محسوب مبدئيًا بنسبة 0.18% من b·h؛ راجع الأحكام التفصيلية للكود المختار.",
            "One-way shear uses φVc = 0.75·0.17√fc·b·d. Punching uses the d/2 perimeter and ACI interior-column coefficients. Minimum flexural steel is preliminarily taken as 0.18% of b·h; verify detailed provisions for the selected code.",
          ),
          style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
        ),
      ],
    ),
  );

  String _checkValue(double demand, double capacity) =>
      'Vu = ${demand.toStringAsFixed(1)} kN · φVc = ${capacity.toStringAsFixed(1)} kN';

  String _flexureValue(FootingFlexuralSteel steel) =>
      'Mu = ${steel.moment.toStringAsFixed(1)} · φMn = ${steel.capacityMoment.toStringAsFixed(1)} kN·m/m';

  Widget _steelRow(String label, FootingFlexuralSteel steel) => Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      Text(
        'As,req = ${steel.requiredAreaPerMeter.toStringAsFixed(0)} mm²/m',
        style: TextStyle(color: LabColors.text),
      ),
      Text(
        'Ø${_value(_barDiameter).toStringAsFixed(0)} @ ${steel.spacing.toStringAsFixed(0)} mm · ${steel.barCount} bars',
        style: TextStyle(color: LabColors.teal, fontWeight: FontWeight.w700),
      ),
      Text(
        'As,prov = ${steel.providedAreaPerMeter.toStringAsFixed(0)} mm²/m',
        style: TextStyle(color: LabColors.muted),
      ),
    ],
  );

  Widget _status(String label, bool passes, {String? detail}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Wrap(
      spacing: 8,
      runSpacing: 3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          passes ? Icons.check_circle_rounded : Icons.cancel_rounded,
          size: 17,
          color: passes ? LabColors.teal : LabColors.red,
        ),
        Text(
          '${passes ? _t('آمن', 'PASS') : _t('غير آمن', 'FAIL')} · $label',
          style: TextStyle(
            color: passes ? LabColors.teal : LabColors.red,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (detail != null)
          Text(detail, style: TextStyle(color: LabColors.muted, fontSize: 10)),
      ],
    ),
  );

  Widget _metric(String label, Object value, String unit) => Container(
    constraints: const BoxConstraints(minWidth: 165),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: LabColors.background,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: LabColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: LabColors.muted, fontSize: 10)),
        const SizedBox(height: 5),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '$value $unit',
            style: TextStyle(
              color: LabColors.teal,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _previewCard(FootingDesignResult result) {
    final mode = _mode;
    final input = _input;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabSectionTitle(
            title: _t('مخطط ثنائي الأبعاد', '2D plan and section preview'),
            icon: Icons.grid_on_rounded,
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 620) {
                return Column(
                  children: [
                    SizedBox(
                      height: 210,
                      width: constraints.maxWidth,
                      child: CustomPaint(
                        painter: _FootingPlanPainter(
                          mode: mode,
                          result: result,
                          input: input,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 180,
                      width: constraints.maxWidth,
                      child: CustomPaint(
                        painter: _FootingSectionPainter(
                          mode: mode,
                          result: result,
                          input: input,
                        ),
                      ),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 230,
                      child: CustomPaint(
                        painter: _FootingPlanPainter(
                          mode: mode,
                          result: result,
                          input: input,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 230,
                      child: CustomPaint(
                        painter: _FootingSectionPainter(
                          mode: mode,
                          result: result,
                          input: input,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _export(FootingDesignResult result) async {
    final input = _input;
    try {
      await exportCalculationPdf(
        title: _t(
          'تصميم الأسس المنفصلة والمشتركة',
          'Footing Design Calculation Sheet',
        ),
        codeReference: _code == RcDesignCode.aci318m
            ? 'ACI 318M'
            : 'Iraqi SBC 304',
        fileName: 'footing_design_calculation_sheet.pdf',
        isArabic: context.isBeamArabic,
        inputs: [
          'Mode = ${_mode.name}',
          'P1 = ${input.p1} kN; M1 = ${input.m1} kN.m',
          if (_mode == FootingMode.combined)
            'P2 = ${input.p2} kN; M2 = ${input.m2} kN.m; spacing = ${input.columnSpacing} m',
          'Column 1 = ${input.column1Length} x ${input.column1Width} mm',
          if (_mode == FootingMode.combined)
            'Column 2 = ${input.column2Length} x ${input.column2Width} mm',
          'q_all = ${input.allowableBearing} kPa; fc = ${input.fc} MPa; fy = ${input.fy} MPa',
          'Depth = ${input.depth} mm; cover = ${input.cover} mm; bar = Ø${input.barDiameter} mm',
        ],
        steps: [
          'Required bearing area = total service axial load / q_all = ${result.area.toStringAsFixed(2)} m2',
          'Dimensions = L ${result.length.toStringAsFixed(2)} m x B ${result.width.toStringAsFixed(2)} m',
          'qmin = ${result.pressureMinimum.toStringAsFixed(2)} kPa; qmax = ${result.pressureMaximum.toStringAsFixed(2)} kPa',
          "Effective depth d = h - cover - db/2 = ${result.effectiveDepth.toStringAsFixed(1)} mm",
          'Strength checks use 1.4 times service gravity loads and phi shear = 0.75; phi flexure = 0.90',
          'Longitudinal moment = ${result.lengthSteel.moment.toStringAsFixed(2)} kN.m/m; transverse moment = ${result.widthSteel.moment.toStringAsFixed(2)} kN.m/m',
          "As,min = 0.0018 b h; flexural As from phi Mn = phi As fy (d - a/2)",
        ],
        results: [
          'Bearing = ${result.bearingPasses}; qavg = ${result.pressureAverage.toStringAsFixed(2)} kPa',
          'One-way shear L: Vu = ${result.oneWayLength.demand.toStringAsFixed(2)} kN; phiVc = ${result.oneWayLength.capacity.toStringAsFixed(2)} kN; pass = ${result.oneWayLength.passes}',
          'One-way shear B: Vu = ${result.oneWayWidth.demand.toStringAsFixed(2)} kN; phiVc = ${result.oneWayWidth.capacity.toStringAsFixed(2)} kN; pass = ${result.oneWayWidth.passes}',
          for (var index = 0; index < result.punchingChecks.length; index++)
            'Punching column ${index + 1}: Vu = ${result.punchingChecks[index].demand.toStringAsFixed(2)} kN; phiVc = ${result.punchingChecks[index].capacity.toStringAsFixed(2)} kN; pass = ${result.punchingChecks[index].passes}',
          'L-direction steel = ${result.lengthSteel.barCount} Ø${input.barDiameter.toStringAsFixed(0)} @ ${result.lengthSteel.spacing.toStringAsFixed(0)} mm',
          'B-direction steel = ${result.widthSteel.barCount} Ø${input.barDiameter.toStringAsFixed(0)} @ ${result.widthSteel.spacing.toStringAsFixed(0)} mm',
          'Flexure L: Mu = ${result.lengthSteel.moment.toStringAsFixed(2)} kN.m/m; phiMn = ${result.lengthSteel.capacityMoment.toStringAsFixed(2)} kN.m/m; pass = ${result.lengthSteel.strengthPasses}',
          'Flexure B: Mu = ${result.widthSteel.moment.toStringAsFixed(2)} kN.m/m; phiMn = ${result.widthSteel.capacityMoment.toStringAsFixed(2)} kN.m/m; pass = ${result.widthSteel.strengthPasses}',
          'Preliminary educational calculation; engineer review required.',
        ],
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'تعذر تصدير ورقة الحسابات: $error',
              'Could not export calculation sheet: $error',
            ),
          ),
        ),
      );
    }
  }
}

class _FootingPlanPainter extends CustomPainter {
  const _FootingPlanPainter({
    required this.mode,
    required this.result,
    required this.input,
  });

  final FootingMode mode;
  final FootingDesignResult result;
  final FootingDesignInput input;

  @override
  void paint(Canvas canvas, Size size) {
    _drawTitle(canvas, size, 'PLAN', 'TOP VIEW');
    final area = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * .57),
      width: size.width * .72,
      height: size.height * .48,
    );
    canvas.drawRect(
      area,
      Paint()
        ..color = LabColors.teal.withValues(alpha: .13)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRect(
      area,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final columns = mode == FootingMode.combined
        ? [
            (
              area.center.dx +
                  area.width * result.column1Offset / result.length,
              input.column1Width,
              input.column1Length,
            ),
            (
              area.center.dx +
                  area.width * result.column2Offset / result.length,
              input.column2Width,
              input.column2Length,
            ),
          ]
        : [(area.center.dx, input.column1Width, input.column1Length)];
    for (final (centerX, columnWidth, columnLength) in columns) {
      final colWidth = area.width *
          (columnWidth / 1000 / result.width).clamp(.035, .20);
      final colHeight = area.height *
          (columnLength / 1000 / result.length).clamp(.06, .30);
      final column = Rect.fromCenter(
        center: Offset(centerX, area.center.dy),
        width: colWidth,
        height: colHeight,
      );
      canvas.drawRect(
        column,
        Paint()
          ..color = LabColors.amber.withValues(alpha: .8)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRect(
        column,
        Paint()
          ..color = LabColors.amber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    final bars = Paint()
      ..color = LabColors.red.withValues(alpha: .8)
      ..strokeWidth = 1;
    for (var index = 1; index < 7; index++) {
      final x = area.left + area.width * index / 7;
      canvas.drawLine(Offset(x, area.top), Offset(x, area.bottom), bars);
      final y = area.top + area.height * index / 7;
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), bars);
    }
    _drawLabel(
      canvas,
      'L ${result.length.toStringAsFixed(2)} m',
      Offset(area.left, area.bottom + 5),
      LabColors.text,
    );
    _drawLabel(
      canvas,
      'B ${result.width.toStringAsFixed(2)} m',
      Offset(area.right + 4, area.center.dy),
      LabColors.text,
    );
  }

  @override
  bool shouldRepaint(covariant _FootingPlanPainter oldDelegate) =>
      oldDelegate.result != result || oldDelegate.input != input;
}

class _FootingSectionPainter extends CustomPainter {
  const _FootingSectionPainter({
    required this.mode,
    required this.result,
    required this.input,
  });

  final FootingMode mode;
  final FootingDesignResult result;
  final FootingDesignInput input;

  @override
  void paint(Canvas canvas, Size size) {
    _drawTitle(canvas, size, 'SECTION', 'SIDE VIEW');
    final left = size.width * .13;
    final right = size.width * .87;
    final top = size.height * .36;
    final bottom = size.height * .70;
    final footing = Rect.fromLTRB(left, top, right, bottom);
    canvas.drawRect(
      footing,
      Paint()
        ..color = LabColors.teal.withValues(alpha: .13)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRect(
      footing,
      Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final columns = mode == FootingMode.combined
        ? [
            (
              left +
                  (result.column1Offset + result.length / 2) /
                      result.length *
                      (right - left),
              input.column1Length,
            ),
            (
              left +
                  (result.column2Offset + result.length / 2) /
                      result.length *
                      (right - left),
              input.column2Length,
            ),
          ]
        : [((left + right) / 2, input.column1Length)];
    for (final (x, columnLength) in columns) {
      final colWidth = mathMax(
        10,
        (right - left) * columnLength / (result.length * 1000),
      );
      final column = Rect.fromLTRB(
        x - colWidth / 2,
        top - size.height * .24,
        x + colWidth / 2,
        top,
      );
      canvas.drawRect(
        column,
        Paint()
          ..color = LabColors.amber.withValues(alpha: .8)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRect(
        column,
        Paint()
          ..color = LabColors.amber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.drawLine(
        Offset(x, size.height * .10),
        Offset(x, top - size.height * .25),
        Paint()
          ..color = LabColors.amber
          ..strokeWidth = 2,
      );
    }
    final barY = bottom - size.height * .035;
    canvas.drawLine(
      Offset(left + 8, barY),
      Offset(right - 8, barY),
      Paint()
        ..color = LabColors.red
        ..strokeWidth = 3,
    );
    _drawLabel(
      canvas,
      'h ${input.depth.toStringAsFixed(0)} mm · d ${result.effectiveDepth.toStringAsFixed(0)} mm',
      Offset(left, bottom + 7),
      LabColors.text,
    );
  }

  @override
  bool shouldRepaint(covariant _FootingSectionPainter oldDelegate) =>
      oldDelegate.result != result || oldDelegate.input != input;
}

void _drawTitle(Canvas canvas, Size size, String arabic, String english) {
  _drawLabel(
    canvas,
    '$arabic · $english',
    Offset(6, 6),
    LabColors.amber,
    bold: true,
  );
}

void _drawLabel(
  Canvas canvas,
  String text,
  Offset offset,
  Color color, {
  bool bold = false,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 260);
  painter.paint(canvas, offset);
}

double mathMax(double a, double b) => a > b ? a : b;
