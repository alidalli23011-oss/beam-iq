import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../models/beam_models.dart';
import '../painters/beam_diagram_painters.dart';
import '../utils/calculation_pdf.dart';
import '../utils/workspace_data.dart';
import '../widgets/step_by_step_solution_tile.dart';
import '../widgets/workspace_actions.dart';

const _beamTranslations = {
  'تحميل مثال جامعي': 'Load sample',
  'احسب رد الفعل عند A يدوياً وأدخل الناتج.':
      'Calculate the reaction at A manually and enter the result.',
  'Rₐ اليدوي': 'Manual Rₐ',
  'تحقق من الحل': 'Check answer',
  'إجابة صحيحة ضمن سماحية 2%.': 'Correct answer within 2% tolerance.',
  'أدخل قيمة رقمية صالحة.': 'Enter a valid numeric value.',
  'راجع معادلة العزوم حول B وتأكد من الوحدات.':
      'Review the moment equation about B and check the units.',
  'مدخلات المسألة': 'Problem inputs',
  'اختر نوع الحمل وعدّل قيمه': 'Choose the load type and adjust its values',
  'طول العتبة': 'Beam span',
  'نوع الحمل': 'Load type',
  'مركز': 'Point',
  'موزع': 'Distributed',
  'القوة المركزة': 'Point load',
  'موقع القوة من A': 'Load position from A',
  'الحمل الموزع المنتظم': 'Uniformly distributed load',
  'يُطبّق الحمل المنتظم على كامل طول العتبة، ومحصلته wL عند منتصف البحر.':
      'The uniform load acts over the full span, with a resultant of wL at midspan.',
  'المساند': 'Supports',
  'مخطط العتبة': 'Beam diagram',
  'تمثيل إنشائي يتحدث مع المدخلات': 'Structural view updates with the inputs',
  'رد الفعل عند A': 'Reaction at A',
  'رد الفعل عند B': 'Reaction at B',
  'مخططات القوى الحية': 'Live force diagrams',
  'مخططات القص والعزم والانحراف التقريبي':
      'Shear, moment, and approximate deflection diagrams',
  'أدخل مدخلات صحيحة لإظهار مخطط القص.':
      'Enter valid inputs to display the shear diagram.',
  'أدخل مدخلات صحيحة لإظهار مخطط العزم.':
      'Enter valid inputs to display the moment diagram.',
  'شكل تقريبي توضيحي — لا يمثّل إزاحة فعلية دون خواص المادة والمقطع.':
      'Illustrative shape only — actual deflection requires material and section properties.',
  'خطوات الحل': 'Solution steps',
  'اتزان العزوم والقوى الرأسية': 'Moment and vertical force equilibrium',
  'مجموع العزوم حول A يساوي صفراً': 'Sum of moments about A equals zero',
  'مجموع القوى الرأسية يساوي صفراً': 'Sum of vertical forces equals zero',
  'أدخل قيماً صحيحة لحساب ردود الأفعال.':
      'Enter valid values to calculate the reactions.',
  'تحقق من اتزان القوى الرأسية:': 'Check vertical force equilibrium:',
  'محصلة الحمل المنتظم تقع عند منتصف البحر.':
      'The uniform-load resultant acts at midspan.',
  'المسافة بين المسند B والحمل:': 'Distance from support B to the load:',
  'تحقق من القيم: يجب أن يكون طول العتبة موجباً، والأحمال غير سالبة، وموقع الحمل المركز ضمن البحر.':
      'Check the values: beam span must be positive, loads must be non-negative, and the point load must lie within the span.',
  'تأكد من أن طول العتبة موجب، والحمل غير سالب، وموقع الحمل المركز ضمن البحر.':
      'Ensure the beam span is positive, the load is non-negative, and the point load lies within the span.',
};

String _beamText(BuildContext context, String arabic) =>
    context.beamText(arabic, _beamTranslations[arabic] ?? arabic);

class BeamSolverPage extends StatefulWidget {
  const BeamSolverPage({super.key});

  @override
  State<BeamSolverPage> createState() => _BeamSolverPageState();
}

class _BeamSolverPageState extends State<BeamSolverPage> {
  final _lengthController = TextEditingController(text: '6');
  final _pointLoadController = TextEditingController(text: '24');
  final _positionController = TextEditingController(text: '2.4');
  final _distributedLoadController = TextEditingController(text: '4');
  final _manualAnswerController = TextEditingController();
  BeamLoadMode _mode = BeamLoadMode.point;
  bool _checkMode = false;
  bool _answerChecked = false;

