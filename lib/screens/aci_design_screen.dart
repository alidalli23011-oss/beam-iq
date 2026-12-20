import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/column_pm_interaction.dart';
import '../utils/navigation_history_controller.dart';
import '../utils/rc_design_calculations.dart';
import '../utils/rc_design_profile.dart';
import '../widgets/iraqi_seismic_reference_card.dart';
import '../widgets/column_pm_interaction_diagram.dart';
import '../widgets/workspace_actions.dart';

class AciDesignScreen extends StatefulWidget {
  const AciDesignScreen({
    super.key,
    this.initialWorkspace,
    this.initialTabIndex = 0,
    this.initialPositiveMoment,
    this.initialNegativeMoment,
    this.initialShear,
    this.onOpen3d,
    this.onOpenFooting,
    this.onNavigation,
  });

  final Map<String, dynamic>? initialWorkspace;
  final int initialTabIndex;
  final double? initialPositiveMoment;
  final double? initialNegativeMoment;
  final double? initialShear;
  final void Function(Map<String, Object?> workspace, int tabIndex)? onOpen3d;
  final VoidCallback? onOpenFooting;
  final NavigationStepCallback? onNavigation;

  @override
  State<AciDesignScreen> createState() => _AciDesignScreenState();
}

class _AciDesignScreenState extends State<AciDesignScreen> {
  final _beamWidth = TextEditingController(text: '300');
  final _beamDepth = TextEditingController(text: '600');
  final _beamCover = TextEditingController(text: '40');
  final _beamFc = TextEditingController(text: '28');
  final _beamFy = TextEditingController(text: '420');
  final _beamMuPositive = TextEditingController(text: '180');
  final _beamMuNegative = TextEditingController(text: '0');
  final _beamVu = TextEditingController(text: '120');
  final _columnWidth = TextEditingController(text: '400');
  final _columnDepth = TextEditingController(text: '400');
  final _columnPu = TextEditingController(text: '1000');
  final _columnMu = TextEditingController(text: '80');
  final _columnCover = TextEditingController(text: '40');
  final _columnFc = TextEditingController(text: '28');
  final _columnFy = TextEditingController(text: '420');
  final _slabSpan = TextEditingController(text: '4');
  final _slabThickness = TextEditingController(text: '160');
  final _slabDead = TextEditingController(text: '5');
  final _slabLive = TextEditingController(text: '2');
  final _slabFc = TextEditingController(text: '28');
  final _slabFy = TextEditingController(text: '420');
  final _slabCover = TextEditingController(text: '20');

  double _mainDiameter = 16;
  double _stirrupDiameter = 10;
  double _columnBarDiameter = 20;
  double _columnTieDiameter = 10;
  double _slabMainDiameter = 12;
  double _slabDistributionDiameter = 10;
  int _slabSupport = 0;
  bool _circularColumn = false;
  bool _spiralColumn = false;
  RcDesignCode _designCode = RcDesignCode.aci318m;

  RcDesignProfile get _designProfile => _designCode == RcDesignCode.aci318m
      ? RcDesignProfile.aci318m
      : RcDesignProfile.iraqiSbc304;
  double get _columnPhi => _spiralColumn ? 0.75 : _designProfile.columnPhi;

  String _t(BuildContext context, String ar, String en) =>
      context.beamText(ar, en);

  double _value(TextEditingController c, [double fallback = 0]) =>
      double.tryParse(c.text.trim()) ?? fallback;

  Map<String, Object?> get _workspace => {
    'beamWidth': _beamWidth.text,
    'beamDepth': _beamDepth.text,
    'beamCover': _beamCover.text,
    'beamFc': _beamFc.text,
    'beamFy': _beamFy.text,
    'beamMuPositive': _beamMuPositive.text,
    'beamMuNegative': _beamMuNegative.text,
    'beamVu': _beamVu.text,
    'columnWidth': _columnWidth.text,
    'columnDepth': _columnDepth.text,
    'columnPu': _columnPu.text,
    'columnMu': _columnMu.text,
    'columnCover': _columnCover.text,
    'columnFc': _columnFc.text,
    'columnFy': _columnFy.text,
    'slabSpan': _slabSpan.text,
    'slabThickness': _slabThickness.text,
    'slabDead': _slabDead.text,
    'slabLive': _slabLive.text,
    'slabFc': _slabFc.text,
    'slabFy': _slabFy.text,
    'slabCover': _slabCover.text,
    'mainDiameter': _mainDiameter,
    'stirrupDiameter': _stirrupDiameter,
    'columnBarDiameter': _columnBarDiameter,
    'columnTieDiameter': _columnTieDiameter,
    'slabMainDiameter': _slabMainDiameter,
    'slabDistributionDiameter': _slabDistributionDiameter,
    'slabSupport': _slabSupport,
    'circularColumn': _circularColumn,
    'spiralColumn': _spiralColumn,
  };

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final controllerEntries = <String, TextEditingController>{
      'beamWidth': _beamWidth,
      'beamDepth': _beamDepth,
      'beamCover': _beamCover,
      'beamFc': _beamFc,
      'beamFy': _beamFy,
      'beamMuPositive': _beamMuPositive,
      'beamMuNegative': _beamMuNegative,
      'beamVu': _beamVu,
      'columnWidth': _columnWidth,
      'columnDepth': _columnDepth,
      'columnPu': _columnPu,
      'columnMu': _columnMu,
      'columnCover': _columnCover,
      'columnFc': _columnFc,
      'columnFy': _columnFy,
      'slabSpan': _slabSpan,
      'slabThickness': _slabThickness,
      'slabDead': _slabDead,
      'slabLive': _slabLive,
      'slabFc': _slabFc,
      'slabFy': _slabFy,
      'slabCover': _slabCover,
    };
    for (final entry in controllerEntries.entries) {
      if ((entry.key == 'columnMu' || entry.key == 'columnCover') &&
          !data.containsKey(entry.key)) {
        continue;
      }
      if (data[entry.key] is! String) {
        throw FormatException('Invalid ACI workspace field: ${entry.key}.');
      }
    }
    double readNumber(String key) {
      final value = data[key];
      if (value is! num || !value.isFinite) {
        throw FormatException('Invalid ACI workspace field: $key.');
      }
      return value.toDouble();
    }

