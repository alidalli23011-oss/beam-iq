import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/beam_stiffness_engine.dart';
import '../utils/calculation_pdf.dart';
import '../utils/workspace_data.dart';
import '../widgets/workspace_actions.dart';

enum _BeamSystem { simplySupported, cantilever, overhanging, continuous }

class DirectStiffnessBeamSolverPage extends StatefulWidget {
  const DirectStiffnessBeamSolverPage({
    super.key,
    this.onDesign,
    this.initialWorkspace,
  });

  final void Function(
    double positiveMoment,
    double negativeMoment,
    double shear,
  )?
  onDesign;
  final Map<String, dynamic>? initialWorkspace;

  @override
  State<DirectStiffnessBeamSolverPage> createState() =>
      _DirectStiffnessBeamSolverPageState();
}

class _DirectStiffnessBeamSolverPageState
    extends State<DirectStiffnessBeamSolverPage> {
  static const _engine = BeamStiffnessEngine();

  final _mainLength = TextEditingController(text: '6');
  final _overhangLeft = TextEditingController(text: '0');
  final _overhangRight = TextEditingController(text: '0');
  final _elasticModulus = TextEditingController(text: '30');
  final _inertia = TextEditingController(text: '80000');
  final _spanLengths = List.generate(
    3,
    (index) => TextEditingController(text: '4'),
  );
  final _pointLoads = <_PointLoadInput>[_PointLoadInput('24', '2.4')];
  final _distributedLoads = <_DistributedLoadInput>[
    _DistributedLoadInput('4', '0', '6'),
  ];
  final _moments = <_MomentInput>[];

  _BeamSystem _system = _BeamSystem.simplySupported;
  int _spanCount = 2;
  BeamSupportKind _leftEnd = BeamSupportKind.pin;
  BeamSupportKind _rightEnd = BeamSupportKind.pin;
  double _inspectPosition = 3;

  String _t(String ar, String en) => context.beamText(ar, en);
  double? _parse(TextEditingController controller) =>
      double.tryParse(controller.text.trim());
  double _number(TextEditingController controller, [double fallback = 0]) =>
      _parse(controller) ?? fallback;

  double get _beamLength {
    if (_system == _BeamSystem.continuous) {
      return _spanLengths
          .take(_spanCount)
          .fold<double>(0, (sum, controller) => sum + _number(controller));
    }
    if (_system == _BeamSystem.overhanging) {
      return _number(_overhangLeft) +
          _number(_mainLength) +
          _number(_overhangRight);
    }
    return _number(_mainLength);
  }

  bool get _loadInputsValid {
    bool validNonNegative(TextEditingController controller) {
      final value = _parse(controller);
      return value != null && value.isFinite && value >= 0;
    }

    bool validPosition(TextEditingController controller) {
      final value = _parse(controller);
      return value != null &&
          value.isFinite &&
          value >= 0 &&
          value <= _beamLength;
    }

    return _pointLoads.every(
          (load) =>
              validNonNegative(load.magnitude) && validPosition(load.position),
        ) &&
        _distributedLoads.every((load) {
          final start = _parse(load.start);
          final end = _parse(load.end);
          return validNonNegative(load.magnitude) &&
              start != null &&
              end != null &&
              start.isFinite &&
              end.isFinite &&
              start >= 0 &&
              end <= _beamLength &&
              start < end;
        }) &&
        _moments.every((moment) {
          final magnitude = _parse(moment.magnitude);
          return magnitude != null &&
              magnitude.isFinite &&
              validPosition(moment.position);
        });
  }

  List<BeamSupport> get _supports {
    final length = _beamLength;
    switch (_system) {
      case _BeamSystem.simplySupported:
        return [
          const BeamSupport(position: 0, kind: BeamSupportKind.pin, name: 'A'),
          BeamSupport(
            position: length,
            kind: BeamSupportKind.roller,
            name: 'B',
          ),
        ];
      case _BeamSystem.cantilever:
        return [
          const BeamSupport(
            position: 0,
            kind: BeamSupportKind.fixed,
            name: 'A',
          ),
        ];
      case _BeamSystem.overhanging:
        final left = _number(_overhangLeft);
        final span = _number(_mainLength);
        return [
          BeamSupport(position: left, kind: BeamSupportKind.pin, name: 'A'),
          BeamSupport(
            position: left + span,
            kind: BeamSupportKind.roller,
            name: 'B',
          ),
        ];
      case _BeamSystem.continuous:
        var position = 0.0;
        final result = <BeamSupport>[
          BeamSupport(position: 0, kind: _leftEnd, name: 'A'),
        ];
        for (var span = 0; span < _spanCount - 1; span++) {
          position += _number(_spanLengths[span]);
          result.add(
            BeamSupport(
              position: position,
              kind: BeamSupportKind.roller,
              name: String.fromCharCode(66 + span),
            ),
          );
        }
        result.add(
          BeamSupport(
            position: length,
            kind: _rightEnd,
            name: String.fromCharCode(65 + _spanCount),
          ),
        );
        return result;
    }
  }

  BeamStiffnessResult? get _result {
    final length = _beamLength;
    final e = _parse(_elasticModulus);
    final i = _parse(_inertia);
    if (!length.isFinite ||
        length <= 0 ||
        e == null ||
        i == null ||
        !e.isFinite ||
        !i.isFinite ||
        e <= 0 ||
        i <= 0 ||
        !_loadInputsValid) {
      return null;
    }
    if (_system == _BeamSystem.overhanging &&
        (_parse(_mainLength) == null ||
            _number(_mainLength) <= 0 ||
            _parse(_overhangLeft) == null ||
            _parse(_overhangRight) == null ||
            !_number(_overhangLeft).isFinite ||
            !_number(_overhangRight).isFinite ||
            _number(_overhangLeft) < 0 ||
            _number(_overhangRight) < 0)) {
      return null;
    }
    if (_system == _BeamSystem.continuous &&
        _spanLengths.take(_spanCount).any((controller) {
          final value = _parse(controller);
          return value == null || !value.isFinite || value <= 0;
        })) {
      return null;
    }
    try {
      return _engine.solve(
        BeamStiffnessInput(
          length: length,
          elasticModulusGpa: e,
          inertiaCm4: i,
          supports: _supports,
          pointLoads: [
            for (final load in _pointLoads)
              BeamPointLoad(
                position: _number(load.position),
                magnitude: _number(load.magnitude),
              ),
          ],
          distributedLoads: [
            for (final load in _distributedLoads)
              BeamDistributedLoad(
                start: _number(load.start),
                end: _number(load.end),
                magnitude: _number(load.magnitude),
              ),
          ],
          moments: [
            for (final moment in _moments)
              BeamAppliedMoment(
                position: _number(moment.position),
                magnitude: _number(moment.magnitude),
              ),
          ],
          subdivisionsPerSegment: 6,
        ),
      );
    } on ArgumentError {
      return null;
    } on StateError {
      return null;
    }
  }

  Map<String, Object?> get _workspace => {
    'system': _system.name,
    'mainLength': _mainLength.text,
    'overhangLeft': _overhangLeft.text,
    'overhangRight': _overhangRight.text,
    'elasticModulusGpa': _elasticModulus.text,
    'inertiaCm4': _inertia.text,
    'spanCount': _spanCount,
    'spanLengths': [for (final item in _spanLengths) item.text],
    'leftEnd': _leftEnd.name,
    'rightEnd': _rightEnd.name,
    'pointLoads': [
      for (final load in _pointLoads)
        {'magnitude': load.magnitude.text, 'position': load.position.text},
    ],
    'distributedLoads': [
      for (final load in _distributedLoads)
        {
          'magnitude': load.magnitude.text,
          'start': load.start.text,
          'end': load.end.text,
        },
    ],
    'moments': [
      for (final moment in _moments)
        {'magnitude': moment.magnitude.text, 'position': moment.position.text},
    ],
  };

  @override
  void initState() {
    super.initState();
    try {
      if (widget.initialWorkspace case final workspace?) {
        _applyWorkspace(workspace);
      } else {
        final project = workspaceFromCurrentUrl();
        if (project?['tool'] == 'beam_solver') {
          _applyWorkspace(project!['data'] as Map<String, dynamic>);
        }
      }
    } on FormatException catch (error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid project link: ${error.message}')),
        );
      });
    }
  }

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final system = data['system'];
    if (system == null && data['span'] != null) {
      _applyLegacyWorkspace(data);
      return;
    }
    if (system is! String ||
        !_BeamSystem.values.any((value) => value.name == system)) {
      throw const FormatException('Invalid beam system.');
    }
    final spans = data['spanLengths'];
    final pointLoads = data['pointLoads'];
    final distributedLoads = data['distributedLoads'];
    final moments = data['moments'];
    if (spans is! List ||
        pointLoads is! List ||
        distributedLoads is! List ||
        moments is! List) {
      throw const FormatException('Invalid beam workspace data.');
    }
    final parsedCount = data['spanCount'];
    if (parsedCount is! int || parsedCount < 2 || parsedCount > 3) {
      throw const FormatException('Invalid continuous span count.');
    }
    final leftEnd = _parseSupportKind(data['leftEnd']);
    final rightEnd = _parseSupportKind(data['rightEnd']);
    setState(() {
      _system = _BeamSystem.values.byName(system);
      _spanCount = parsedCount;
      _mainLength.text = data['mainLength']?.toString() ?? '6';
      _overhangLeft.text = data['overhangLeft']?.toString() ?? '0';
      _overhangRight.text = data['overhangRight']?.toString() ?? '0';
      _elasticModulus.text = data['elasticModulusGpa']?.toString() ?? '30';
      _inertia.text = data['inertiaCm4']?.toString() ?? '80000';
      for (var index = 0; index < _spanLengths.length; index++) {
        _spanLengths[index].text = index < spans.length
            ? spans[index].toString()
            : '4';
      }
      _leftEnd = leftEnd;
      _rightEnd = rightEnd;
      for (final item in _pointLoads) {
        item.dispose();
      }
      _pointLoads
        ..clear()
        ..addAll(
          pointLoads.map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid point load entry.');
            }
            return _PointLoadInput(
              item['magnitude']?.toString() ?? '0',
              item['position']?.toString() ?? '0',
            );
          }),
        );
      for (final item in _distributedLoads) {
        item.dispose();
      }
      _distributedLoads
        ..clear()
        ..addAll(
          distributedLoads.map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid distributed load entry.');
            }
            return _DistributedLoadInput(
              item['magnitude']?.toString() ?? '0',
              item['start']?.toString() ?? '0',
              item['end']?.toString() ?? '0',
            );
          }),
        );
      for (final item in _moments) {
        item.dispose();
      }
      _moments
        ..clear()
        ..addAll(
          moments.map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid moment entry.');
            }
            return _MomentInput(
              item['magnitude']?.toString() ?? '0',
              item['position']?.toString() ?? '0',
            );
          }),
        );
      _inspectPosition = _inspectPosition.clamp(0, _beamLength);
    });
  }

  BeamSupportKind _parseSupportKind(Object? value) {
    if (value == null) return BeamSupportKind.pin;
    if (value is String &&
        BeamSupportKind.values.any((kind) => kind.name == value)) {
      return BeamSupportKind.values.byName(value);
    }
    throw const FormatException('Invalid end support kind.');
  }

  void _applyLegacyWorkspace(Map<String, dynamic> data) {
    final length = double.tryParse(data['span'].toString());
    final mode = data['loadMode'];
    if (length == null ||
        !length.isFinite ||
        length <= 0 ||
        mode is! String ||
        (mode != 'point' && mode != 'distributed')) {
      throw const FormatException('Invalid legacy beam workspace data.');
    }
    final pointMagnitude = data['pointLoad']?.toString() ?? '0';
    final pointPosition = data['pointPosition']?.toString() ?? '0';
    final distributedMagnitude = data['distributedLoad']?.toString() ?? '0';
    setState(() {
      _system = _BeamSystem.simplySupported;
      _mainLength.text = length.toString();
      _overhangLeft.text = '0';
      _overhangRight.text = '0';
      _elasticModulus.text = '30';
      _inertia.text = '80000';
      _pointLoads
        ..forEach((item) => item.dispose())
        ..clear();
      _distributedLoads
        ..forEach((item) => item.dispose())
        ..clear();
      _moments
        ..forEach((item) => item.dispose())
        ..clear();
      if (mode == 'point') {
        _pointLoads.add(_PointLoadInput(pointMagnitude, pointPosition));
      } else {
        _distributedLoads.add(
          _DistributedLoadInput(distributedMagnitude, '0', length.toString()),
        );
      }
      _inspectPosition = length / 2;
    });
  }

  @override
  void dispose() {
    for (final controller in [
      _mainLength,
      _overhangLeft,
      _overhangRight,
      _elasticModulus,
      _inertia,
      ..._spanLengths,
    ]) {
      controller.dispose();
    }
    for (final item in _pointLoads) {
      item.dispose();
    }
    for (final item in _distributedLoads) {
      item.dispose();
    }
    for (final item in _moments) {
      item.dispose();
    }
    super.dispose();
  }

  void _update() => setState(() {
    _inspectPosition = _inspectPosition.clamp(0, _beamLength);
  });

  void _loadSample(_BeamSystem system) {
    setState(() {
      _system = system;
      _elasticModulus.text = '30';
      _inertia.text = '80000';
      for (final item in _pointLoads) {
        item.dispose();
      }
      for (final item in _distributedLoads) {
        item.dispose();
      }
      for (final item in _moments) {
        item.dispose();
      }
      _pointLoads.clear();
      _distributedLoads.clear();
      _moments.clear();
      if (system == _BeamSystem.cantilever) {
        _mainLength.text = '4';
        _pointLoads.add(_PointLoadInput('12', '4'));
        _inspectPosition = 2;
      } else {
        _spanCount = 2;
        _spanLengths[0].text = '4';
        _spanLengths[1].text = '4';
        _distributedLoads.add(_DistributedLoadInput('10', '0', '8'));
        _inspectPosition = 4;
      }
    });
  }

  Future<void> _exportReport() async {
    final result = _result;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'تحقق من المدخلات ومن استقرار نظام المساند قبل التصدير.',
              'Check the inputs and support stability before exporting.',
            ),
          ),
        ),
      );
      return;
    }

    await exportCalculationPdf(
      title: _t(
        'تقرير تحليل العتبات · طريقة الصلابة المباشرة',
        'Beam Analysis Report · Direct Stiffness Method',
      ),
      inputs: [
        _t('النظام الإنشائي: $_systemName', 'Structural system: $_systemName'),
        _t(
          'الطول الكلي = ${_beamLength.toStringAsFixed(3)} m',
          'Total length = ${_beamLength.toStringAsFixed(3)} m',
        ),
        _t(
          'E = ${_elasticModulus.text} GPa',
          'E = ${_elasticModulus.text} GPa',
        ),
        _t('I = ${_inertia.text} cm⁴', 'I = ${_inertia.text} cm⁴'),
        for (final support in _supports)
          _t(
            'المسند ${support.name}: ${support.kind.name} عند x=${support.position.toStringAsFixed(3)} m',
            'Support ${support.name}: ${support.kind.name} at x=${support.position.toStringAsFixed(3)} m',
          ),
        for (var index = 0; index < _pointLoads.length; index++)
          _t(
            'حمل مركز ${index + 1}: ${_pointLoads[index].magnitude.text} kN عند ${_pointLoads[index].position.text} m',
            'Point load ${index + 1}: ${_pointLoads[index].magnitude.text} kN at ${_pointLoads[index].position.text} m',
          ),
        for (var index = 0; index < _distributedLoads.length; index++)
          _t(
            'حمل موزع ${index + 1}: ${_distributedLoads[index].magnitude.text} kN/m من ${_distributedLoads[index].start.text} إلى ${_distributedLoads[index].end.text} m',
            'Distributed load ${index + 1}: ${_distributedLoads[index].magnitude.text} kN/m from ${_distributedLoads[index].start.text} to ${_distributedLoads[index].end.text} m',
          ),
        for (var index = 0; index < _moments.length; index++)
          _t(
            'عزم مركز ${index + 1}: ${_moments[index].magnitude.text} kN·m عند ${_moments[index].position.text} m',
            'Applied moment ${index + 1}: ${_moments[index].magnitude.text} kN·m at ${_moments[index].position.text} m',
          ),
      ],
      steps: [
        _t(
          'مصفوفة العنصر المحلي: EI/L³ × [[12, 6L, −12, 6L], [6L, 4L², −6L, 2L²], [−12, −6L, 12, −6L], [6L, 2L², −6L, 4L²]].',
          'Local element matrix: EI/L³ × [[12, 6L, −12, 6L], [6L, 4L², −6L, 2L²], [−12, −6L, 12, −6L], [6L, 2L², −6L, 4L²]].',
        ),
        _t(
          'تجميع المصفوفة العامة K، وتطبيق شروط الإزاحة عند المساند، ثم حل Kff·df = Ff.',
          'Assemble global K, apply support displacement constraints, then solve Kff·df = Ff.',
        ),
        _t(
          'ردود الأفعال = K·d − F. القص والعزم يحسبان من الاتزان على الجزء الأيسر؛ الترخيم من دوال هيرميت التكعيبية.',
          'Reactions = K·d − F. Shear and moment follow left-segment equilibrium; deflection uses cubic Hermite interpolation.',
        ),
      ],
      results: [
        for (final reaction in result.reactions)
          _t(
            'المسند ${reaction.name}: Rᵧ=${reaction.verticalKn.toStringAsFixed(3)} kN${reaction.momentKnM.abs() > 1e-8 ? '، M=${reaction.momentKnM.toStringAsFixed(3)} kN·m' : ''}',
            'Support ${reaction.name}: Rᵧ=${reaction.verticalKn.toStringAsFixed(3)} kN${reaction.momentKnM.abs() > 1e-8 ? ', M=${reaction.momentKnM.toStringAsFixed(3)} kN·m' : ''}',
          ),
        for (var station = 0; station <= 12; station++)
          _stationReport(result.responseAt(_beamLength * station / 12)),
        _t(
          'أقصى ترخيم: ${result.maxDeflectionMm.toStringAsFixed(3)} mm عند x=${result.maxDeflectionPosition.toStringAsFixed(3)} m',
          'Maximum deflection: ${result.maxDeflectionMm.toStringAsFixed(3)} mm at x=${result.maxDeflectionPosition.toStringAsFixed(3)} m',
        ),
        _t(
          'نقاط الانقلاب: ${result.contraflexurePoints.map((x) => '${x.toStringAsFixed(3)} m').join(', ')}',
          'Points of contraflexure: ${result.contraflexurePoints.map((x) => '${x.toStringAsFixed(3)} m').join(', ')}',
        ),
        _t(
          'بقايا اتزان القوى الرأسية: ${result.equilibriumResidualKn.toStringAsExponential(2)} kN',
          'Vertical force equilibrium residual: ${result.equilibriumResidualKn.toStringAsExponential(2)} kN',
        ),
      ],
      isArabic: context.isBeamArabic,
    );
  }

  void _startConcreteDesign() {
    final result = _result;
    if (result == null || result.responses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'أدخل بيانات صحيحة واحسب نتائج العتبة أولاً.',
              'Enter valid beam data and calculate the analysis first.',
            ),
          ),
        ),
      );
      return;
    }
    var positiveMoment = 0.0;
    var negativeMoment = 0.0;
    var maximumShear = 0.0;
    for (final response in result.responses) {
      positiveMoment = math.max(positiveMoment, response.momentKnM);
      negativeMoment = math.min(negativeMoment, response.momentKnM);
      maximumShear = math.max(maximumShear, response.shearKn.abs());
    }
    widget.onDesign?.call(positiveMoment, negativeMoment, maximumShear);
  }

  String _stationReport(BeamResponse response) => _t(
    'المقطع x=${response.position.toStringAsFixed(3)} m: V=${response.shearKn.toStringAsFixed(3)} kN؛ M=${response.momentKnM.toStringAsFixed(3)} kN·m؛ δ=${response.deflectionMm.toStringAsFixed(3)} mm',
    'Station x=${response.position.toStringAsFixed(3)} m: V=${response.shearKn.toStringAsFixed(3)} kN; M=${response.momentKnM.toStringAsFixed(3)} kN·m; δ=${response.deflectionMm.toStringAsFixed(3)} mm',
  );

  String get _systemName => switch (_system) {
    _BeamSystem.simplySupported => _t('بسيطة الارتكاز', 'Simply supported'),
    _BeamSystem.cantilever => _t('كابولية', 'Cantilever'),
    _BeamSystem.overhanging => _t('ذات بروز', 'Overhanging'),
    _BeamSystem.continuous => _t(
      'مستمرة متعددة الفضاءات',
      'Continuous multi-span',
    ),
  };

  @override
  Widget build(BuildContext context) => LabPage(
    eyebrow: _t(
      'أداة التحليل الإنشائي · طريقة الصلابة المباشرة',
      'STRUCTURAL ANALYSIS · DIRECT STIFFNESS',
    ),
    title: _t('محلل العتبات التفاعلي', 'Interactive Beam Solver'),
    description: _t(
      'حلل العتبات وارسم مخططات القص والعزم.',
      'Analyze beams and plot shear and moment.',
    ),
    icon: Icons.show_chart_rounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkspaceActions(
          tool: 'beam_solver',
          data: _workspace,
          onImport: _applyWorkspace,
          isArabic: context.isBeamArabic,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const ValueKey('beam-quick-test-btn'),
              onPressed: () => _loadSample(_BeamSystem.continuous),
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: Text(_t('جرّب مثال جاهز', 'Quick Test')),
              style: FilledButton.styleFrom(
                backgroundColor: LabColors.teal,
                foregroundColor: Colors.black,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _loadSample(_BeamSystem.cantilever),
              icon: const Icon(Icons.auto_awesome),
              label: Text(_t('مثال كابولي', 'Cantilever sample')),
            ),
            OutlinedButton.icon(
              onPressed: () => _loadSample(_BeamSystem.continuous),
              icon: const Icon(Icons.auto_awesome),
              label: Text(_t('مثال عتبة مستمرة', 'Continuous beam sample')),
            ),
            OutlinedButton.icon(
              onPressed: _exportReport,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(_t('تصدير تقرير PDF', 'Export PDF report')),
            ),
            FilledButton.icon(
              key: const ValueKey('beam-design-in-aci'),
              onPressed: _startConcreteDesign,
              icon: const Icon(Icons.foundation_rounded),
              label: Text(
                _t(
                  'تصميم المقطع الخرساني (Design in ACI 318)',
                  'Design concrete section (ACI 318)',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final panel = _inputPanel;
            final results = _analysisPanel;
            if (constraints.maxWidth < 850) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [panel, const SizedBox(height: 14), results],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 350, child: panel),
                const SizedBox(width: 16),
                Expanded(child: results),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget get _inputPanel => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t('مدخلات النظام', 'System inputs'),
          subtitle: _t(
            'الهندسة والخواص والأحمال',
            'Geometry, properties, and loads',
          ),
          icon: Icons.tune_rounded,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<_BeamSystem>(
          initialValue: _system,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: _t('نوع العتبة', 'Beam system'),
          ),
          items: [
            _systemOption(
              _BeamSystem.simplySupported,
              'بسيطة الارتكاز',
              'Simply supported',
            ),
            _systemOption(_BeamSystem.cantilever, 'كابولية', 'Cantilever'),
            _systemOption(_BeamSystem.overhanging, 'ذات بروز', 'Overhanging'),
            _systemOption(
              _BeamSystem.continuous,
              'مستمرة متعددة الفضاءات',
              'Continuous multi-span',
            ),
          ],
          onChanged: (value) => setState(() => _system = value ?? _system),
        ),
        const SizedBox(height: 10),
        if (_system == _BeamSystem.continuous) ...[
          DropdownButtonFormField<int>(
            initialValue: _spanCount,
            decoration: InputDecoration(
              labelText: _t('عدد الفضاءات', 'Number of spans'),
            ),
            items: [
              DropdownMenuItem(value: 2, child: Text(_t('فضاءان', '2 spans'))),
              DropdownMenuItem(
                value: 3,
                child: Text(_t('ثلاثة فضاءات', '3 spans')),
              ),
            ],
            onChanged: (value) => setState(() {
              _spanCount = value ?? 2;
              _inspectPosition = _inspectPosition.clamp(0, _beamLength);
            }),
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < _spanCount; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _field(
                _spanLengths[index],
                _t('طول الفضاء ${index + 1}', 'Span ${index + 1} length'),
                'm',
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _supportSelector(
                value: _leftEnd,
                label: _t('المسند الطرفي الأيسر', 'Left end support'),
                onChanged: (value) => setState(() => _leftEnd = value),
              ),
              _supportSelector(
                value: _rightEnd,
                label: _t('المسند الطرفي الأيمن', 'Right end support'),
                onChanged: (value) => setState(() => _rightEnd = value),
              ),
            ],
          ),
        ] else if (_system == _BeamSystem.overhanging) ...[
          _field(
            _mainLength,
            _t('المسافة بين المساند', 'Distance between supports'),
            'm',
            key: const ValueKey('beam-length'),
          ),
          const SizedBox(height: 8),
          _field(_overhangLeft, _t('البروز الأيسر', 'Left overhang'), 'm'),
          const SizedBox(height: 8),
          _field(_overhangRight, _t('البروز الأيمن', 'Right overhang'), 'm'),
        ] else
          _field(
            _mainLength,
            _t('طول العتبة', 'Beam length'),
            'm',
            key: const ValueKey('beam-length'),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _field(_elasticModulus, 'E', 'GPa')),
            const SizedBox(width: 8),
            Expanded(child: _field(_inertia, 'I', 'cm⁴')),
          ],
        ),
        const SizedBox(height: 14),
        _loadHeader(
          _t('الأحمال المركزة', 'Point loads'),
          Icons.vertical_align_bottom_rounded,
          () => setState(() => _pointLoads.add(_PointLoadInput('10', '1'))),
        ),
        for (var index = 0; index < _pointLoads.length; index++)
          _loadRow(
            index + 1,
            [
              _field(
                _pointLoads[index].magnitude,
                _t('P', 'P'),
                'kN',
                key: ValueKey('beam-point-load-$index'),
              ),
              _field(
                _pointLoads[index].position,
                _t('الموقع x', 'Position x'),
                'm',
                key: ValueKey('beam-point-position-$index'),
              ),
            ],
            () => setState(() {
              _pointLoads.removeAt(index).dispose();
            }),
          ),
        const SizedBox(height: 8),
        _loadHeader(
          _t('الأحمال الموزعة', 'Distributed loads'),
          Icons.linear_scale_rounded,
          () => setState(
            () => _distributedLoads.add(
              _DistributedLoadInput('5', '0', _beamLength.toStringAsFixed(2)),
            ),
          ),
        ),
        for (var index = 0; index < _distributedLoads.length; index++)
          _loadRow(
            index + 1,
            [
              _field(
                _distributedLoads[index].magnitude,
                'w',
                'kN/m',
                key: ValueKey('beam-distributed-load-$index'),
              ),
              _field(
                _distributedLoads[index].start,
                _t('من', 'From'),
                'm',
                key: ValueKey('beam-distributed-start-$index'),
              ),
              _field(
                _distributedLoads[index].end,
                _t('إلى', 'To'),
                'm',
                key: ValueKey('beam-distributed-end-$index'),
              ),
            ],
            () => setState(() {
              _distributedLoads.removeAt(index).dispose();
            }),
          ),
        const SizedBox(height: 8),
        _loadHeader(
          _t('العزوم المركزة', 'Applied moments'),
          Icons.rotate_right_rounded,
          () => setState(() => _moments.add(_MomentInput('10', '2'))),
        ),
        for (var index = 0; index < _moments.length; index++)
          _loadRow(
            index + 1,
            [
              _field(
                _moments[index].magnitude,
                _t('M (عكس عقارب الساعة +)', 'M (+CCW)'),
                'kN·m',
                signed: true,
              ),
              _field(
                _moments[index].position,
                _t('الموقع x', 'Position x'),
                'm',
              ),
            ],
            () => setState(() {
              _moments.removeAt(index).dispose();
            }),
          ),
        const SizedBox(height: 8),
        Text(
          _t(
            'الإشارة الموجبة للأحمال الرأسية إلى الأسفل؛ العزم الموجب عكس عقارب الساعة. النموذج خطي مرن وصغير الإزاحة.',
            'Positive vertical loads act downward; positive applied moment is counter-clockwise. Linear-elastic, small-deflection model.',
          ),
          style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
        ),
      ],
    ),
  );

  DropdownMenuItem<_BeamSystem> _systemOption(
    _BeamSystem value,
    String ar,
    String en,
  ) => DropdownMenuItem(value: value, child: Text(_t(ar, en)));

  Widget _field(
    TextEditingController controller,
    String label,
    String suffix, {
    Key? key,
    bool signed = false,
  }) => TextField(
    key: key,
    controller: controller,
    keyboardType: TextInputType.numberWithOptions(
      decimal: true,
      signed: signed,
    ),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        signed ? RegExp(r'^-?[0-9.]*$') : RegExp(r'^[0-9.]*$'),
      ),
    ],
    onChanged: (_) => _update(),
    decoration: InputDecoration(
      labelText: label,
      suffixText: suffix.isEmpty ? null : suffix,
      isDense: true,
    ),
  );

  Widget _supportSelector({
    required BeamSupportKind value,
    required String label,
    required ValueChanged<BeamSupportKind> onChanged,
  }) => SizedBox(
    width: 145,
    child: DropdownButtonFormField<BeamSupportKind>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        _supportOption(BeamSupportKind.pin, 'مفصلي', 'Pin'),
        _supportOption(BeamSupportKind.fixed, 'ثابت', 'Fixed'),
      ],
      onChanged: (kind) {
        if (kind != null) onChanged(kind);
      },
    ),
  );

  DropdownMenuItem<BeamSupportKind> _supportOption(
    BeamSupportKind value,
    String ar,
    String en,
  ) => DropdownMenuItem(value: value, child: Text(_t(ar, en)));

  Widget _loadHeader(String title, IconData icon, VoidCallback onAdd) => Row(
    children: [
      Icon(icon, size: 16, color: LabColors.teal),
      const SizedBox(width: 6),
      Expanded(
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      IconButton(
        tooltip: _t('إضافة حمل', 'Add load'),
        visualDensity: VisualDensity.compact,
        onPressed: onAdd,
        icon: const Icon(Icons.add_circle_outline_rounded),
      ),
    ],
  );

  Widget _loadRow(int index, List<Widget> fields, VoidCallback onRemove) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              child: Text('$index', style: TextStyle(color: LabColors.muted)),
            ),
            for (
              var fieldIndex = 0;
              fieldIndex < fields.length;
              fieldIndex++
            ) ...[
              if (fieldIndex > 0) const SizedBox(width: 5),
              Expanded(child: fields[fieldIndex]),
            ],
            IconButton(
              tooltip: _t('حذف الحمل', 'Remove load'),
              visualDensity: VisualDensity.compact,
              onPressed: onRemove,
              icon: Icon(
                Icons.remove_circle_outline,
                color: LabColors.red,
                size: 19,
              ),
            ),
          ],
        ),
      );

  Widget get _analysisPanel {
    final result = _result;
    if (result == null) {
      return LabCard(
        child: Text(
          _t(
            'تعذر حل النظام. تحقق من أطوال وأماكن الأحمال، معامل E وعزم I، ومن وجود مساند كافية لمنع الحركة كجسم صلب.',
            'The system could not be solved. Check spans, load locations, E and I, and ensure supports prevent rigid-body motion.',
          ),
          style: TextStyle(color: LabColors.red, height: 1.6),
        ),
      );
    }
    final inspected = result.responseAt(_inspectPosition);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabSectionTitle(
                title: _t('مخطط النظام الإنشائي', 'Structural system diagram'),
                subtitle: _t(
                  'المساند والأحمال حسب الإحداثيات',
                  'Supports and loads to scale',
                ),
                icon: Icons.account_tree_rounded,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 215,
                child: CustomPaint(
                  painter: _BeamSystemPainter(
                    length: _beamLength,
                    supports: _supports,
                    pointLoads: _pointLoads
                        .map(
                          (item) => BeamPointLoad(
                            position: _number(item.position),
                            magnitude: _number(item.magnitude),
                          ),
                        )
                        .toList(),
                    distributedLoads: _distributedLoads
                        .map(
                          (item) => BeamDistributedLoad(
                            start: _number(item.start),
                            end: _number(item.end),
                            magnitude: _number(item.magnitude),
                          ),
                        )
                        .toList(),
                    moments: _moments
                        .map(
                          (item) => BeamAppliedMoment(
                            position: _number(item.position),
                            magnitude: _number(item.magnitude),
                          ),
                        )
                        .toList(),
                    deflectionMm: result.maxDeflectionMm,
                    isArabic: context.isBeamArabic,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabSectionTitle(
                title: _t(
                  'المخططات وقراءة المقطع',
                  'Diagrams and section inspector',
                ),
                subtitle: _t(
                  'المس والمرر فوق أي مخطط لاختيار x',
                  'Touch or hover any diagram to select x',
                ),
                icon: Icons.insights_rounded,
              ),
              const SizedBox(height: 8),
              _interactiveDiagram(
                title: _t('مخطط قوى القص', 'Shear force diagram'),
                unit: 'kN',
                result: result,
                read: (response) => response.shearKn,
                kind: _ResponseKind.shear,
                color: LabColors.amber,
              ),
              const SizedBox(height: 8),
              _interactiveDiagram(
                title: _t('مخطط عزم الانحناء', 'Bending moment diagram'),
                unit: 'kN·m',
                result: result,
                read: (response) => response.momentKnM,
                kind: _ResponseKind.moment,
                color: LabColors.teal,
              ),
              const SizedBox(height: 8),
              _interactiveDiagram(
                title: _t('منحنى الترخيم المرن', 'Elastic deflection curve'),
                unit: 'mm',
                result: result,
                read: (response) => response.deflectionMm,
                kind: _ResponseKind.deflection,
                color: LabColors.teal,
              ),
              const SizedBox(height: 9),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'x = ${inspected.position.toStringAsFixed(3)} m    '
                  'V = ${inspected.shearKn.toStringAsFixed(3)} kN    '
                  'M = ${inspected.momentKnM.toStringAsFixed(3)} kN·m    '
                  'δ = ${inspected.deflectionMm.toStringAsFixed(3)} mm',
                  style: TextStyle(
                    color: LabColors.teal,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Slider(
                value: _inspectPosition.clamp(0, _beamLength).toDouble(),
                min: 0,
                max: _beamLength,
                label: '${_inspectPosition.toStringAsFixed(2)} m',
                onChanged: (value) => setState(() => _inspectPosition = value),
              ),
              _supportResults(result),
              const SizedBox(height: 10),
              Text(
                _t(
                  'أقصى ترخيم: ${result.maxDeflectionMm.toStringAsFixed(3)} mm عند x=${result.maxDeflectionPosition.toStringAsFixed(3)} m · بقايا الاتزان ${result.equilibriumResidualKn.toStringAsExponential(2)} kN',
                  'Maximum deflection: ${result.maxDeflectionMm.toStringAsFixed(3)} mm at x=${result.maxDeflectionPosition.toStringAsFixed(3)} m · equilibrium residual ${result.equilibriumResidualKn.toStringAsExponential(2)} kN',
                ),
                style: TextStyle(color: LabColors.muted, height: 1.6),
              ),
              if (result.contraflexurePoints.isNotEmpty)
                Text(
                  _t(
                    'نقاط الانقلاب: ${result.contraflexurePoints.map((x) => '${x.toStringAsFixed(3)} m').join(' · ')}',
                    'Points of contraflexure: ${result.contraflexurePoints.map((x) => '${x.toStringAsFixed(3)} m').join(' · ')}',
                  ),
                  style: TextStyle(color: LabColors.amber, height: 1.6),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _solutionSteps(result),
      ],
    );
  }

  Widget _interactiveDiagram({
    required String title,
    required String unit,
    required BeamStiffnessResult result,
    required double Function(BeamResponse) read,
    required _ResponseKind kind,
    required Color color,
  }) => Container(
    decoration: BoxDecoration(
      color: LabColors.background,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: LabColors.border),
    ),
    padding: const EdgeInsets.fromLTRB(9, 8, 9, 5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        ),
        SizedBox(
          height: 145,
          child: LayoutBuilder(
            builder: (context, constraints) {
              void select(Offset localPosition) {
                final x =
                    ((localPosition.dx - 34) /
                            (constraints.maxWidth - 46) *
                            _beamLength)
                        .clamp(0, _beamLength)
                        .toDouble();
                setState(() => _inspectPosition = x);
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => select(details.localPosition),
                onHorizontalDragUpdate: (details) =>
                    select(details.localPosition),
                child: MouseRegion(
                  onHover: (event) => select(event.localPosition),
                  child: CustomPaint(
                    painter: _ResponsePainter(
                      responses: result.responses,
                      kind: kind,
                      color: color,
                      selectedX: _inspectPosition,
                      length: _beamLength,
                      contraflexurePoints: result.contraflexurePoints,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              );
            },
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            '$unit · L=${_beamLength.toStringAsFixed(2)} m',
            style: TextStyle(color: LabColors.muted, fontSize: 9),
          ),
        ),
      ],
    ),
  );

  Widget _supportResults(BeamStiffnessResult result) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final reaction in result.reactions)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: LabColors.surfaceRaised,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: LabColors.border),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${reaction.name}: R=${reaction.verticalKn.toStringAsFixed(2)} kN'
              '${reaction.momentKnM.abs() > 1e-7 ? ' · M=${reaction.momentKnM.toStringAsFixed(2)} kN·m' : ''}',
              style: TextStyle(color: LabColors.teal, fontSize: 10),
            ),
          ),
        ),
    ],
  );

  Widget _solutionSteps(BeamStiffnessResult result) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t('خطوات الحل الرياضي', 'Numerical solution steps'),
          subtitle: _t(
            'طريقة الصلابة المباشرة للعناصر',
            'Direct stiffness method',
          ),
          icon: Icons.functions_rounded,
        ),
        const SizedBox(height: 9),
        _step(
          '1',
          _t(
            'تقسيم العتبة إلى عناصر Euler–Bernoulli',
            'Discretize into Euler–Bernoulli beam elements',
          ),
          'n=${result.nodes.length} ${_t('عقدة', 'nodes')} · E=${_elasticModulus.text} GPa · I=${_inertia.text} cm⁴',
        ),
        _step(
          '2',
          _t(
            'تجميع مصفوفة الصلابة وتطبيق القيود',
            'Assemble stiffness matrix and impose support constraints',
          ),
          'EI/L³ · v = 0 ${_leftEnd.name} ${_t('عند الأطراف المحددة', 'at constrained supports')}',
        ),
        _step(
          '3',
          _t(
            'حل الإزاحات واستخراج ردود الأفعال',
            'Solve displacements and recover support reactions',
          ),
          'R = Kd − F · ΣRᵧ − ΣP = ${result.equilibriumResidualKn.toStringAsExponential(2)} kN',
        ),
        _step(
          '4',
          _t(
            'إيجاد القص والعزم والترخيم',
            'Recover shear, moment, and deflection',
          ),
          'V(x), M(x) · δmax=${result.maxDeflectionMm.toStringAsFixed(3)} mm',
        ),
      ],
    ),
  );

  Widget _step(String number, String title, String detail) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: LabColors.teal.withValues(alpha: .12),
          child: Text(
            number,
            style: TextStyle(color: LabColors.teal, fontSize: 10),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  detail,
                  style: TextStyle(color: LabColors.muted, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

enum _ResponseKind { shear, moment, deflection }

class _PointLoadInput {
  _PointLoadInput(String magnitude, String position)
    : magnitude = TextEditingController(text: magnitude),
      position = TextEditingController(text: position);

  final TextEditingController magnitude;
  final TextEditingController position;

  void dispose() {
    magnitude.dispose();
    position.dispose();
  }
}

class _DistributedLoadInput {
  _DistributedLoadInput(String magnitude, String start, String end)
    : magnitude = TextEditingController(text: magnitude),
      start = TextEditingController(text: start),
      end = TextEditingController(text: end);

  final TextEditingController magnitude;
  final TextEditingController start;
  final TextEditingController end;

  void dispose() {
    magnitude.dispose();
    start.dispose();
    end.dispose();
  }
}

class _MomentInput {
  _MomentInput(String magnitude, String position)
    : magnitude = TextEditingController(text: magnitude),
      position = TextEditingController(text: position);

  final TextEditingController magnitude;
  final TextEditingController position;

  void dispose() {
    magnitude.dispose();
    position.dispose();
  }
}

class _BeamSystemPainter extends CustomPainter {
  const _BeamSystemPainter({
    required this.length,
    required this.supports,
    required this.pointLoads,
    required this.distributedLoads,
    required this.moments,
    required this.deflectionMm,
    required this.isArabic,
  });

  final double length;
  final List<BeamSupport> supports;
  final List<BeamPointLoad> pointLoads;
  final List<BeamDistributedLoad> distributedLoads;
  final List<BeamAppliedMoment> moments;
  final double deflectionMm;
  final bool isArabic;

  @override
  void paint(Canvas canvas, Size size) {
    if (length <= 0 || size.width <= 0) return;
    const side = 34.0;
    final start = side;
    final end = size.width - side;
    final span = math.max(1, end - start);
    final beamY = size.height * .56;
    double x(double position) => start + span * position / length;
    final beamPaint = Paint()
      ..color = LabColors.teal
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(start, beamY), Offset(end, beamY), beamPaint);

    for (final load in distributedLoads) {
      final left = x(load.start.clamp(0, length));
      final right = x(load.end.clamp(0, length));
      final top = beamY - 53;
      canvas.drawLine(
        Offset(left, top),
        Offset(right, top),
        Paint()
          ..color = LabColors.amber
          ..strokeWidth = 1.6,
      );
      for (var arrow = 0; arrow <= 8; arrow++) {
        final at = left + (right - left) * arrow / 8;
        _arrow(canvas, Offset(at, top + 3), Offset(at, beamY - 6));
      }
      _label(
        canvas,
        'w=${load.magnitude.toStringAsFixed(1)} kN/m',
        Offset((left + right) / 2, top - 16),
        LabColors.amber,
        centered: true,
      );
    }
    for (final load in pointLoads) {
      final at = x(load.position.clamp(0, length));
      _arrow(canvas, Offset(at, 12), Offset(at, beamY - 6));
      _label(
        canvas,
        'P=${load.magnitude.toStringAsFixed(1)} kN',
        Offset(at, 0),
        LabColors.amber,
        centered: true,
      );
    }
    for (final moment in moments) {
      final at = x(moment.position.clamp(0, length));
      final arc = Rect.fromCircle(center: Offset(at, beamY - 28), radius: 15);
      canvas.drawArc(
        arc,
        math.pi * .2,
        math.pi * 1.55 * (moment.magnitude < 0 ? -1 : 1),
        false,
        Paint()
          ..color = LabColors.amber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7,
      );
      _label(
        canvas,
        'M=${moment.magnitude.toStringAsFixed(1)}',
        Offset(at, beamY - 59),
        LabColors.amber,
        centered: true,
      );
    }
    for (final support in supports) {
      final at = x(support.position);
      if (support.kind == BeamSupportKind.fixed) {
        final wallX = at < size.width / 2 ? at - 9 : at + 9;
        canvas.drawRect(
          Rect.fromLTRB(
            math.min(at, wallX),
            beamY - 21,
            math.max(at, wallX),
            beamY + 25,
          ),
          Paint()..color = LabColors.teal.withValues(alpha: .16),
        );
        canvas.drawLine(
          Offset(wallX, beamY - 21),
          Offset(wallX, beamY + 25),
          Paint()
            ..color = LabColors.teal
            ..strokeWidth = 2,
        );
        for (var hatch = 0; hatch < 5; hatch++) {
          final y = beamY - 18 + hatch * 10;
          final direction = wallX < at ? -1.0 : 1.0;
          canvas.drawLine(
            Offset(wallX, y),
            Offset(wallX + direction * 7, y + 6),
            Paint()
              ..color = LabColors.muted
              ..strokeWidth = 1,
          );
        }
      } else {
        final triangle = Path()
          ..moveTo(at, beamY + 2)
          ..lineTo(at - 13, beamY + 22)
          ..lineTo(at + 13, beamY + 22)
          ..close();
        canvas.drawPath(
          triangle,
          Paint()
            ..color = LabColors.teal.withValues(alpha: .15)
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(
          triangle,
          Paint()
            ..color = LabColors.teal
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        if (support.kind == BeamSupportKind.roller) {
          canvas.drawCircle(
            Offset(at, beamY + 27),
            3.5,
            Paint()..color = LabColors.teal,
          );
        }
        canvas.drawLine(
          Offset(at - 19, beamY + 31),
          Offset(at + 19, beamY + 31),
          Paint()
            ..color = LabColors.muted
            ..strokeWidth = 1.2,
        );
      }
      _label(
        canvas,
        '${support.name} ${_supportName(support.kind)}',
        Offset(at, beamY + 38),
        LabColors.muted,
        centered: true,
      );
    }

    _label(
      canvas,
      'L=${length.toStringAsFixed(2)} m',
      Offset((start + end) / 2, size.height - 18),
      LabColors.muted,
      centered: true,
    );
    if (deflectionMm.abs() > 1e-9) {
      _label(
        canvas,
        'δmax=${deflectionMm.toStringAsFixed(2)} mm',
        Offset(size.width / 2, size.height - 3),
        LabColors.teal,
        centered: true,
      );
    }
  }

  String _supportName(BeamSupportKind kind) => switch ((kind, isArabic)) {
    (BeamSupportKind.pin, true) => 'مفصلي',
    (BeamSupportKind.roller, true) => 'دحرجة',
    (BeamSupportKind.fixed, true) => 'ثابت',
    (BeamSupportKind.pin, false) => 'Pin',
    (BeamSupportKind.roller, false) => 'Roller',
    (BeamSupportKind.fixed, false) => 'Fixed',
  };

  void _arrow(Canvas canvas, Offset from, Offset to) {
    final paint = Paint()
      ..color = LabColors.amber
      ..strokeWidth = 1.5;
    canvas.drawLine(from, to, paint);
    canvas.drawLine(to, Offset(to.dx - 4, to.dy - 7), paint);
    canvas.drawLine(to, Offset(to.dx + 4, to.dy - 7), paint);
  }

  void _label(
    Canvas canvas,
    String text,
    Offset offset,
    Color color, {
    bool centered = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 150);
    painter.paint(
      canvas,
      Offset(centered ? offset.dx - painter.width / 2 : offset.dx, offset.dy),
    );
  }

  @override
  bool shouldRepaint(covariant _BeamSystemPainter oldDelegate) => true;
}

class _ResponsePainter extends CustomPainter {
  const _ResponsePainter({
    required this.responses,
    required this.kind,
    required this.color,
    required this.selectedX,
    required this.length,
    required this.contraflexurePoints,
  });

  final List<BeamResponse> responses;
  final _ResponseKind kind;
  final Color color;
  final double selectedX;
  final double length;
  final List<double> contraflexurePoints;

  double _value(BeamResponse response) => switch (kind) {
    _ResponseKind.shear => response.shearKn,
    _ResponseKind.moment => response.momentKnM,
    _ResponseKind.deflection => response.deflectionMm,
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (responses.isEmpty || length <= 0) return;
    const left = 34.0;
    const right = 10.0;
    const top = 14.0;
    const bottom = 20.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      math.max(left + 2, size.width - right),
      math.max(top + 2, size.height - bottom),
    );
    final values = responses
        .map(
          (response) => kind == _ResponseKind.moment
              ? -_value(response)
              : _value(response),
        )
        .where((v) => v.isFinite)
        .toList();
    if (values.isEmpty) return;
    final minValue = math.min(0, values.reduce(math.min));
    final maxValue = math.max(0, values.reduce(math.max));
    final range = math.max(maxValue - minValue, 1e-9);
    double mapY(double value) =>
        plot.bottom - (value - minValue) / range * plot.height;
    double mapX(double position) => plot.left + plot.width * position / length;
    final baseline = mapY(0);
    final grid = Paint()
      ..color = LabColors.border
      ..strokeWidth = .8;
    for (var index = 0; index <= 4; index++) {
      final y = plot.top + plot.height * index / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
    }
    canvas.drawLine(
      Offset(plot.left, baseline),
      Offset(plot.right, baseline),
      Paint()
        ..color = LabColors.muted
        ..strokeWidth = 1,
    );
    final path = Path();
    for (var index = 0; index < responses.length; index++) {
      final displayValue = kind == _ResponseKind.moment
          ? -_value(responses[index])
          : _value(responses[index]);
      final point = Offset(mapX(responses[index].position), mapY(displayValue));
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    if (kind == _ResponseKind.moment) {
      final fill = Path.from(path)
        ..lineTo(plot.right, baseline)
        ..lineTo(plot.left, baseline)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..color = color.withValues(alpha: .13)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
    if (kind == _ResponseKind.moment) {
      for (final point in contraflexurePoints) {
        final at = mapX(point);
        canvas.drawCircle(
          Offset(at, baseline),
          4,
          Paint()..color = LabColors.amber,
        );
      }
    }
    final selected = selectedX.clamp(0, length).toDouble();
    final x = mapX(selected);
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = LabColors.teal.withValues(alpha: .75)
        ..strokeWidth = 1,
    );
    _drawLabel(
      canvas,
      'x=${selected.toStringAsFixed(2)} m',
      Offset(math.min(x + 4, plot.right - 65), plot.top),
      LabColors.teal,
    );
    _drawLabel(canvas, '0', Offset(2, baseline - 6), LabColors.muted);
    _drawLabel(
      canvas,
      length.toStringAsFixed(1),
      Offset(plot.right - 18, plot.bottom + 3),
      LabColors.muted,
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset offset, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 8),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ResponsePainter oldDelegate) =>
      oldDelegate.responses != responses ||
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.selectedX != selectedX ||
      oldDelegate.length != length ||
      oldDelegate.contraflexurePoints != contraflexurePoints;
}