  @override
  void initState() {
    super.initState();
    try {
      final project = workspaceFromCurrentUrl();
      if (project?['tool'] == 'beam_solver') {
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
    'span': _lengthController.text,
    'pointLoad': _pointLoadController.text,
    'pointPosition': _positionController.text,
    'distributedLoad': _distributedLoadController.text,
    'loadMode': _mode.name,
  };

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final mode = data['loadMode'];
    if (mode is! String ||
        !BeamLoadMode.values.any((value) => value.name == mode)) {
      throw const FormatException('Invalid beam load mode.');
    }
    setState(() {
      _lengthController.text = data['span']?.toString() ?? '';
      _pointLoadController.text = data['pointLoad']?.toString() ?? '';
      _positionController.text = data['pointPosition']?.toString() ?? '';
      _distributedLoadController.text =
          data['distributedLoad']?.toString() ?? '';
      _mode = BeamLoadMode.values.byName(mode);
      _answerChecked = false;
    });
  }

  double? get _length => double.tryParse(_lengthController.text);
  double? get _pointLoad => double.tryParse(_pointLoadController.text);
  double? get _position => double.tryParse(_positionController.text);
  double? get _distributedLoad =>
      double.tryParse(_distributedLoadController.text);
  bool get _isValid {
    final length = _length;
    if (length == null || length <= 0) return false;
    if (_mode == BeamLoadMode.point) {
      final load = _pointLoad;
      final position = _position;
      return load != null &&
          load >= 0 &&
          position != null &&
          position >= 0 &&
          position <= length;
    }
    return _distributedLoad != null && _distributedLoad! >= 0;
  }

  double get _safeLength => (_length != null && _length! > 0) ? _length! : 6;
  double get _safePointLoad =>
      (_pointLoad != null && _pointLoad! >= 0) ? _pointLoad! : 0;
  double get _safeDistributedLoad =>
      (_distributedLoad != null && _distributedLoad! >= 0)
      ? _distributedLoad!
      : 0;
  double get _safePosition {
    final value = _position ?? 0;
    return value.clamp(0, _safeLength).toDouble();
  }

  double get _resultant => _mode == BeamLoadMode.point
      ? _safePointLoad
      : _safeDistributedLoad * _safeLength;
  double get _reactionA {
    if (!_isValid) return 0;
    return _mode == BeamLoadMode.point
        ? _safePointLoad * (_safeLength - _safePosition) / _safeLength
        : _safeDistributedLoad * _safeLength / 2;
  }

  double get _reactionB {
    if (!_isValid) return 0;
    return _mode == BeamLoadMode.point
        ? _safePointLoad * _safePosition / _safeLength
        : _safeDistributedLoad * _safeLength / 2;
  }

  @override
  void dispose() {
    _lengthController.dispose();
    _pointLoadController.dispose();
    _positionController.dispose();
    _distributedLoadController.dispose();
    _manualAnswerController.dispose();
    super.dispose();
  }

  void _update() => setState(() {});

  void _setPosition(double value) {
    final text = fmtNumber(value);
    _positionController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  Future<void> _exportReport() async {
    final length = _safeLength;
    final pointLoad = _safePointLoad;
    final position = _safePosition;
    final distributedLoad = _safeDistributedLoad;
    final reactionA = _reactionA;
    final reactionB = _reactionB;
    final totalLoad = _resultant;
    final isValid = _isValid;
    final distributed = _mode == BeamLoadMode.distributed;
    final inputs = [
      'L = ${_lengthController.text} m',
      if (distributed)
        'Uniform load w = ${_distributedLoadController.text} kN/m'
      else ...[
        'Point load P = ${_pointLoadController.text} kN',
        'Point load position x = ${_positionController.text} m',
      ],
    ];
    final steps = !isValid
        ? [
            context.beamText(
              'تعذر إجراء الحساب بسبب مدخلات غير صالحة.',
              'Calculation cannot proceed because one or more inputs are invalid.',
            ),
          ]
        : distributed
        ? [
            'Equivalent load W = wL = ${fmtNumber(distributedLoad)} kN/m × ${fmtNumber(length)} m = ${totalLoad.toStringAsFixed(2)} kN',
            'ΣM_A = 0: R_B × ${fmtNumber(length)} m − (${fmtNumber(distributedLoad)} kN/m × ${fmtNumber(length)} m) × ${fmtNumber(length / 2)} m = 0; R_B = ${reactionB.toStringAsFixed(2)} kN',
            'ΣF_y = 0: R_A + R_B = W; R_A = ${totalLoad.toStringAsFixed(2)} kN − ${reactionB.toStringAsFixed(2)} kN = ${reactionA.toStringAsFixed(2)} kN',
          ]
        : [
            'ΣM_A = 0: R_B × ${fmtNumber(length)} m − ${fmtNumber(pointLoad)} kN × ${fmtNumber(position)} m = 0; R_B = ${reactionB.toStringAsFixed(2)} kN',
            'ΣF_y = 0: R_A + R_B = P; R_A = ${pointLoad.toStringAsFixed(2)} kN − ${reactionB.toStringAsFixed(2)} kN = ${reactionA.toStringAsFixed(2)} kN',
          ];
    try {
      await exportCalculationPdf(
        title: context.beamText(
          'نوتة تحليل عتبة بسيطة الاستناد',
          'Simply Supported Beam Analysis Calculation Sheet',
        ),
        inputs: inputs,
        steps: steps,
        results: [
          if (isValid) ...[
            'R_A = ${reactionA.toStringAsFixed(2)} kN',
            'R_B = ${reactionB.toStringAsFixed(2)} kN',
            'Equilibrium check: R_A + R_B = ${(reactionA + reactionB).toStringAsFixed(2)} kN = ${totalLoad.toStringAsFixed(2)} kN',
          ] else
            context.beamText(
              'النتيجة: مدخلات غير صالحة.',
              'Result: invalid inputs.',
            ),
        ],
        codeReference: context.beamText(
          'اتزان استاتيكي؛ مراجع ACI 318M وIQS عند انطباقها',
          'Static equilibrium; ACI 318M / IQS references where applicable',
        ),
        fileName: 'beam_analysis_calculation_sheet.pdf',
        isArabic: context.isBeamArabic,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.beamText(
                'تعذر تصدير النوتة الحسابية: $error',
                'Could not export calculation sheet: $error',
              ),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final arabic = context.isBeamArabic;
    return LabPage(
      eyebrow: context.beamText('أداة التحليل الإنشائي', 'Structural analysis'),
      title: context.beamText(
        'محلل العتبات التفاعلي',
        'Interactive Beam Solver',
      ),
      description: context.beamText(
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
            isArabic: arabic,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _mode = BeamLoadMode.point;
                  _lengthController.text = '6';
                  _pointLoadController.text = '30';
                  _positionController.text = '3';
                  _answerChecked = false;
                }),
                icon: const Icon(Icons.auto_awesome),
                label: Text(_beamText(context, 'تحميل مثال جامعي')),
              ),
              OutlinedButton.icon(
                onPressed: _exportReport,
                style: OutlinedButton.styleFrom(
                  foregroundColor: LabColors.teal,
                  side: BorderSide(color: LabColors.teal),
                ),
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: Text(
                  context.beamText(
                    'تصدير نوتة حسابية رسمية',
                    'Export Calculation Sheet (PDF)',
                  ),
                ),
              ),
              FilterChip(
                label: const Text('Check My Work'),
                selected: _checkMode,
                onSelected: (value) => setState(() {
                  _checkMode = value;
                  _answerChecked = false;
                  _manualAnswerController.clear();
                }),
              ),
            ],
          ),
          if (_checkMode)
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 12),
              child: LabCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _beamText(
                        context,
                        'احسب رد الفعل عند A يدوياً وأدخل الناتج.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 220,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: TextField(
                            controller: _manualAnswerController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: _beamText(context, 'Rₐ اليدوي'),
                              suffixIcon: clearFieldButton(
                                _manualAnswerController,
                                () => setState(() => _answerChecked = false),
                              ),
                              suffix: Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Text('kN'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => setState(() => _answerChecked = true),
                      child: Text(_beamText(context, 'تحقق من الحل')),
                    ),
                    if (_answerChecked)
                      Text(
                        _manualReactionFeedback(context),
                        style: TextStyle(
                          color: _manualReactionCorrect
                              ? LabColors.teal
                              : LabColors.red,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final input = _BeamInputPanel(
                lengthController: _lengthController,
                pointLoadController: _pointLoadController,
                positionController: _positionController,
                distributedLoadController: _distributedLoadController,
                length: _safeLength,
                position: _safePosition,
                mode: _mode,
                onModeChanged: (value) => setState(() => _mode = value),
                onChanged: _update,
                onPositionChanged: _setPosition,
              );
              final analysis = _BeamAnalysisPanel(
                length: _safeLength,
                load: _mode == BeamLoadMode.point
                    ? _safePointLoad
                    : _safeDistributedLoad,
                resultant: _resultant,
                position: _safePosition,
                reactionA: _reactionA,
                reactionB: _reactionB,
                isValid: _isValid,
                mode: _mode,
                showResults: !_checkMode,
              );
              if (constraints.maxWidth < 850) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [input, const SizedBox(height: 16), analysis],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 350, child: input),
                  const SizedBox(width: 18),
                  Expanded(child: analysis),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  bool get _manualReactionCorrect {
    final value = double.tryParse(_manualAnswerController.text);
    return value != null &&
        _isValid &&
        (value - _reactionA).abs() <=
            .02 * _reactionA.abs().clamp(1, double.infinity);
  }

  String _manualReactionFeedback(BuildContext context) {
    if (_manualReactionCorrect) {
      return _beamText(context, 'إجابة صحيحة ضمن سماحية 2%.');
    }
    final value = double.tryParse(_manualAnswerController.text);
    if (value == null) return _beamText(context, 'أدخل قيمة رقمية صالحة.');
    final expected = _reactionA;
    if ((value / 1000 - expected).abs() < (value - expected).abs()) {
      return context.beamText(
        'يبدو أن تحويل وحدات القوة لم يكتمل (عامل ×10³).',
        'The force-unit conversion may be incomplete (factor ×10³).',
      );
    }
    if ((value - _reactionB).abs() < (value - expected).abs()) {
      return context.beamText(
        'تحقق من موضع الحمل؛ ربما حسبت رد الفعل عند B بدلاً من A.',
        'Check the load position; you may have calculated the reaction at B instead of A.',
      );
    }
    return _beamText(context, 'راجع معادلة العزوم حول B وتأكد من الوحدات.');
  }
}

class _BeamInputPanel extends StatelessWidget {
  const _BeamInputPanel({
    required this.lengthController,
    required this.pointLoadController,
    required this.positionController,
    required this.distributedLoadController,
    required this.length,
    required this.position,
    required this.mode,
    required this.onModeChanged,
    required this.onChanged,
    required this.onPositionChanged,
  });

  final TextEditingController lengthController;
  final TextEditingController pointLoadController;
  final TextEditingController positionController;
  final TextEditingController distributedLoadController;
  final double length;
  final double position;
  final BeamLoadMode mode;
  final ValueChanged<BeamLoadMode> onModeChanged;
  final VoidCallback onChanged;
  final ValueChanged<double> onPositionChanged;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabSectionTitle(
            title: _beamText(context, 'مدخلات المسألة'),
            subtitle: _beamText(context, 'اختر نوع الحمل وعدّل قيمه'),
            icon: Icons.tune_rounded,
          ),
          const SizedBox(height: 20),
          _BeamFieldLabel('طول العتبة', symbol: 'L'),
          const SizedBox(height: 7),
          _BeamNumberField(
            key: const ValueKey('beam-length'),
            controller: lengthController,
            suffix: 'm',
            onChanged: (_) => onChanged(),
          ),
          Slider(
            key: const ValueKey('beam-length-slider'),
            value: (_parse(lengthController) ?? 6).clamp(1, 30).toDouble(),
            min: 1,
            max: 30,
            onChanged: (value) => _updateController(lengthController, value),
          ),
          const SizedBox(height: 18),
          _BeamFieldLabel('نوع الحمل'),
          const SizedBox(height: 8),
          SegmentedButton<BeamLoadMode>(
            segments: [
              ButtonSegment(
                value: BeamLoadMode.point,
                label: Text(_beamText(context, 'مركز')),
                icon: Icon(Icons.vertical_align_bottom_rounded, size: 15),
              ),
              ButtonSegment(
                value: BeamLoadMode.distributed,
                label: Text(_beamText(context, 'موزع')),
                icon: Icon(Icons.linear_scale_rounded, size: 15),
              ),
            ],
            selected: {mode},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => onModeChanged(selection.first),
          ),
          const SizedBox(height: 16),
          if (mode == BeamLoadMode.point) ...[
            _BeamFieldLabel('القوة المركزة', symbol: 'P'),
            const SizedBox(height: 7),
            _BeamNumberField(
              key: const ValueKey('point-load'),
              controller: pointLoadController,
              suffix: 'kN',
              onChanged: (_) => onChanged(),
            ),
            Slider(
              key: const ValueKey('point-load-slider'),
              value: (_parse(pointLoadController) ?? 24)
                  .clamp(0, _sliderMax(_parse(pointLoadController) ?? 24))
                  .toDouble(),
              min: 0,
              max: _sliderMax(_parse(pointLoadController) ?? 24),
              onChanged: (value) =>
                  _updateController(pointLoadController, value),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: _BeamFieldLabel('موقع القوة من A', symbol: 'x'),
                ),
                LtrText(
                  '${fmtNumber(position)} m',
                  style: TextStyle(
                    color: LabColors.teal,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            _BeamNumberField(
              key: const ValueKey('load-position'),
              controller: positionController,
              suffix: 'm',
              onChanged: (_) => onChanged(),
            ),
            Slider(
              value: position.clamp(0, length).toDouble(),
              min: 0,
              max: length,
              onChanged: onPositionChanged,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                LtrText(
                  '0 m',
                  style: TextStyle(color: LabColors.muted, fontSize: 9),
                ),
                LtrText(
                  '${fmtNumber(length)} m',
                  style: TextStyle(color: LabColors.muted, fontSize: 9),
                ),
              ],
            ),
          ] else ...[
            _BeamFieldLabel('الحمل الموزع المنتظم', symbol: 'w'),
            const SizedBox(height: 7),
            _BeamNumberField(
              key: const ValueKey('distributed-load'),
              controller: distributedLoadController,
              suffix: 'kN/m',
              onChanged: (_) => onChanged(),
            ),
            Slider(
              key: const ValueKey('distributed-load-slider'),
              value: (_parse(distributedLoadController) ?? 4)
                  .clamp(0, _sliderMax(_parse(distributedLoadController) ?? 4))
                  .toDouble(),
              min: 0,
              max: _sliderMax(_parse(distributedLoadController) ?? 4),
              onChanged: (value) =>
                  _updateController(distributedLoadController, value),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LabColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _beamText(
                  context,
                  'يُطبّق الحمل المنتظم على كامل طول العتبة، ومحصلته wL عند منتصف البحر.',
                ),
                style: TextStyle(
                  color: LabColors.muted,
                  fontSize: 10,
                  height: 1.6,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Divider(color: LabColors.border),
          const SizedBox(height: 10),
          _BeamFieldLabel('المساند'),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LabColors.teal.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: LabColors.teal.withValues(alpha: .18)),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_tree_rounded,
                      color: LabColors.teal,
                      size: 15,
                    ),
                    SizedBox(width: 6),
                    LtrText('A: Pin'),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle_outlined,
                      color: LabColors.teal,
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    LtrText('B: Roller'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double? _parse(TextEditingController controller) =>
      double.tryParse(controller.text);

  double _sliderMax(double value) =>
      (value * 1.5).clamp(100, 100000).toDouble();

  void _updateController(TextEditingController controller, double value) {
    final text = fmtNumber(value);
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    onChanged();
  }
}

class _BeamFieldLabel extends StatelessWidget {
  const _BeamFieldLabel(this.label, {this.symbol});

  final String label;
  final String? symbol;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            _beamText(context, label),
            softWrap: true,
            style: const TextStyle(fontSize: 11),
          ),
        ),
        if (symbol != null) ...[
          const SizedBox(width: 7),
          LtrText(
            symbol!,
            style: TextStyle(
              color: LabColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _BeamNumberField extends StatelessWidget {
  const _BeamNumberField({
    super.key,
    required this.controller,
    required this.suffix,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String suffix;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        onChanged: onChanged,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          suffixIcon: clearFieldButton(controller, () => onChanged('')),
          suffix: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              suffix,
              style: TextStyle(color: LabColors.muted, fontSize: 11),
            ),
          ),
          isDense: true,
        ),
      ),
    );
  }
}

class _BeamAnalysisPanel extends StatelessWidget {
  const _BeamAnalysisPanel({
    required this.length,
    required this.load,
    required this.resultant,
    required this.position,
    required this.reactionA,
    required this.reactionB,
    required this.isValid,
    required this.mode,
    required this.showResults,
  });

  final double length;
  final double load;
  final double resultant;
  final double position;
  final double reactionA;
  final double reactionB;
  final bool isValid;
  final BeamLoadMode mode;
  final bool showResults;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabSectionTitle(
                title: _beamText(context, 'مخطط العتبة'),
                subtitle: _beamText(context, 'تمثيل إنشائي يتحدث مع المدخلات'),
                icon: Icons.show_chart_rounded,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 255,
                width: double.infinity,
                child: CustomPaint(
                  painter: BeamDiagramPainter(
                    length: length,
                    load: load,
                    position: position,
                    reactionA: reactionA,
                    reactionB: reactionB,
                    mode: mode,
                  ),
                ),
              ),
              if (!isValid)
                Text(
                  _beamText(
                    context,
                    'تحقق من القيم: يجب أن يكون طول العتبة موجباً، والأحمال غير سالبة، وموقع الحمل المركز ضمن البحر.',
                  ),
                  style: TextStyle(color: LabColors.red, fontSize: 10),
                ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        _BeamDiagramBoard(
          length: length,
          load: load,
          position: position,
          reactionA: reactionA,
          mode: mode,
          isValid: isValid,
        ),
        const SizedBox(height: 13),
        if (showResults)
          Row(
            children: [
              Expanded(
                child: _ReactionCard(
                  label: _beamText(context, 'رد الفعل عند A'),
                  symbol: 'Rₐ',
                  value: isValid ? reactionA : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReactionCard(
                  label: _beamText(context, 'رد الفعل عند B'),
                  symbol: 'Rᵦ',
                  value: isValid ? reactionB : null,
                ),
              ),
            ],
          ),
        if (showResults) const SizedBox(height: 13),
        if (showResults)
          _BeamSteps(
            length: length,
            load: load,
            resultant: resultant,
            position: position,
            reactionA: reactionA,
            reactionB: reactionB,
            isValid: isValid,
            mode: mode,
          ),
      ],
    );
  }
}

class _BeamDiagramBoard extends StatelessWidget {
  const _BeamDiagramBoard({
    required this.length,
    required this.load,
    required this.position,
    required this.reactionA,
    required this.mode,
    required this.isValid,
  });

  final double length;
  final double load;
  final double position;
  final double reactionA;
  final BeamLoadMode mode;
  final bool isValid;

  @override
  Widget build(BuildContext context) {
    final shearEnd = mode == BeamLoadMode.point
        ? reactionA - load
        : reactionA - load * length;
    final maxMoment = mode == BeamLoadMode.point
        ? reactionA * position
        : load * length * length / 8;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabSectionTitle(
            title: _beamText(context, 'مخططات القوى الحية'),
            subtitle: _beamText(
              context,
              'مخططات القص والعزم والانحراف التقريبي',
            ),
            icon: Icons.insights_rounded,
          ),
          const SizedBox(height: 13),
          _DiagramTile(
            title: context.beamText(
              'قوى القص · Shear Force Diagram',
              'Shear Force Diagram',
            ),
            symbol: 'SFD',
            color: LabColors.amber,
            height: 165,
            painter: isValid
                ? BeamForcePainter(
                    length: length,
                    load: load,
                    position: position,
                    reactionA: reactionA,
                    mode: mode,
                    diagram: BeamGraphKind.shear,
                  )
                : null,
            annotation: isValid
                ? (context.isBeamArabic
                      ? 'Vₐ = ${reactionA.toStringAsFixed(2)} kN    •    V عند نهاية البحر = ${shearEnd.toStringAsFixed(2)} kN'
                      : 'Vₐ = ${reactionA.toStringAsFixed(2)} kN    •    V at the end of the span = ${shearEnd.toStringAsFixed(2)} kN')
                : _beamText(context, 'أدخل مدخلات صحيحة لإظهار مخطط القص.'),
          ),
          const SizedBox(height: 10),
          _DiagramTile(
            title: context.beamText(
              'عزم الانحناء · Bending Moment Diagram',
              'Bending Moment Diagram',
            ),
            symbol: 'BMD',
            color: LabColors.teal,
            height: 165,
            painter: isValid
                ? BeamForcePainter(
                    length: length,
                    load: load,
                    position: position,
                    reactionA: reactionA,
                    mode: mode,
                    diagram: BeamGraphKind.moment,
                  )
                : null,
            annotation: isValid
                ? 'M_max = ${maxMoment.toStringAsFixed(2)} kN·m'
                : _beamText(context, 'أدخل مدخلات صحيحة لإظهار مخطط العزم.'),
          ),
          const SizedBox(height: 10),
          _DiagramTile(
            title: context.beamText(
              'منحني الهطول · Deflection (تقريبي)',
              'Deflection (approximate)',
            ),
            symbol: 'δ',
            color: LabColors.teal,
            height: 90,
            painter: isValid
                ? BeamDeflectionPainter(
                    length: length,
                    position: position,
                    mode: mode,
                  )
                : null,
            annotation: _beamText(
              context,
              'شكل تقريبي توضيحي — لا يمثّل إزاحة فعلية دون خواص المادة والمقطع.',
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagramTile extends StatelessWidget {
  const _DiagramTile({
    required this.title,
    required this.symbol,
    required this.color,
    required this.height,
    required this.painter,
    required this.annotation,
  });

  final String title;
  final String symbol;
  final Color color;
  final double height;
  final CustomPainter? painter;
  final String annotation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: LabColors.background,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: LabColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              LtrText(
                symbol,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          SizedBox(
            height: height,
            width: double.infinity,
            child: painter == null
                ? Center(
                    child: Icon(
                      Icons.show_chart_rounded,
                      color: LabColors.muted,
                      size: 22,
                    ),
                  )
                : CustomPaint(painter: painter),
          ),
          Text(
            annotation,
            style: TextStyle(color: LabColors.muted, fontSize: 9, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _ReactionCard extends StatelessWidget {
  const _ReactionCard({
    required this.label,
    required this.symbol,
    required this.value,
  });

  final String label;
  final String symbol;
  final double? value;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: LabColors.muted, fontSize: 10)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: LtrText(
                  '${value?.toStringAsFixed(2) ?? '—'} kN',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              LtrText(
                symbol,
                style: TextStyle(color: LabColors.teal, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BeamSteps extends StatelessWidget {
  const _BeamSteps({
    required this.length,
    required this.load,
    required this.resultant,
    required this.position,
    required this.reactionA,
    required this.reactionB,
    required this.isValid,
    required this.mode,
  });

  final double length;
  final double load;
  final double resultant;
  final double position;
  final double reactionA;
  final double reactionB;
  final bool isValid;
  final BeamLoadMode mode;

  @override
  Widget build(BuildContext context) {
    final distributed = mode == BeamLoadMode.distributed;
    final momentEquation = distributed
        ? 'ΣMₐ = 0  ⟹  Rᵦ × ${fmtNumber(length)} m − (${fmtNumber(load)} kN/m × ${fmtNumber(length)} m) × ${fmtNumber(length / 2)} m = 0 kN·m'
        : 'ΣMₐ = 0  ⟹  Rᵦ × ${fmtNumber(length)} m − ${fmtNumber(load)} kN × ${fmtNumber(position)} m = 0 kN·m';
    final momentResult = distributed
        ? 'Rᵦ = wL ÷ 2 = (${fmtNumber(load)} kN/m × ${fmtNumber(length)} m) ÷ 2 = ${reactionB.toStringAsFixed(2)} kN'
        : 'Rᵦ = Px ÷ L = (${fmtNumber(load)} kN × ${fmtNumber(position)} m) ÷ ${fmtNumber(length)} m = ${reactionB.toStringAsFixed(2)} kN';
    final forceEquation = distributed
        ? 'ΣFᵧ = 0  ⟹  Rₐ + Rᵦ − (${fmtNumber(load)} kN/m × ${fmtNumber(length)} m) = 0'
        : 'ΣFᵧ = 0  ⟹  Rₐ + Rᵦ − ${fmtNumber(load)} kN = 0';

    return StepByStepSolutionTile(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            _SolutionStep(
              number: context.isBeamArabic ? '١' : '1',
              title: _beamText(context, 'مجموع العزوم حول A يساوي صفراً'),
              equation: isValid ? momentEquation : 'ΣMₐ = 0',
              result: isValid
                  ? momentResult
                  : _beamText(context, 'أدخل قيماً صحيحة لحساب ردود الأفعال.'),
            ),
            const SizedBox(height: 14),
            _SolutionStep(
              number: context.isBeamArabic ? '٢' : '2',
              title: _beamText(context, 'مجموع القوى الرأسية يساوي صفراً'),
              equation: isValid ? forceEquation : 'ΣFᵧ = 0',
              result: isValid
                  ? 'Rₐ = ${resultant.toStringAsFixed(2)} kN − ${reactionB.toStringAsFixed(2)} kN = ${reactionA.toStringAsFixed(2)} kN'
                  : _beamText(context, 'أدخل قيماً صحيحة لحساب ردود الأفعال.'),
            ),
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: LabColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: isValid
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _beamText(context, 'تحقق من اتزان القوى الرأسية:'),
                          style: TextStyle(
                            color: LabColors.muted,
                            fontSize: 10,
                            height: 1.6,
                          ),
                        ),
                        LtrText(
                          'R_A + R_B = ${(reactionA + reactionB).toStringAsFixed(2)} kN = ${resultant.toStringAsFixed(2)} kN',
                          style: TextStyle(
                            color: LabColors.teal,
                            fontSize: 10,
                            height: 1.6,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (distributed)
                          Text(
                            _beamText(
                              context,
                              'محصلة الحمل المنتظم تقع عند منتصف البحر.',
                            ),
                            style: TextStyle(
                              color: LabColors.muted,
                              fontSize: 10,
                              height: 1.6,
                            ),
                          )
                        else ...[
                          Text(
                            _beamText(context, 'المسافة بين المسند B والحمل:'),
                            style: TextStyle(
                              color: LabColors.muted,
                              fontSize: 10,
                              height: 1.6,
                            ),
                          ),
                          LtrText(
                            '${fmtNumber(length - position)} m',
                            style: TextStyle(
                              color: LabColors.teal,
                              fontSize: 10,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ],
                    )
                  : Text(
                      _beamText(
                        context,
                        'تأكد من أن طول العتبة موجب، والحمل غير سالب، وموقع الحمل المركز ضمن البحر.',
                      ),
                      style: TextStyle(
                        color: LabColors.muted,
                        fontSize: 10,
                        height: 1.6,
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SolutionStep extends StatelessWidget {
  const _SolutionStep({
    required this.number,
    required this.title,
    required this.equation,
    required this.result,
  });

  final String number;
  final String title;
  final String equation;
  final String result;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 25,
          height: 25,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: LabColors.surfaceRaised,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: TextStyle(color: LabColors.teal, fontSize: 10),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              LtrText(
                equation,
                style: TextStyle(
                  color: LabColors.muted,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              LtrText(
                result,
                style: TextStyle(
                  color: LabColors.teal,
                  fontSize: 10,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BeamDiagramPainter extends CustomPainter {
  const BeamDiagramPainter({
    required this.length,
    required this.load,
    required this.position,
    required this.reactionA,
    required this.reactionB,
    required this.mode,
  });

  final double length;
  final double load;
  final double position;
  final double reactionA;
  final double reactionB;
  final BeamLoadMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = LabColors.border.withValues(alpha: .28)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    const side = 44.0;
    final start = side;
    final end = size.width - side;
    final span = (end - start).clamp(1, double.infinity);
    final beamY = 91.0;
    final loadX = start + span * (position / length).clamp(0, 1);
    canvas.drawLine(
      Offset(start, beamY),
      Offset(end, beamY),
      Paint()
        ..color = LabColors.teal
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    _drawPin(canvas, Offset(start, beamY));
    _drawRoller(canvas, Offset(end, beamY));
    if (mode == BeamLoadMode.point) {
      _drawArrow(
        canvas,
        Offset(loadX, 26),
        Offset(loadX, beamY - 7),
        LabColors.amber,
      );
      _drawLabel(
        canvas,
        'P = ${fmtNumber(load)} kN',
        Offset(loadX, 8),
        LabColors.amber,
        centered: true,
      );
    } else {
      final loadPaint = Paint()
        ..color = LabColors.amber.withValues(alpha: .16)
        ..style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTRB(start, 28, end, beamY - 6), loadPaint);
      final topLine = Paint()
        ..color = LabColors.amber
        ..strokeWidth = 1.7;
      canvas.drawLine(Offset(start, 28), Offset(end, 28), topLine);
      for (var i = 0; i <= 10; i++) {
        final x = start + span * i / 10;
        _drawArrow(
          canvas,
          Offset(x, 34),
          Offset(x, beamY - 7),
          LabColors.amber,
          width: 1.4,
        );
      }
      _drawLabel(
        canvas,
        'w = ${fmtNumber(load)} kN/m',
        Offset((start + end) / 2, 8),
        LabColors.amber,
        centered: true,
      );
    }

    _drawArrow(
      canvas,
      Offset(start, 166),
      Offset(start, beamY + 10),
      LabColors.teal,
      width: 1.7,
    );
    _drawArrow(
      canvas,
      Offset(end, 166),
      Offset(end, beamY + 10),
      LabColors.teal,
      width: 1.7,
    );
    _drawLabel(
      canvas,
      'Rₐ = ${fmtNumber(reactionA)} kN',
      Offset(start, 170),
      LabColors.teal,
      centered: true,
      fontSize: 9,
    );
    _drawLabel(
      canvas,
      'Rᵦ = ${fmtNumber(reactionB)} kN',
      Offset(end, 170),
      LabColors.teal,
      centered: true,
      fontSize: 9,
    );
    _drawLabel(
      canvas,
      'A',
      Offset(start, 123),
      LabColors.muted,
      centered: true,
      fontSize: 9,
    );
    _drawLabel(
      canvas,
      'B',
      Offset(end, 132),
      LabColors.muted,
      centered: true,
      fontSize: 9,
    );

    const dimensionY = 225.0;
    final dimensionPaint = Paint()
      ..color = LabColors.muted.withValues(alpha: .7)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(start, dimensionY),
      Offset(end, dimensionY),
      dimensionPaint,
    );
    for (final x in [start, end]) {
      canvas.drawLine(
        Offset(x, dimensionY - 5),
        Offset(x, dimensionY + 5),
        dimensionPaint,
      );
    }
    _drawLabel(
      canvas,
      'L = ${fmtNumber(length)} m',
      Offset((start + end) / 2, dimensionY + 4),
      LabColors.muted,
      centered: true,
      fontSize: 9,
    );
    if (mode == BeamLoadMode.point && loadX > start + 35 && loadX < end - 35) {
      _drawLabel(
        canvas,
        'x = ${fmtNumber(position)} m',
        Offset((start + loadX) / 2, 205),
        LabColors.muted,
        centered: true,
        fontSize: 8,
      );
    }
  }

  void _drawPin(Canvas canvas, Offset point) {
    final path = Path()
      ..moveTo(point.dx, point.dy + 2)
      ..lineTo(point.dx - 13, point.dy + 22)
      ..lineTo(point.dx + 13, point.dy + 22)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = LabColors.teal.withValues(alpha: .13)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = LabColors.teal
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      Offset(point.dx - 20, point.dy + 24),
      Offset(point.dx + 20, point.dy + 24),
      _supportPaint,
    );
  }

  void _drawRoller(Canvas canvas, Offset point) {
    final paint = Paint()
      ..color = LabColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(point.dx - 6, point.dy + 14), 4, paint);
    canvas.drawCircle(Offset(point.dx + 6, point.dy + 14), 4, paint);
    canvas.drawLine(
      Offset(point.dx - 20, point.dy + 22),
      Offset(point.dx + 20, point.dy + 22),
      _supportPaint,
    );
  }

  Paint get _supportPaint => Paint()
    ..color = LabColors.muted
    ..strokeWidth = 1.3;

  void _drawArrow(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color, {
    double width = 2,
  }) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    final direction = to.dy > from.dy ? 1.0 : -1.0;
    final head = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(to.dx - 4.5, to.dy - direction * 7)
      ..lineTo(to.dx + 4.5, to.dy - direction * 7)
      ..close();
    canvas.drawPath(head, Paint()..color = color);
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset position,
    Color color, {
    bool centered = false,
    double fontSize = 10,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        centered ? position.dx - textPainter.width / 2 : position.dx,
        position.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant BeamDiagramPainter oldDelegate) => true;
}