    final support = data['slabSupport'];
    final circular = data['circularColumn'];
    final spiral = data['spiralColumn'] ?? false;
    if (support is! int ||
        support < 0 ||
        support > 3 ||
        circular is! bool ||
        spiral is! bool) {
      throw const FormatException('Invalid ACI workspace options.');
    }
    setState(() {
      for (final entry in controllerEntries.entries) {
        final value = data[entry.key];
        if (value is String) entry.value.text = value;
      }
      _mainDiameter = readNumber('mainDiameter');
      _stirrupDiameter = readNumber('stirrupDiameter');
      _columnBarDiameter = readNumber('columnBarDiameter');
      _columnTieDiameter = readNumber('columnTieDiameter');
      _slabMainDiameter = readNumber('slabMainDiameter');
      _slabDistributionDiameter = readNumber('slabDistributionDiameter');
      _slabSupport = support;
      _circularColumn = circular;
      _spiralColumn = spiral;
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialWorkspace case final data?) {
      _applyWorkspace(data);
    }
    if (widget.initialPositiveMoment?.isFinite == true) {
      _beamMuPositive.text = widget.initialPositiveMoment!
          .abs()
          .toStringAsFixed(2);
    }
    if (widget.initialNegativeMoment?.isFinite == true) {
      _beamMuNegative.text = widget.initialNegativeMoment!
          .abs()
          .toStringAsFixed(2);
    }
    if (widget.initialShear?.isFinite == true) {
      _beamVu.text = widget.initialShear!.abs().toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _beamWidth,
      _beamDepth,
      _beamCover,
      _beamFc,
      _beamFy,
      _beamMuPositive,
      _beamMuNegative,
      _beamVu,
      _columnWidth,
      _columnDepth,
      _columnPu,
      _columnMu,
      _columnCover,
      _columnFc,
      _columnFy,
      _slabSpan,
      _slabThickness,
      _slabDead,
      _slabLive,
      _slabFc,
      _slabFy,
      _slabCover,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  RcBeamDesignResult? get _beamResult {
    try {
      return designRcBeam(
        width: _value(_beamWidth),
        totalDepth: _value(_beamDepth),
        cover: _value(_beamCover),
        fc: _value(_beamFc),
        fy: _value(_beamFy),
        momentPositive: _value(_beamMuPositive),
        momentNegative: _value(_beamMuNegative),
        shear: _value(_beamVu),
        mainBarDiameter: _mainDiameter,
        stirrupDiameter: _stirrupDiameter,
        flexurePhi: _designProfile.flexurePhi,
        shearPhi: _designProfile.shearPhi,
      );
    } on ArgumentError {
      return null;
    }
  }

  RcColumnDesignResult? get _columnResult {
    try {
      return designTiedColumn(
        width: _value(_columnWidth),
        depth: _value(_columnDepth),
        fc: _value(_columnFc),
        fy: _value(_columnFy),
        axialLoad: _value(_columnPu),
        longitudinalBarDiameter: _columnBarDiameter,
        tieDiameter: _columnTieDiameter,
        circular: _circularColumn,
        columnPhi: _spiralColumn ? 0.75 : _designProfile.columnPhi,
        axialLimitFactor: _spiralColumn ? 0.85 : 0.80,
      );
    } on ArgumentError {
      return null;
    }
  }

  RcSlabDesignResult? get _slabResult {
    try {
      return designOneWaySlab(
        span: _value(_slabSpan),
        supportCondition: _slabSupport,
        deadLoad: _value(_slabDead),
        liveLoad: _value(_slabLive),
        fc: _value(_slabFc),
        fy: _value(_slabFy),
        thickness: _value(_slabThickness),
        cover: _value(_slabCover),
        mainBarDiameter: _slabMainDiameter,
        distributionBarDiameter: _slabDistributionDiameter,
        deadLoadFactor: _designProfile.deadLoadFactor,
        liveLoadFactor: _designProfile.liveLoadFactor,
        flexurePhi: _designProfile.flexurePhi,
      );
    } on ArgumentError {
      return null;
    }
  }

  Future<void> _export({
    required String title,
    required List<String> inputs,
    required List<String> steps,
    required List<String> results,
    required String fileName,
  }) async {
    try {
      await exportCalculationPdf(
        title: title,
        inputs: inputs,
        steps: steps,
        results: results,
        codeReference: _designProfile.reference,
        fileName: fileName,
        isArabic: context.isBeamArabic,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                context,
                'تعذر تصدير النوتة الحسابية: $error',
                'Could not export calculation sheet: $error',
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _exportBeam(RcBeamDesignResult? result) {
    final blockDepth = result == null
        ? 0.0
        : result.providedSteel *
              _value(_beamFy) /
              (0.85 * _value(_beamFc) * _value(_beamWidth));
    final phiNominalMoment = result == null
        ? 0.0
        : 0.9 *
              result.providedSteel *
              _value(_beamFy) *
              (result.effectiveDepth - blockDepth / 2) /
              1e6;
    final governingMoment = math.max(
      _value(_beamMuPositive),
      _value(_beamMuNegative),
    );
    final stirrupArea = math.pi * _stirrupDiameter * _stirrupDiameter / 2;
    final spacingByStrength = result == null || result.shearSteelRequired <= 0
        ? double.infinity
        : stirrupArea *
              _value(_beamFy) *
              result.effectiveDepth /
              (result.shearSteelRequired * 1000);
    return _export(
      title: _t(
        context,
        'تصميم العتبات للانحناء والقص وفق ACI 318M',
        'ACI 318M reinforced concrete beam flexure and shear design',
      ),
      fileName: 'aci_318m_beam_calculation_sheet.pdf',
      inputs: [
        _t(
          context,
          'b = ${_beamWidth.text} mm؛ h = ${_beamDepth.text} mm؛ الغطاء = ${_beamCover.text} mm',
          'b = ${_beamWidth.text} mm; h = ${_beamDepth.text} mm; cover = ${_beamCover.text} mm',
        ),
        "f'c = ${_beamFc.text} MPa؛ fy = ${_beamFy.text} MPa",
        'Mu+ = ${_beamMuPositive.text} kN.m؛ Mu- = ${_beamMuNegative.text} kN.m؛ Vu = ${_beamVu.text} kN',
        _t(
          context,
          'حديد رئيسي ${result?.barCount ?? 0} Ø${_mainDiameter.toStringAsFixed(0)}؛ أتاري Ø${_stirrupDiameter.toStringAsFixed(0)}',
          'Main bars = ${result?.barCount ?? 0} Ø${_mainDiameter.toStringAsFixed(0)}; stirrups Ø${_stirrupDiameter.toStringAsFixed(0)}',
        ),
      ],
      steps: [
        if (result != null) ...[
          'd = h − cover − stirrup diameter − db/2 = ${_beamDepth.text} mm − ${_beamCover.text} mm − ${_stirrupDiameter.toStringAsFixed(0)} mm − ${(_mainDiameter / 2).toStringAsFixed(1)} mm = ${result.effectiveDepth.toStringAsFixed(1)} mm',
          _value(_beamFc) <= 28
              ? "β1 = 0.85 for f'c = ${_beamFc.text} MPa ≤ 28 MPa"
              : "β1 = max(0.65, 0.85 − 0.05(${_beamFc.text} MPa − 28 MPa)/7 MPa) = ${result.beta1.toStringAsFixed(3)}",
          "As,min = max(0.25√f'c/fy, 1.4/fy)bd = max(0.25√${_beamFc.text}/${_beamFy.text}, 1.4/${_beamFy.text}) × ${_beamWidth.text} mm × ${result.effectiveDepth.toStringAsFixed(1)} mm = ${result.minimumSteel.toStringAsFixed(1)} mm²",
          'As,provided = ${result.barCount} × π(${_mainDiameter.toStringAsFixed(0)} mm)²/4 = ${result.providedSteel.toStringAsFixed(1)} mm²',
          'a = As fy/(0.85 f′c b) = ${result.providedSteel.toStringAsFixed(1)} mm² × ${_beamFy.text} MPa/(0.85 × ${_beamFc.text} MPa × ${_beamWidth.text} mm) = ${blockDepth.toStringAsFixed(1)} mm',
          'φMn = ${_designProfile.flexurePhi.toStringAsFixed(2)} As fy(d − a/2) = ${_designProfile.flexurePhi.toStringAsFixed(2)} × ${result.providedSteel.toStringAsFixed(1)} mm² × ${_beamFy.text} MPa × (${result.effectiveDepth.toStringAsFixed(1)} − ${blockDepth.toStringAsFixed(1)}/2) mm / 10⁶ = ${phiNominalMoment.toStringAsFixed(2)} kN·m; Mu,governing = ${governingMoment.toStringAsFixed(2)} kN·m',
          "φVc = ${_designProfile.shearPhi.toStringAsFixed(2)} × 0.17√f'c b d/1000 = ${_designProfile.shearPhi.toStringAsFixed(2)} × 0.17√${_beamFc.text} × ${_beamWidth.text} mm × ${result.effectiveDepth.toStringAsFixed(1)} mm/1000 = ${result.phiVc.toStringAsFixed(1)} kN",
          if (result.shearSteelRequired > 0)
            'Av = 2 × π(${_stirrupDiameter.toStringAsFixed(0)} mm)²/4 = ${stirrupArea.toStringAsFixed(1)} mm²; s = Av fy d/Vs = ${stirrupArea.toStringAsFixed(1)} mm² × ${_beamFy.text} MPa × ${result.effectiveDepth.toStringAsFixed(1)} mm/(${result.shearSteelRequired.toStringAsFixed(2)} kN × 1000) = ${spacingByStrength.toStringAsFixed(1)} mm; provide ${result.stirrupSpacing.toStringAsFixed(0)} mm (maximum ${result.maximumStirrupSpacing.toStringAsFixed(0)} mm)'
          else
            'Vs = max(0, Vu/φ − Vc) = 0 kN; minimum shear reinforcement spacing limit = ${result.maximumStirrupSpacing.toStringAsFixed(0)} mm; provide ${result.stirrupSpacing.toStringAsFixed(0)} mm',
        ],
        _t(
          context,
          'd = h - الغطاء - قطر الأتاري - نصف قطر السيخ الرئيسي',
          'd = h - cover - stirrup diameter - main bar diameter / 2',
        ),
        _t(
          context,
          'β1 = 0.85 عندما f′c ≤ 28 MPa، وينخفض 0.05 لكل 7 MPa وبحد أدنى 0.65',
          'beta1 = 0.85 for fc <= 28 MPa, reduced by 0.05 per 7 MPa to a 0.65 minimum',
        ),
        _t(
          context,
          'As من φMn ≥ Mu؛ حيث Mn = As fy (d - a/2)، وa = As fy / (0.85 f′c b)، وφ = ${_designProfile.flexurePhi.toStringAsFixed(2)}',
          'As from phi Mn >= Mu, where Mn = As fy (d - a/2), a = As fy / (0.85 fc b), phi = ${_designProfile.flexurePhi.toStringAsFixed(2)}',
        ),
        _t(
          context,
          'As,min = max(0.25√f′c/fy, 1.4/fy)bd؛ تحقق من εt ≥ 0.005',
          'As,min = max(0.25 sqrt(fc)/fy, 1.4/fy) b d; check tension strain epsilon_t >= 0.005',
        ),
        _t(
          context,
          'φVc = ${_designProfile.shearPhi} × 0.17√f′c bd؛ Vs = Vu/φ - Vc؛ تُستخدم أتاري ذات رجلين مع مراعاة التباعد الأقصى',
          'phi Vc = ${_designProfile.shearPhi} * 0.17 sqrt(fc) b d; Vs = Vu/phi - Vc; provide two-leg stirrups within maximum spacing',
        ),
        _t(
          context,
          'الحد الأدنى للمسافة الصافية = الأكبر من قطر القضيب و25 mm؛ لم يُدرج شرط مقاس الركام',
          'Clear spacing check uses max(bar diameter, 25 mm); aggregate-size spacing check is not included',
        ),
      ],
      results: result == null
          ? [
              'Invalid inputs: enter positive dimensions and strengths and non-negative actions.',
            ]
          : [
              'd = ${result.effectiveDepth.toStringAsFixed(1)} mm; beta1 = ${result.beta1.toStringAsFixed(3)}',
              'As,req = ${result.requiredSteel.toStringAsFixed(1)} mm2; As,min = ${result.minimumSteel.toStringAsFixed(1)} mm2',
              'As,prov = ${result.providedSteel.toStringAsFixed(1)} mm2; bars = ${result.barCount} Ø${_mainDiameter.toStringAsFixed(0)}',
              'Clear spacing = ${result.clearSpacing.toStringAsFixed(1)} mm; epsilon_t = ${result.tensionStrain.toStringAsFixed(4)}',
              'phi Vc = ${result.phiVc.toStringAsFixed(1)} kN; stirrups Ø${_stirrupDiameter.toStringAsFixed(0)} @ ${result.stirrupSpacing.toStringAsFixed(0)} mm',
              'Flexure = ${result.flexurePass}; tension controlled = ${result.tensionControlled}; spacing = ${result.spacingPass}; shear = ${result.shearPass}',
            ],
    );
  }

  Future<void> _exportColumn(RcColumnDesignResult? result) => _export(
    title: _t(
      context,
      'تصميم الأعمدة الخرسانية المسلحة وفق الكود المختار',
      'Reinforced concrete column design to selected code',
    ),
    fileName: 'aci_318m_column_calculation_sheet.pdf',
    inputs: [
      _t(
        context,
        'المقطع = ${_circularColumn ? 'دائري D=${_columnWidth.text} mm' : '${_columnWidth.text} × ${_columnDepth.text} mm'}',
        'Section = ${_circularColumn ? 'circular D=${_columnWidth.text} mm' : '${_columnWidth.text} x ${_columnDepth.text} mm'}',
      ),
      'Pu = ${_columnPu.text} kN; fc = ${_columnFc.text} MPa; fy = ${_columnFy.text} MPa',
      'Mu = ${_columnMu.text} kN.m; cover = ${_columnCover.text} mm; transverse reinforcement = ${_spiralColumn ? 'spiral' : 'tied'}',
      _t(
        context,
        'قضبان طولية Ø${_columnBarDiameter.toStringAsFixed(0)}؛ كانات Ø${_columnTieDiameter.toStringAsFixed(0)}',
        'Longitudinal bars Ø${_columnBarDiameter.toStringAsFixed(0)}; ties Ø${_columnTieDiameter.toStringAsFixed(0)}',
      ),
    ],
    steps: [
      if (result != null) ...[
        'Ag = ${_circularColumn ? 'πD²/4' : 'bh'} = ${_circularColumn ? 'π × (${_columnWidth.text} mm)²/4' : '${_columnWidth.text} mm × ${_columnDepth.text} mm'} = ${result.grossArea.toStringAsFixed(0)} mm²',
        'Ast = ${result.barCount} × π(${_columnBarDiameter.toStringAsFixed(0)} mm)²/4 = ${result.steelArea.toStringAsFixed(0)} mm²; ρg = Ast/Ag = ${(result.reinforcementRatio * 100).toStringAsFixed(2)}%',
        "φPn,max = ${_spiralColumn ? '0.85' : '0.80'} × ${_columnPhi.toStringAsFixed(2)}[0.85f'c(Ag − Ast) + fyAst]/1000 = ${_spiralColumn ? '0.85' : '0.80'} × ${_columnPhi.toStringAsFixed(2)}[0.85 × ${_columnFc.text} MPa × (${result.grossArea.toStringAsFixed(0)} − ${result.steelArea.toStringAsFixed(0)}) mm² + ${_columnFy.text} MPa × ${result.steelArea.toStringAsFixed(0)} mm²]/1000 = ${result.designCapacity.toStringAsFixed(1)} kN",
        's_tie = min(least dimension, 16db, 48dt) = min(${_circularColumn ? _columnWidth.text : 'min(${_columnWidth.text}, ${_columnDepth.text})'} mm, 16 × ${_columnBarDiameter.toStringAsFixed(0)} mm, 48 × ${_columnTieDiameter.toStringAsFixed(0)} mm) = ${result.tieSpacing.toStringAsFixed(0)} mm',
      ],
      _t(
        context,
        'Ag = ${_circularColumn ? 'πD²/4' : 'bh'}؛ يشترط 0.01Ag ≤ Ast ≤ 0.08Ag',
        'Ag = ${_circularColumn ? 'pi D^2 / 4' : 'b h'}; require 0.01 Ag <= Ast <= 0.08 Ag',
      ),
      _t(
        context,
        'φPn,max = ${_spiralColumn ? '0.85' : '0.80'}φ[0.85f′c(Ag-Ast)+fyAst]؛ φ = ${_columnPhi.toStringAsFixed(2)}',
        'phi Pn,max = ${_spiralColumn ? '0.85' : '0.80'} phi [0.85 fc (Ag - Ast) + fy Ast], phi = ${_columnPhi.toStringAsFixed(2)}',
      ),
      _t(
        context,
        'الحد الأدنى للقضبان الطولية = ${_circularColumn ? 6 : 4}؛ تباعد الكانات ≤ الأصغر من 16db و48dt والبعد الأصغر',
        'Minimum longitudinal bars = ${_circularColumn ? 6 : 4}; tie spacing <= min(16 db, 48 dt, least dimension)',
      ),
      _t(
        context,
        'فحص الحمل المحوري لا يشمل تفاعل العزم والنحافة أو متطلبات التفاصيل الزلزالية.',
        'This axial check does not include moment interaction, slenderness, or seismic detailing checks.',
      ),
    ],
    results: result == null
        ? [
            'Invalid inputs: enter positive dimensions and strengths and non-negative Pu.',
          ]
        : [
            'Ag = ${result.grossArea.toStringAsFixed(0)} mm2; Ast = ${result.steelArea.toStringAsFixed(0)} mm2',
            'rho_g = ${(result.reinforcementRatio * 100).toStringAsFixed(2)}%',
            'phi Pn,max = ${result.designCapacity.toStringAsFixed(1)} kN; Pu = ${_columnPu.text} kN',
            'Provide ${result.barCount} Ø${_columnBarDiameter.toStringAsFixed(0)}; ties Ø${_columnTieDiameter.toStringAsFixed(0)} @ ${result.tieSpacing.toStringAsFixed(0)} mm',
            'Axial capacity and longitudinal ratio check = ${result.pass}',
          ],
  );

  Future<void> _exportSlab(RcSlabDesignResult? result) {
    const thicknessRatios = [20, 24, 28, 10];
    const positiveMomentCoefficients = [1 / 8, 1 / 14, 1 / 16, 0.0];
    const negativeMomentCoefficients = [0.0, 1 / 9, 1 / 11, 1 / 2];
    final minimumThicknessRatio = thicknessRatios[_slabSupport];
    final positiveCoefficient = positiveMomentCoefficients[_slabSupport];
    final negativeCoefficient = negativeMomentCoefficients[_slabSupport];
    final fc = _value(_slabFc);
    final fy = _value(_slabFy);
    final coefficient = 0.85 * fc * 1000;
    final d = result?.effectiveDepth ?? 0;
    final minimumSteel = result == null
        ? 0.0
        : math.max(0.25 * math.sqrt(fc) / fy, 1.4 / fy) * 1000 * d;

    double requiredSteel(double moment) {
      if (result == null || moment == 0) return 0;
      final discriminant =
          d * d - 2 * moment * 1e6 / (_designProfile.flexurePhi * coefficient);
      return discriminant >= 0
          ? coefficient / fy * (d - math.sqrt(discriminant))
          : double.infinity;
    }

    final positiveRequiredSteel = requiredSteel(result?.positiveMoment ?? 0);
    final negativeRequiredSteel = requiredSteel(result?.negativeMoment ?? 0);
    return _export(
      title: _t(
        context,
        'تصميم البلاطات أحادية الاتجاه وفق ACI 318M',
        'ACI 318M one-way reinforced concrete slab design',
      ),
      fileName: 'aci_318m_slab_calculation_sheet.pdf',
      inputs: [
        _t(
          context,
          'L = ${_slabSpan.text} m؛ حالة الاستناد = ${_slabSupport + 1}؛ h = ${_slabThickness.text} mm',
          'L = ${_slabSpan.text} m; support case = ${_slabSupport + 1}; h = ${_slabThickness.text} mm',
        ),
        _t(
          context,
          'الغطاء = ${_slabCover.text} mm؛ حديد رئيسي Ø${_slabMainDiameter.toStringAsFixed(0)}؛ حديد توزيع Ø${_slabDistributionDiameter.toStringAsFixed(0)}',
          'Cover = ${_slabCover.text} mm; main bar Ø${_slabMainDiameter.toStringAsFixed(0)}; distribution bar Ø${_slabDistributionDiameter.toStringAsFixed(0)}',
        ),
        'wD = ${_slabDead.text} kN/m2؛ wL = ${_slabLive.text} kN/m2',
        "f'c = ${_slabFc.text} MPa؛ fy = ${_slabFy.text} MPa",
      ],
      steps: [
        if (result != null) ...[
          'h,min = L×1000/$minimumThicknessRatio = ${_slabSpan.text} m × 1000/$minimumThicknessRatio = ${result.minimumThickness.toStringAsFixed(0)} mm',
          'wu = ${_designProfile.deadLoadFactor.toStringAsFixed(1)}wD + ${_designProfile.liveLoadFactor.toStringAsFixed(1)}wL = ${_designProfile.deadLoadFactor.toStringAsFixed(1)} × ${_slabDead.text} kN/m² + ${_designProfile.liveLoadFactor.toStringAsFixed(1)} × ${_slabLive.text} kN/m² = ${result.factoredLoad.toStringAsFixed(2)} kN/m²',
          'Mu+ = wuL² × ${positiveCoefficient.toStringAsFixed(4)} = ${result.factoredLoad.toStringAsFixed(2)} kN/m² × (${_slabSpan.text} m)² × ${positiveCoefficient.toStringAsFixed(4)} = ${result.positiveMoment.toStringAsFixed(2)} kN·m/m',
          'Mu− = wuL² × C− = ${result.factoredLoad.toStringAsFixed(2)} kN/m² × (${_slabSpan.text} m)² × ${negativeCoefficient.toStringAsFixed(4)} = ${result.negativeMoment.toStringAsFixed(2)} kN·m/m',
          'd = h − cover − db/2 = ${_slabThickness.text} mm − ${_slabCover.text} mm − ${(_slabMainDiameter / 2).toStringAsFixed(1)} mm = ${result.effectiveDepth.toStringAsFixed(1)} mm',
          "As,min = max(0.25√f'c/fy, 1.4/fy)bd = max(0.25√${_slabFc.text}/${_slabFy.text}, 1.4/${_slabFy.text}) × 1000 mm × ${result.effectiveDepth.toStringAsFixed(1)} mm = ${minimumSteel.toStringAsFixed(1)} mm²/m",
          "As,req+ = (0.85f'c b/fy)[d − √(d² − 2Mu+×10⁶/(${_designProfile.flexurePhi.toStringAsFixed(2)}×0.85f'c b))] = ${positiveRequiredSteel.toStringAsFixed(1)} mm²/m; provide max(As,req+, As,min) = ${result.mainSteel.toStringAsFixed(1)} mm²/m",
          "As,req− = (0.85f'c b/fy)[d − √(d² − 2Mu−×10⁶/(${_designProfile.flexurePhi.toStringAsFixed(2)}×0.85f'c b))] = ${negativeRequiredSteel.toStringAsFixed(1)} mm²/m; provide max(As,req−, As,min) = ${result.supportSteel.toStringAsFixed(1)} mm²/m",
          'As,temp = 0.0018bh = 0.0018 × 1000 mm × ${_slabThickness.text} mm = ${result.temperatureSteel.toStringAsFixed(1)} mm²/m',
        ],
        _t(
          context,
          'نسب السماكة الدنيا للبلاطات عادية الوزن وfy=420 MPa: L/20 وL/24 وL/28 وL/10',
          'Minimum thickness ratios used for normal-weight, fy=420 MPa slabs: L/20, L/24, L/28, L/10',
        ),
        _t(
          context,
          'wu = ${_designProfile.deadLoadFactor}wD + ${_designProfile.liveLoadFactor}wL؛ معاملات العزم الموجب الأولية: 1/8 و1/14 و1/16 و0؛ عزم الكابولي السالب: 1/2',
          'wu = ${_designProfile.deadLoadFactor} wD + ${_designProfile.liveLoadFactor} wL; preliminary positive moment coefficients: 1/8, 1/14, 1/16, 0; cantilever negative moment: 1/2',
        ),
        _t(
          context,
          'للاستمرار: معاملات العزم السالب عند المسند 1/9 للاستمرار من جهة و1/11 للاستمرار من جهتين؛ يجب تأكيد انطباق الفرضيات وأطوال الفضاءات.',
          'For continuous cases, preliminary negative support moments use 1/9 (one end continuous) or 1/11 (both ends); confirm applicability and actual span conditions.',
        ),
        _t(
          context,
          'يُحسب As من φMn ≥ Mu مع a = As fy/(0.85f′c b)، بعرض شريحة b=1000 mm وφ=0.90',
          'Calculate As from phi Mn >= Mu with a = As fy/(0.85 fc b), using b=1000 mm and phi=0.90',
        ),
        _t(
          context,
          'حديد الانكماش والحرارة = 0.0018bh عند fy=420 MPa؛ حدود التباعد 3h/5h و450 mm',
          'Shrinkage/temperature steel = 0.0018 b h for fy=420 MPa; spacing caps are 3h/5h and 450 mm',
        ),
        _t(
          context,
          'معاملات البلاطة المستمرة تقديرية أولية؛ يتطلب التصميم النهائي أطوال البحور الفعلية ونمط الأحمال والتفاصيل الكودية.',
          'Continuous-slab coefficients are preliminary approximations; final design needs the actual spans, load pattern, and code detailing.',
        ),
      ],
      results: result == null
          ? [
              'Invalid inputs: enter positive span, thickness, and material strengths and non-negative loads.',
            ]
          : [
              'h,min = ${result.minimumThickness.toStringAsFixed(0)} mm; provided h = ${result.providedThickness.toStringAsFixed(0)} mm; check = ${result.thicknessPass}',
              'wu = ${result.factoredLoad.toStringAsFixed(2)} kN/m2; Mu = ${result.designMoment.toStringAsFixed(2)} kN.m/m',
              'd = ${result.effectiveDepth.toStringAsFixed(1)} mm; As,main = ${result.mainSteel.toStringAsFixed(1)} mm2/m',
              'Mu+ = ${result.positiveMoment.toStringAsFixed(2)} kN.m/m; Mu- = ${result.negativeMoment.toStringAsFixed(2)} kN.m/m',
              'Main bars: Ø${_slabMainDiameter.toStringAsFixed(0)} @ ${result.mainBarSpacing.toStringAsFixed(0)} mm c/c',
              'Support top bars: Ø${_slabMainDiameter.toStringAsFixed(0)} @ ${result.supportBarSpacing.toStringAsFixed(0)} mm c/c; As,support = ${result.supportSteel.toStringAsFixed(1)} mm2/m',
              'As,temp = ${result.temperatureSteel.toStringAsFixed(1)} mm2/m; Ø${_slabDistributionDiameter.toStringAsFixed(0)} @ ${result.temperatureBarSpacing.toStringAsFixed(0)} mm c/c',
            ],
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    initialIndex: widget.initialTabIndex.clamp(0, 2),
    child: Builder(
      builder: (context) => LabPage(
        eyebrow: _t(context, 'المرحلتان الثالثة والرابعة', 'Stages 3 and 4'),
        title: _t(
          context,
          'مصمم الخرسانة المسلحة (RC Design — ACI 318M)',
          'Reinforced Concrete Design (ACI 318M)',
        ),
        description: _t(
          context,
          'صمم العتبات والأعمدة والبلاطات وفق ACI 318M.',
          'Design beams, columns, and slabs to ACI 318M.',
        ),
        icon: Icons.foundation_rounded,
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  WorkspaceActions(
                    tool: 'aci_design',
                    data: _workspace,
                    onImport: _applyWorkspace,
                    isArabic: context.isBeamArabic,
                  ),
                  if (widget.onOpen3d != null)
                    OutlinedButton.icon(
                      onPressed: () => widget.onOpen3d?.call(
                        _workspace,
                        DefaultTabController.of(context).index,
                      ),
                      icon: const Icon(Icons.view_in_ar_rounded),
                      label: Text(
                        _t(
                          context,
                          'عرض التسليح ثلاثي الأبعاد',
                          'Open 3D rebar viewer',
                        ),
                      ),
                    ),
                  if (widget.onOpenFooting != null)
                    OutlinedButton.icon(
                      onPressed: widget.onOpenFooting,
                      icon: const Icon(Icons.foundation_rounded),
                      label: Text(
                        _t(
                          context,
                          'تصميم الأسس المنفصلة والمشتركة',
                          'Footing Design · ACI 318M / SBC 304',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _codeProfileSelector(),
            const SizedBox(height: 10),
            TabBar(
              isScrollable: true,
              onTap: (index) {
                final tabs = DefaultTabController.of(context);
                final arabic = switch (index) {
                  0 => 'تصميم العتبات',
                  1 => 'تصميم الأعمدة القصيرة',
                  _ => 'تصميم البلاطات باتجاه واحد',
                };
                final english = switch (index) {
                  0 => 'Beam Design',
                  1 => 'Short Column Design',
                  _ => 'One-Way Slab Design',
                };
                widget.onNavigation?.call(
                  arabic,
                  english,
                  index,
                  () => tabs.animateTo(index),
                );
              },
              tabs: [
                Tab(
                  text: _t(
                    context,
                    'العتبات · Flexure & Shear',
                    'Beams · Flexure & Shear',
                  ),
                ),
                Tab(text: _t(context, 'الأعمدة القصيرة', 'Short Columns')),
                Tab(text: _t(context, 'البلاطات باتجاه واحد', 'One-Way Slabs')),
              ],
            ),
            SizedBox(
              height: 1100,
              child: TabBarView(
                children: [_beamTab(), _columnTab(), _slabTab()],
              ),
            ),
            const SizedBox(height: 12),
            const IraqiSeismicReferenceCard(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
  );

  Widget _codeProfileSelector() => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t(
            context,
            'مرجع التصميم ومعاملات الأمان',
            'Design code and safety factors',
          ),
          icon: Icons.rule_folder_rounded,
        ),
        const SizedBox(height: 10),
        SegmentedButton<RcDesignCode>(
          segments: [
            ButtonSegment(
              value: RcDesignCode.aci318m,
              label: Text(_t(context, 'ACI 318M', 'ACI 318M')),
            ),
            ButtonSegment(
              value: RcDesignCode.iraqiSbc304,
              label: Text(
                _t(
                  context,
                  'المدونة العراقية SBC 304 / IQS',
                  'Iraqi SBC 304 / IQS',
                ),
              ),
            ),
          ],
          selected: {_designCode},
          showSelectedIcon: false,
          onSelectionChanged: (selection) =>
              setState(() => _designCode = selection.first),
        ),
        const SizedBox(height: 8),
        Text(
          _t(
            context,
            'تركيبة البلاطات: ${_designProfile.deadLoadFactor.toStringAsFixed(1)}D + ${_designProfile.liveLoadFactor.toStringAsFixed(1)}L · معاملات المقاومة: φflex = ${_designProfile.flexurePhi.toStringAsFixed(2)}، φshear = ${_designProfile.shearPhi.toStringAsFixed(2)}، φcolumn = ${_designProfile.columnPhi.toStringAsFixed(2)}',
            'Slab load combination: ${_designProfile.deadLoadFactor.toStringAsFixed(1)}D + ${_designProfile.liveLoadFactor.toStringAsFixed(1)}L · Strength factors: φflex = ${_designProfile.flexurePhi.toStringAsFixed(2)}, φshear = ${_designProfile.shearPhi.toStringAsFixed(2)}, φcolumn = ${_designProfile.columnPhi.toStringAsFixed(2)}',
          ),
          style: TextStyle(color: LabColors.muted, fontSize: 11),
        ),
        if (_designCode == RcDesignCode.iraqiSbc304)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _t(
                context,
                'معاملات الأحمال العراقية مضبوطة على 1.4D + 1.7L حسب الخيار المطلوب؛ تحقّق من إصدار المدونة والملاحق المحلية المعتمدة للمشروع.',
                'Iraqi load factors use the requested 1.4D + 1.7L option; verify the adopted code edition and local amendments for the project.',
              ),
              style: TextStyle(color: LabColors.amber, fontSize: 10),
            ),
          ),
      ],
    ),
  );

  Widget _beamTab() {
    final result = _beamResult;
    final b = _value(_beamWidth);
    final h = _value(_beamDepth);
    final cover = _value(_beamCover);
    final d = h - cover - _stirrupDiameter - _mainDiameter / 2;
    return _tabScroll(
      children: [
        _inputCard(
          title: _t(context, 'مدخلات العتبة', 'Beam inputs'),
          children: [
            _field(
              _beamWidth,
              _t(context, 'عرض العتبة b', 'Beam width b'),
              'mm',
            ),
            _field(
              _beamDepth,
              _t(context, 'العمق الكلي h', 'Total depth h'),
              'mm',
            ),
            _field(
              _beamCover,
              _t(context, 'الغطاء الخرساني', 'Concrete cover'),
              'mm',
            ),
            _field(
              _beamFc,
              _t(context, "مقاومة الخرسانة f'c", "Concrete strength f'c"),
              'MPa',
            ),
            _field(
              _beamFy,
              _t(context, 'إجهاد خضوع الحديد fy', 'Steel yield strength fy'),
              'MPa',
            ),
            _field(
              _beamMuPositive,
              _t(context, 'العزم الموجب Mu+', 'Positive moment Mu+'),
              'kN.m',
              key: const ValueKey('aci-mu-positive'),
            ),
            _field(
              _beamMuNegative,
              _t(context, 'العزم السالب Mu-', 'Negative moment Mu-'),
              'kN.m',
              key: const ValueKey('aci-mu-negative'),
            ),
            _field(
              _beamVu,
              _t(context, 'قوة القص Vu', 'Design shear Vu'),
              'kN',
              key: const ValueKey('aci-vu'),
            ),
            _selector<double>(
              label: _t(context, 'قطر التسليح الرئيسي', 'Main bar diameter'),
              value: _mainDiameter,
              values: const [12, 16, 20, 25],
              onChanged: (value) => setState(() => _mainDiameter = value),
            ),
            _selector<double>(
              label: _t(context, 'قطر الاتاري', 'Stirrup diameter'),
              value: _stirrupDiameter,
              values: const [8, 10, 12],
              onChanged: (value) => setState(() => _stirrupDiameter = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _sectionCard(
          title: _t(
            context,
            'المقطع الهندسي والتسليح',
            'Section and reinforcement',
          ),
          child: Column(
            children: [
              SizedBox(
                height: 250,
                width: double.infinity,
                child: CustomPaint(
                  key: const ValueKey('rc-beam-cross-section'),
                  painter: _RcBeamSectionPainter(
                    width: b,
                    depth: h,
                    cover: cover,
                    tieDiameter: _stirrupDiameter,
                    barDiameter: _mainDiameter,
                    barCount: result?.barCount ?? 2,
                  ),
                ),
              ),
              Text(
                result == null
                    ? _t(
                        context,
                        'أدخل مدخلات صحيحة لإظهار نتائج التصميم.',
                        'Enter valid inputs to calculate the section.',
                      )
                    : '${result.barCount} Ø ${_mainDiameter.toStringAsFixed(0)} mm · As = ${result.providedSteel.toStringAsFixed(0)} mm²',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LabColors.teal,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (result != null)
                Text(
                  '${_t(context, 'العمق الفعال d', 'Effective depth d')} = ${d.toStringAsFixed(1)} mm',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: LabColors.muted),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          title: _t(
            context,
            'فحوصات الانحناء والقص',
            'Flexure and shear checks',
          ),
          child: result == null
              ? _invalidText()
              : Column(
                  children: [
                    _resultRow('β1', result.beta1.toStringAsFixed(3)),
                    _resultRow(
                      'As,req / As,min',
                      '${result.requiredSteel.toStringAsFixed(1)} / ${result.minimumSteel.toStringAsFixed(1)} mm²',
                    ),
                    _resultRow(
                      'As,provided',
                      '${result.providedSteel.toStringAsFixed(1)} mm²',
                    ),
                    _resultRow(
                      _t(
                        context,
                        'المسافة الصافية بين القضبان',
                        'Clear spacing',
                      ),
                      '${result.clearSpacing.toStringAsFixed(1)} mm · ${_pass(result.spacingPass)}',
                    ),
                    _resultRow(
                      'εt ≥ 0.005',
                      '${result.tensionStrain.toStringAsFixed(4)} · ${_pass(result.tensionControlled)}',
                    ),
                    if (!result.tensionControlled)
                      _warning(
                        _t(
                          context,
                          'المقطع ليس محكوماً بالشد؛ زد العمق أو أعد التصميم مع تسليح انضغاط.',
                          'Not tension-controlled; increase depth or redesign with compression reinforcement.',
                        ),
                      ),
                    _resultRow('φVc', '${result.phiVc.toStringAsFixed(1)} kN'),
                    _resultRow(
                      _t(context, 'الأتاري', 'Stirrups'),
                      '2-leg Ø${_stirrupDiameter.toStringAsFixed(0)} @ ${result.stirrupSpacing.toStringAsFixed(0)} mm (max ${result.maximumStirrupSpacing.toStringAsFixed(0)} mm)',
                    ),
                    _resultRow(
                      _t(context, 'الانحناء / القص', 'Flexure / shear'),
                      '${_pass(result.flexurePass)} / ${_pass(result.shearPass)}',
                    ),
                    if (!result.flexurePass ||
                        !result.shearPass ||
                        !result.spacingPass)
                      _warning(
                        _t(
                          context,
                          'المقطع لا يحقق فحصاً واحداً أو أكثر؛ راجع الأبعاد والتسليح والأحمال.',
                          'One or more checks fail; revise section dimensions, reinforcement, or actions.',
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        _exportButton(() => _exportBeam(result)),
        _disclaimer(),
      ],
    );
  }

  Widget _columnTab() {
    final result = _columnResult;
    return _tabScroll(
      children: [
        _inputCard(
          title: _t(
            context,
            'مدخلات العمود الخرساني المسلح',
            'Reinforced concrete column inputs',
          ),
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(_t(context, 'مستطيل b × h', 'Rectangular b × h')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(_t(context, 'دائري D', 'Circular D')),
                ),
              ],
              selected: {_circularColumn},
              onSelectionChanged: (value) =>
                  setState(() => _circularColumn = value.first),
            ),
            _field(
              _columnWidth,
              _circularColumn
                  ? _t(context, 'القطر D', 'Diameter D')
                  : _t(context, 'العرض b', 'Width b'),
              'mm',
            ),
            if (!_circularColumn)
              _field(_columnDepth, _t(context, 'العمق h', 'Depth h'), 'mm'),
            _field(
              _columnPu,
              _t(context, 'الحمل المحوري Pu', 'Axial load Pu'),
              'kN',
            ),
            _field(
              _columnMu,
              _t(context, 'العزم المطبق Mu', 'Applied moment Mu'),
              'kN·m',
            ),
            _field(
              _columnCover,
              _t(context, 'الغطاء الخرساني', 'Concrete cover'),
              'mm',
            ),
            SizedBox(
              width: 220,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(_t(context, 'كانات', 'Tied')),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(_t(context, 'حلزوني', 'Spiral')),
                  ),
                ],
                selected: {_spiralColumn},
                showSelectedIcon: false,
                onSelectionChanged: (value) =>
                    setState(() => _spiralColumn = value.first),
              ),
            ),
            _field(
              _columnFc,
              _t(context, "مقاومة الخرسانة f'c", "Concrete strength f'c"),
              'MPa',
            ),
            _field(
              _columnFy,
              _t(context, 'إجهاد خضوع الحديد fy', 'Steel yield strength fy'),
              'MPa',
            ),
            _selector<double>(
              label: _t(
                context,
                'قطر القضيب الطولي',
                'Longitudinal bar diameter',
              ),
              value: _columnBarDiameter,
              values: const [12, 16, 20, 25, 32],
              onChanged: (value) => setState(() => _columnBarDiameter = value),
            ),
            _selector<double>(
              label: _t(context, 'قطر الكانة', 'Tie diameter'),
              value: _columnTieDiameter,
              values: const [8, 10, 12],
              onChanged: (value) => setState(() => _columnTieDiameter = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _sectionCard(
          title: _t(context, 'نتائج التصميم المحوري', 'Axial design results'),
          child: result == null
              ? _invalidText()
              : Column(
                  children: [
                    _resultRow(
                      'Ag / Ast',
                      '${result.grossArea.toStringAsFixed(0)} / ${result.steelArea.toStringAsFixed(0)} mm²',
                    ),
                    _resultRow(
                      'ρg (1%–8%)',
                      '${(result.reinforcementRatio * 100).toStringAsFixed(2)}% · ${_pass(result.reinforcementRatio >= .01 && result.reinforcementRatio <= .08)}',
                    ),
                    _resultRow(
                      'φPn,max',
                      '${result.designCapacity.toStringAsFixed(1)} kN',
                    ),
                    _resultRow(
                      _t(context, 'القضبان الطولية', 'Longitudinal bars'),
                      '${result.barCount} Ø${_columnBarDiameter.toStringAsFixed(0)} mm (min ${_circularColumn ? 6 : 4})',
                    ),
                    _resultRow(
                      _t(context, 'تباعد الكانات', 'Tie spacing'),
                      'Ø${_columnTieDiameter.toStringAsFixed(0)} @ ${result.tieSpacing.toStringAsFixed(0)} mm max',
                    ),
                    _resultRow(
                      'Pu ≤ φPn,max',
                      '${_value(_columnPu).toStringAsFixed(1)} ≤ ${result.designCapacity.toStringAsFixed(1)} kN · ${_pass(result.pass)}',
                    ),
                    if (!result.pass)
                      _warning(
                        _t(
                          context,
                          'العمود لا يحقق سعة الحمل المحوري أو حدود نسبة التسليح.',
                          'Column capacity or longitudinal reinforcement ratio does not pass.',
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        if (!_circularColumn && result != null)
          ColumnPmInteractionDiagram(
            width: _value(_columnWidth),
            depth: _value(_columnDepth),
            cover: _value(_columnCover),
            tieDiameter: _columnTieDiameter,
            barDiameter: _columnBarDiameter,
            barCount: result.barCount,
            fc: _value(_columnFc),
            fy: _value(_columnFy),
            pu: _value(_columnPu),
            mu: _value(_columnMu).abs(),
            reinforcement: _spiralColumn
                ? ColumnTransverseReinforcement.spiral
                : ColumnTransverseReinforcement.tied,
            code: _designCode,
          )
        else if (_circularColumn)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              _t(
                context,
                'مخطط P-M التفاعلي متاح حاليًا للمقاطع المستطيلة.',
                'The interactive P-M diagram currently supports rectangular sections.',
              ),
              style: TextStyle(color: LabColors.muted, fontSize: 11),
            ),
          ),
        const SizedBox(height: 10),
        _exportButton(() => _exportColumn(result)),
        _disclaimer(),
      ],
    );
  }

  Widget _slabTab() {
    final result = _slabResult;
    const supportLabelsAr = [
      'بسيطة الاستناد',
      'استمرار من جهة',
      'استمرار من جهتين',
      'كابولية',
    ];
    const supportLabelsEn = [
      'Simply supported',
      'Continuous at one end',
      'Continuous at both ends',
      'Cantilever',
    ];
    final supportLabel = context.isBeamArabic
        ? supportLabelsAr[_slabSupport]
        : supportLabelsEn[_slabSupport];
    return _tabScroll(
      children: [
        _inputCard(
          title: _t(
            context,
            'مدخلات البلاطة أحادية الاتجاه',
            'One-way slab inputs',
          ),
          children: [
            _field(
              _slabSpan,
              _t(context, 'طول الفضاء L', 'Span length L'),
              'm',
            ),
            _field(
              _slabThickness,
              _t(context, 'السماكة الكلية h', 'Total thickness h'),
              'mm',
            ),
            SizedBox(
              width: 250,
              child: DropdownButtonFormField<int>(
                initialValue: _slabSupport,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: _t(context, 'حالة الاستناد', 'Support condition'),
                ),
                items: List.generate(
                  4,
                  (index) => DropdownMenuItem(
                    value: index,
                    child: Text(
                      context.isBeamArabic
                          ? supportLabelsAr[index]
                          : supportLabelsEn[index],
                    ),
                  ),
                ),
                onChanged: (value) => setState(() => _slabSupport = value ?? 0),
              ),
            ),
            _field(
              _slabDead,
              _t(context, 'الحمل الميت wD', 'Dead load wD'),
              'kN/m²',
            ),
            _field(
              _slabLive,
              _t(context, 'الحمل الحي wL', 'Live load wL'),
              'kN/m²',
            ),
            _field(
              _slabFc,
              _t(context, "مقاومة الخرسانة f'c", "Concrete strength f'c"),
              'MPa',
            ),
            _field(
              _slabFy,
              _t(context, 'إجهاد خضوع الحديد fy', 'Steel yield strength fy'),
              'MPa',
            ),
            _field(
              _slabCover,
              _t(context, 'الغطاء الخرساني', 'Concrete cover'),
              'mm',
            ),
            _selector<double>(
              label: _t(context, 'قطر الحديد الرئيسي', 'Main bar diameter'),
              value: _slabMainDiameter,
              values: const [10, 12, 16, 20],
              onChanged: (value) => setState(() => _slabMainDiameter = value),
            ),
            _selector<double>(
              label: _t(
                context,
                'قطر حديد التوزيع',
                'Distribution bar diameter',
              ),
              value: _slabDistributionDiameter,
              values: const [8, 10, 12],
              onChanged: (value) =>
                  setState(() => _slabDistributionDiameter = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _sectionCard(
          title: _t(context, 'التسليح والتدقيق', 'Reinforcement and checks'),
          child: result == null
              ? _invalidText()
              : Column(
                  children: [
                    _resultRow(
                      _t(context, 'حالة الاستناد', 'Support case'),
                      supportLabel,
                    ),
                    _resultRow(
                      'h,min (ACI Table 7.3.1.1)',
                      '${result.minimumThickness.toStringAsFixed(0)} mm · ${_pass(result.thicknessPass)}',
                    ),
                    _resultRow(
                      'wu = ${_designProfile.deadLoadFactor}wD + ${_designProfile.liveLoadFactor}wL',
                      '${result.factoredLoad.toStringAsFixed(2)} kN/m²',
                    ),
                    _resultRow(
                      'Mu',
                      '${result.designMoment.toStringAsFixed(2)} kN.m/m',
                    ),
                    _resultRow(
                      'Mu+ / Mu-',
                      '${result.positiveMoment.toStringAsFixed(2)} / ${result.negativeMoment.toStringAsFixed(2)} kN.m/m',
                    ),
                    _resultRow(
                      _t(context, 'حديد منتصف البحر', 'Positive-span steel'),
                      'As = ${result.mainSteel.toStringAsFixed(0)} mm²/m',
                    ),
                    _resultRow(
                      _t(context, 'التسليح الرئيسي', 'Main reinforcement'),
                      'Ø${_slabMainDiameter.toStringAsFixed(0)} @ ${result.mainBarSpacing.toStringAsFixed(0)} mm c/c',
                    ),
                    _resultRow(
                      _t(context, 'حديد علوي عند المسند', 'Support top steel'),
                      'As = ${result.supportSteel.toStringAsFixed(0)} mm²/m',
                    ),
                    _resultRow(
                      _t(context, 'تسليح المسند', 'Support reinforcement'),
                      'Ø${_slabMainDiameter.toStringAsFixed(0)} @ ${result.supportBarSpacing.toStringAsFixed(0)} mm c/c',
                    ),
                    _resultRow(
                      _t(
                        context,
                        'حديد الانكماش والحرارة',
                        'Temperature steel',
                      ),
                      'As = ${result.temperatureSteel.toStringAsFixed(0)} mm²/m',
                    ),
                    _resultRow(
                      _t(context, 'حديد التوزيع', 'Distribution'),
                      'Ø${_slabDistributionDiameter.toStringAsFixed(0)} @ ${result.temperatureBarSpacing.toStringAsFixed(0)} mm c/c',
                    ),
                    if (!result.thicknessPass)
                      _warning(
                        _t(
                          context,
                          'السماكة أقل من الحد الأدنى؛ زد h قبل اعتماد التصميم.',
                          'Thickness is below the minimum; increase h before accepting the design.',
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        _exportButton(() => _exportSlab(result)),
        _disclaimer(),
      ],
    );
  }

  Widget _tabScroll({required List<Widget> children}) => SingleChildScrollView(
    physics: const ClampingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    padding: const EdgeInsets.only(top: 12, bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _inputCard({required String title, required List<Widget> children}) =>
      _sectionCard(
        title: title,
        child: Wrap(spacing: 10, runSpacing: 10, children: children),
      );

  Widget _sectionCard({required String title, required Widget child}) =>
      LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabSectionTitle(title: title, icon: Icons.tune_rounded),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );

  Widget _field(
    TextEditingController controller,
    String label,
    String unit, {
    Key? key,
  }) => SizedBox(
    width: 210,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        key: key,
        controller: controller,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          suffixIcon: clearFieldButton(controller, () => setState(() {})),
        ),
      ),
    ),
  );

  Widget _selector<T extends num>({
    required String label,
    required T value,
    required List<T> values,
    required ValueChanged<T> onChanged,
  }) => SizedBox(
    width: 210,
    child: DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: values
          .map(
            (diameter) => DropdownMenuItem<T>(
              value: diameter,
              child: LtrText('Ø${diameter.toString()} mm'),
            ),
          )
          .toList(),
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    ),
  );

  Widget _resultRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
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
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _pass(bool passed) => Text(
    passed ? _t(context, 'مقبول', 'PASS') : _t(context, 'غير مقبول', 'FAIL'),
    style: TextStyle(
      color: passed ? LabColors.teal : LabColors.red,
      fontWeight: FontWeight.bold,
    ),
  );

  Widget _warning(String message) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(message, style: TextStyle(color: LabColors.amber)),
  );

  Widget _invalidText() => Text(
    _t(
      context,
      'أدخل قيماً موجبة صالحة للأبعاد والمواد، وأحمالاً/قوى غير سالبة.',
      'Enter valid positive dimensions and material strengths, with non-negative actions.',
    ),
    style: TextStyle(color: LabColors.red),
  );

  Widget _exportButton(VoidCallback onPressed) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: LabColors.teal,
        foregroundColor: LabColors.background,
      ),
      icon: const Icon(Icons.picture_as_pdf_rounded),
      label: Text(
        context.beamText(
          'تصدير نوتة حسابية رسمية',
          'Export Calculation Sheet (PDF)',
        ),
      ),
    ),
  );

  Widget _disclaimer() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      _t(
        context,
        'ملاحظة: هذه أداة تعليمية للتصميم الأولي وليست بديلاً عن مراجعة المهندس الإنشائي للنص الكامل لـ ACI 318M، متطلبات الزلازل، التثبيت، والتفاصيل.',
        'Note: Educational preliminary design only; not a substitute for a licensed structural engineer reviewing the full ACI 318M provisions, seismic demands, development, and detailing.',
      ),
      style: TextStyle(color: LabColors.muted, fontSize: 11),
    ),
  );
}

class _RcBeamSectionPainter extends CustomPainter {
  const _RcBeamSectionPainter({
    required this.width,
    required this.depth,
    required this.cover,
    required this.tieDiameter,
    required this.barDiameter,
    required this.barCount,
  });

  final double width;
  final double depth;
  final double cover;
  final double tieDiameter;
  final double barDiameter;
  final int barCount;

  @override
  void paint(Canvas canvas, Size size) {
    final valid = width > 0 && depth > 0 && cover >= 0;
    final color = LabColors.teal;
    final concretePaint = Paint()
      ..color = LabColors.surfaceRaised
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final tiePaint = Paint()
      ..color = LabColors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final barPaint = Paint()..color = LabColors.red;
    final sectionWidth = valid ? width : 300.0;
    final sectionDepth = valid ? depth : 600.0;
    final scale = math.min(
      (size.width - 80) / sectionWidth,
      (size.height - 65) / sectionDepth,
    );
    final rectWidth = sectionWidth * scale;
    final rectHeight = sectionDepth * scale;
    final left = (size.width - rectWidth) / 2;
    final top = (size.height - rectHeight) / 2;
    final rect = Rect.fromLTWH(left, top, rectWidth, rectHeight);
    canvas.drawRect(rect, concretePaint);
    canvas.drawRect(rect, borderPaint);
    final inset = (cover + tieDiameter / 2) * scale;
    final tieRect = rect.deflate(inset);
    if (tieRect.width > 0 && tieRect.height > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(tieRect, const Radius.circular(4)),
        tiePaint,
      );
    }
    final count = barCount.clamp(2, 10);
    final radius = math.max(4.0, math.min(8.0, barDiameter * scale / 2));
    final y =
        top + rectHeight - (cover + tieDiameter + barDiameter / 2) * scale;
    for (var index = 0; index < count; index++) {
      final fraction = count == 1 ? .5 : index / (count - 1);
      final x =
          left +
          inset +
          radius +
          fraction * math.max(0, tieRect.width - 2 * radius);
      canvas.drawCircle(Offset(x, y), radius, barPaint);
    }
    _paintLabel(
      canvas,
      'b = ${width.toStringAsFixed(0)} mm',
      Offset(left, top - 8),
      color,
    );
    _paintLabel(
      canvas,
      'h = ${depth.toStringAsFixed(0)} mm',
      Offset(left + rectWidth + 8, top + rectHeight / 2),
      color,
    );
    _paintLabel(
      canvas,
      'Ø$barDiameter  ×  $count',
      Offset(left, top + rectHeight + 20),
      color,
    );
  }

  void _paintLabel(Canvas canvas, String text, Offset offset, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _RcBeamSectionPainter oldDelegate) =>
      width != oldDelegate.width ||
      depth != oldDelegate.depth ||
      cover != oldDelegate.cover ||
      tieDiameter != oldDelegate.tieDiameter ||
      barDiameter != oldDelegate.barDiameter ||
      barCount != oldDelegate.barCount;
}
