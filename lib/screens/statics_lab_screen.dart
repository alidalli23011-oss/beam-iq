import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../painters/statics_painters.dart';
import '../statics_engine.dart';
import '../utils/dxf_export.dart';

enum _SectionPreset { rectangle, tee, iBeam, channel, angle, custom }

enum _TrussPreset { triangle, pratt, warren }

class StaticsLabScreen extends StatefulWidget {
  const StaticsLabScreen({super.key});

  @override
  State<StaticsLabScreen> createState() => _StaticsLabScreenState();
}

class _StaticsLabScreenState extends State<StaticsLabScreen> {
  _SectionPreset _sectionPreset = _SectionPreset.rectangle;
  final Map<String, TextEditingController> _sectionFields = {
    'b': TextEditingController(text: '300'),
    'h': TextEditingController(text: '500'),
    'tf': TextEditingController(text: '25'),
    'tw': TextEditingController(text: '20'),
  };
  final List<Map<String, TextEditingController>> _customParts = [];

  _TrussPreset _trussPreset = _TrussPreset.triangle;
  final TextEditingController _spanController = TextEditingController(
    text: '8',
  );
  final TextEditingController _heightController = TextEditingController(
    text: '3.5',
  );
  List<TextEditingController> _loadControllers = [];

  double? _value(Map<String, TextEditingController> fields, String key) =>
      double.tryParse(fields[key]!.text);

  @override
  void initState() {
    super.initState();
    _customParts.add(_newRectPart());
    _resetTrussLoads();
  }

  Map<String, TextEditingController> _newRectPart({
    String b = '200',
    String h = '300',
    String x = '0',
    String y = '0',
  }) => {
    'b': TextEditingController(text: b),
    'h': TextEditingController(text: h),
    'x': TextEditingController(text: x),
    'y': TextEditingController(text: y),
  };

  List<RectPart> get _sectionParts {
    final b = _value(_sectionFields, 'b');
    final h = _value(_sectionFields, 'h');
    final tf = _value(_sectionFields, 'tf');
    final tw = _value(_sectionFields, 'tw');
    if (b == null || h == null || b <= 0 || h <= 0) return const [];
    if (_sectionPreset == _SectionPreset.custom) {
      return [
        for (var i = 0; i < _customParts.length; i++)
          if (_value(_customParts[i], 'b') case final double width
              when width > 0)
            if (_value(_customParts[i], 'h') case final double height
                when height > 0)
              if (_value(_customParts[i], 'x') case final double x)
                if (_value(_customParts[i], 'y') case final double y)
                  RectPart(
                    x: x,
                    y: y,
                    width: width,
                    height: height,
                    label: 'R${i + 1}',
                  ),
      ];
    }
    if (_sectionPreset == _SectionPreset.rectangle) {
      return [RectPart(x: 0, y: 0, width: b, height: h, label: 'مستطيل')];
    }
    if (tf == null || tw == null || tf <= 0 || tw <= 0 || tf >= h || tw > b) {
      return const [];
    }
    switch (_sectionPreset) {
      case _SectionPreset.rectangle:
        return const [];
      case _SectionPreset.tee:
        return [
          RectPart(
            x: (b - tw) / 2,
            y: 0,
            width: tw,
            height: h - tf,
            label: 'الجذع',
          ),
          RectPart(x: 0, y: h - tf, width: b, height: tf, label: 'الجناح'),
        ];
      case _SectionPreset.iBeam:
        if (2 * tf >= h) return const [];
        return [
          RectPart(x: 0, y: 0, width: b, height: tf, label: 'الجناح السفلي'),
          RectPart(
            x: (b - tw) / 2,
            y: tf,
            width: tw,
            height: h - 2 * tf,
            label: 'الجذع',
          ),
          RectPart(
            x: 0,
            y: h - tf,
            width: b,
            height: tf,
            label: 'الجناح العلوي',
          ),
        ];
      case _SectionPreset.channel:
        return [
          RectPart(x: 0, y: 0, width: tw, height: h, label: 'الجذع'),
          RectPart(
            x: tw,
            y: 0,
            width: b - tw,
            height: tf,
            label: 'الجناح السفلي',
          ),
          RectPart(
            x: tw,
            y: h - tf,
            width: b - tw,
            height: tf,
            label: 'الجناح العلوي',
          ),
        ];
      case _SectionPreset.angle:
        return [
          RectPart(x: 0, y: 0, width: tw, height: h, label: 'الجذع'),
          RectPart(x: tw, y: 0, width: b - tw, height: tf, label: 'الجناح'),
        ];
      case _SectionPreset.custom:
        return const [];
    }
  }

  String? get _sectionError {
    if (_sectionPreset == _SectionPreset.custom) {
      if (_customParts.isEmpty || _sectionParts.length != _customParts.length) {
        return 'أدخل أبعاداً وإحداثيات رقمية، مع عرض وارتفاع أكبر من صفر لكل مستطيل.';
      }
      return null;
    }
    final b = _value(_sectionFields, 'b');
    final h = _value(_sectionFields, 'h');
    if (b == null || h == null || b <= 0 || h <= 0) {
      return 'أدخل عرضاً وارتفاعاً أكبر من صفر.';
    }
    if (_sectionPreset == _SectionPreset.rectangle) return null;
    final tf = _value(_sectionFields, 'tf');
    final tw = _value(_sectionFields, 'tw');
    if (tf == null || tw == null || tf <= 0 || tw <= 0 || tf >= h || tw > b) {
      return 'تحقق من الأبعاد: السمك موجب وأقل من الارتفاع، وسمك الجذع لا يتجاوز العرض.';
    }
    if (_sectionPreset == _SectionPreset.iBeam && 2 * tf >= h) {
      return 'يجب أن يكون مجموع سمكي الجناحين أقل من ارتفاع مقطع I.';
    }
    if (_sectionPreset == _SectionPreset.channel && 2 * tf > h) {
      return 'يجب ألا يتجاوز مجموع سمكي جناحي مقطع C ارتفاعه.';
    }
    return null;
  }

  SectionResult? get _sectionResult {
    if (_sectionError != null) return null;
    return analyzeSection(_sectionParts);
  }

  TrussModel _makeTruss({List<double>? loads}) {
    final span = double.tryParse(_spanController.text);
    final height = double.tryParse(_heightController.text);
    if (span == null || height == null || span <= 0 || height <= 0) {
      throw ArgumentError('أدخل طولاً وارتفاعاً موجبين للجملون.');
    }
    final nodes = <TrussNode>[];
    final members = <TrussMember>[];
    void addMember(int start, int end) =>
        members.add(TrussMember(start, end, 'M${members.length + 1}'));
    var pin = 0;
    var roller = 1;
    switch (_trussPreset) {
      case _TrussPreset.triangle:
        nodes.addAll([
          TrussNode(0, 0),
          TrussNode(span, 0),
          TrussNode(span / 2, height),
        ]);
        addMember(0, 1);
        addMember(0, 2);
        addMember(1, 2);
      case _TrussPreset.pratt:
        for (var i = 0; i <= 4; i++) {
          nodes.add(TrussNode(span * i / 4, 0));
        }
        for (var i = 1; i <= 3; i++) {
          nodes.add(TrussNode(span * i / 4, height));
        }
        pin = 0;
        roller = 4;
        for (var i = 0; i < 4; i++) {
          addMember(i, i + 1);
        }
        for (var i = 5; i < 7; i++) {
          addMember(i, i + 1);
        }
        for (var i = 0; i < 3; i++) {
          addMember(i + 1, i + 5);
        }
        addMember(0, 5);
        addMember(2, 5);
        addMember(2, 7);
        addMember(4, 7);
      case _TrussPreset.warren:
        for (var i = 0; i <= 4; i++) {
          nodes.add(TrussNode(span * i / 4, 0));
        }
        for (var i = 0; i < 4; i++) {
          nodes.add(TrussNode(span * (i + .5) / 4, height));
        }
        pin = 0;
        roller = 4;
        for (var i = 0; i < 4; i++) {
          addMember(i, i + 1);
        }
        for (var i = 5; i < 8; i++) {
          addMember(i, i + 1);
        }
        for (var i = 0; i < 4; i++) {
          addMember(i, i + 5);
          addMember(i + 1, i + 5);
        }
    }
    final loadedNodes = [
      for (var i = 0; i < nodes.length; i++)
        TrussNode(
          nodes[i].x,
          nodes[i].y,
          loadY: loads != null && i < loads.length ? -loads[i] : 0,
        ),
    ];
    return TrussModel(
      nodes: loadedNodes,
      members: members,
      pinNode: pin,
      rollerNode: roller,
    );
  }

  void _resetTrussLoads() {
    for (final controller in _loadControllers) {
      controller.dispose();
    }
    _loadControllers = [];
    final model = _makeTruss();
    for (var i = 0; i < model.nodes.length; i++) {
      final isLoaded = _trussPreset == _TrussPreset.triangle ? i == 2 : i >= 5;
      _loadControllers.add(TextEditingController(text: isLoaded ? '20' : '0'));
    }
  }

  TrussModel? get _trussModel {
    final span = double.tryParse(_spanController.text);
    final height = double.tryParse(_heightController.text);
    final loads = _loadControllers
        .map((controller) => double.tryParse(controller.text))
        .toList();
    if (span == null ||
        height == null ||
        !span.isFinite ||
        !height.isFinite ||
        span <= 0 ||
        height <= 0 ||
        loads.any((load) => load == null || !load.isFinite)) {
      return null;
    }
    return _makeTruss(loads: loads.cast<double>());
  }

  String? get _trussError {
    if (_trussModel != null) return null;
    return 'أدخل طولاً وارتفاعاً موجبين وأحمالاً رأسية رقمية عند العقد.';
  }

  TrussResult? get _trussResult {
    final model = _trussModel;
    if (model == null) return null;
    try {
      return solveTruss(model);
    } on ArgumentError {
      return null;
    } on StateError {
      return null;
    }
  }

  Future<void> _exportTruss(TrussModel model) async {
    final entities = <DxfEntity>[];
    for (final member in model.members) {
      final start = model.nodes[member.start];
      final end = model.nodes[member.end];
      entities.add(DxfLine(DxfPoint(start.x, start.y), DxfPoint(end.x, end.y)));
      final center = DxfPoint((start.x + end.x) / 2, (start.y + end.y) / 2);
      entities.add(DxfText(center, member.label, 0.12));
    }
    for (var i = 0; i < model.nodes.length; i++) {
      final node = model.nodes[i];
      entities.add(DxfCircle(DxfPoint(node.x, node.y), 0.045, layer: 'NODES'));
      entities.add(
        DxfText(DxfPoint(node.x + 0.06, node.y + 0.06), 'J${i + 1}', 0.12),
      );
    }
    try {
      await downloadDxf(entities);
    } on UnsupportedError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'التنزيل غير متاح.')),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _sectionFields.values) {
      controller.dispose();
    }
    for (final part in _customParts) {
      for (final controller in part.values) {
        controller.dispose();
      }
    }
    for (final controller in _loadControllers) {
      controller.dispose();
    }
    _spanController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = _sectionParts;
    final sectionResult = _sectionResult;
    final trussModel = _trussModel;
    final trussResult = _trussResult;
    return LabPage(
      eyebrow: 'مختبر المرحلة الأولى',
      title: 'مختبر الميكانيك الهندسي (Statics)',
      description: context.beamText(
        'حلل الجملونات والمقاطع واتزان القوى.',
        'Analyze trusses, sections, and force equilibrium.',
      ),
      icon: Icons.architecture_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTool(
            preset: _sectionPreset,
            fields: _sectionFields,
            parts: parts,
            customParts: _customParts,
            result: sectionResult,
            error: _sectionError,
            onPresetChanged: (preset) =>
                setState(() => _sectionPreset = preset),
            onChanged: () => setState(() {}),
            onAddPart: () => setState(() => _customParts.add(_newRectPart())),
            onRemovePart: (index) {
              if (_customParts.length == 1) return;
              setState(() {
                final removed = _customParts.removeAt(index);
                for (final controller in removed.values) {
                  controller.dispose();
                }
              });
            },
          ),
          const SizedBox(height: 18),
          _TrussTool(
            preset: _trussPreset,
            spanController: _spanController,
            heightController: _heightController,
            loadControllers: _loadControllers,
            model: trussModel,
            result: trussResult,
            error: _trussError,
            onPresetChanged: (preset) => setState(() {
              _trussPreset = preset;
              _resetTrussLoads();
            }),
            onChanged: () => setState(() {}),
          ),
          if (trussModel != null && trussResult != null) ...[
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              key: const ValueKey('truss-dxf-export'),
              onPressed: () => _exportTruss(trussModel),
              icon: const Icon(Icons.file_download_outlined),
              label: const Text('تصدير الجملون إلى AutoCAD (.dxf)'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTool extends StatelessWidget {
  const _SectionTool({
    required this.preset,
    required this.fields,
    required this.parts,
    required this.customParts,
    required this.result,
    required this.error,
    required this.onPresetChanged,
    required this.onChanged,
    required this.onAddPart,
    required this.onRemovePart,
  });

  final _SectionPreset preset;
  final Map<String, TextEditingController> fields;
  final List<RectPart> parts;
  final List<Map<String, TextEditingController>> customParts;
  final SectionResult? result;
  final String? error;
  final ValueChanged<_SectionPreset> onPresetChanged;
  final VoidCallback onChanged;
  final VoidCallback onAddPart;
  final ValueChanged<int> onRemovePart;

  @override
  Widget build(BuildContext context) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'مركز الثقل وعزم القصور الذاتي',
          subtitle: 'Centroid & Moment of Inertia',
          icon: Icons.view_in_ar_rounded,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final entry in _SectionPreset.values)
              ChoiceChip(
                label: Text(_sectionName(entry)),
                selected: preset == entry,
                onSelected: (_) => onPresetChanged(entry),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (preset == _SectionPreset.custom) _customInput() else _presetInput(),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final diagram = _diagram();
            final values = _values();
            if (constraints.maxWidth < 850) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [diagram, const SizedBox(height: 14), values],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: diagram),
                const SizedBox(width: 14),
                Expanded(flex: 6, child: values),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _presetInput() {
    final dimensions = <Widget>[
      _numberField('العرض b (mm)', fields['b']!, onChanged, key: 'section-b'),
      _numberField(
        'الارتفاع h (mm)',
        fields['h']!,
        onChanged,
        key: 'section-h',
      ),
    ];
    if (preset != _SectionPreset.rectangle) {
      dimensions
        ..add(_numberField('سمك الجناح tf (mm)', fields['tf']!, onChanged))
        ..add(_numberField('سمك الجذع tw (mm)', fields['tw']!, onChanged));
    }
    return Wrap(spacing: 10, runSpacing: 10, children: dimensions);
  }

  Widget _customInput() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'أضف مستطيلات غير متداخلة أو متجاورة. الإحداثيات x0 وy0 مقاسة من الأصل عند أسفل اليسار (mm).',
        style: TextStyle(color: LabColors.muted, fontSize: 11, height: 1.5),
      ),
      const SizedBox(height: 10),
      for (var i = 0; i < customParts.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  'R${i + 1}',
                  style: TextStyle(color: LabColors.teal),
                ),
              ),
              for (final field in [
                ('b', 'العرض b'),
                ('h', 'الارتفاع h'),
                ('x', 'الإحداثي x0'),
                ('y', 'الإحداثي y0'),
              ])
                SizedBox(
                  width: 130,
                  child: _numberField(
                    '${field.$2} (mm)',
                    customParts[i][field.$1]!,
                    onChanged,
                  ),
                ),
              IconButton(
                tooltip: 'حذف المستطيل',
                onPressed: customParts.length > 1
                    ? () => onRemovePart(i)
                    : null,
                icon: Icon(Icons.delete_outline_rounded, color: LabColors.red),
              ),
            ],
          ),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          onPressed: onAddPart,
          icon: const Icon(Icons.add_rounded),
          label: const Text('إضافة مستطيل'),
        ),
      ),
    ],
  );

  Widget _diagram() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        height: 270,
        decoration: BoxDecoration(
          color: LabColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: LabColors.border),
        ),
        child: result == null
            ? Center(
                child: Text(
                  error ?? 'أدخل أبعاداً صالحة',
                  style: TextStyle(color: LabColors.muted),
                ),
              )
            : CustomPaint(
                painter: SectionShapePainter(parts: parts, result: result!),
                child: const SizedBox.expand(),
              ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        children: [
          _LegendDot(color: LabColors.teal, label: 'المقطع'),
          _LegendDot(color: LabColors.amber, label: 'المحاور المركزية وG'),
        ],
      ),
    ],
  );

  Widget _values() {
    if (result == null) {
      return _errorBox(error ?? 'تعذر حساب خواص المقطع.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Metric(
              label: 'المساحة الكلية A',
              value: '${_format(result!.area)} mm²',
            ),
            _Metric(
              label: 'مركز الثقل x̄',
              value: '${_format(result!.xBar)} mm',
            ),
            _Metric(
              label: 'مركز الثقل ȳ',
              value: '${_format(result!.yBar)} mm',
            ),
            _Metric(
              label: 'Ix حول المحور المركزي',
              value: '${_format(result!.ix)} mm⁴',
            ),
            _Metric(
              label: 'Iy حول المحور المركزي',
              value: '${_format(result!.iy)} mm⁴',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'خطوات الحل: مبرهنة المحاور المتوازية',
          style: TextStyle(color: LabColors.amber, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 18,
            headingRowHeight: 38,
            dataRowMinHeight: 38,
            dataRowMaxHeight: 48,
            columns: const [
              DataColumn(label: Text('الجزء')),
              DataColumn(label: Text('Ai (mm²)')),
              DataColumn(label: Text('xi (mm)')),
              DataColumn(label: Text('yi (mm)')),
              DataColumn(label: Text('Δx (mm)')),
              DataColumn(label: Text('Δy (mm)')),
              DataColumn(label: Text('Ix,i (mm⁴)')),
              DataColumn(label: Text('Iy,i (mm⁴)')),
            ],
            rows: [
              for (var i = 0; i < result!.steps.length; i++)
                DataRow(
                  cells: [
                    DataCell(Text(result!.steps[i].part.label)),
                    DataCell(Text(_format(result!.steps[i].area))),
                    DataCell(Text(_format(result!.steps[i].part.centerX))),
                    DataCell(Text(_format(result!.steps[i].part.centerY))),
                    DataCell(Text(_format(result!.steps[i].dx))),
                    DataCell(Text(_format(result!.steps[i].dy))),
                    DataCell(Text(_format(result!.steps[i].ix))),
                    DataCell(Text(_format(result!.steps[i].iy))),
                  ],
                ),
              DataRow(
                cells: [
                  DataCell(
                    Text('المجموع', style: TextStyle(color: LabColors.teal)),
                  ),
                  DataCell(Text(_format(result!.area))),
                  DataCell(Text(_format(result!.xBar))),
                  DataCell(Text(_format(result!.yBar))),
                  const DataCell(Text('—')),
                  const DataCell(Text('—')),
                  DataCell(
                    Text(
                      _format(result!.ix),
                      style: TextStyle(color: LabColors.teal),
                    ),
                  ),
                  DataCell(
                    Text(
                      _format(result!.iy),
                      style: TextStyle(color: LabColors.teal),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            'Ix = Σ(Ix,i + Ai·Δyi²)     Iy = Σ(Iy,i + Ai·Δxi²)',
            style: TextStyle(color: LabColors.muted, fontSize: 11),
          ),
        ),
      ],
    );
  }

  static String _sectionName(_SectionPreset preset) => switch (preset) {
    _SectionPreset.rectangle => 'مستطيل',
    _SectionPreset.tee => 'مقطع T',
    _SectionPreset.iBeam => 'مقطع I',
    _SectionPreset.channel => 'مقطع C (قناة)',
    _SectionPreset.angle => 'زاوية L',
    _SectionPreset.custom => 'مقطع مركب مخصص',
  };
}

class _TrussTool extends StatelessWidget {
  const _TrussTool({
    required this.preset,
    required this.spanController,
    required this.heightController,
    required this.loadControllers,
    required this.model,
    required this.result,
    required this.error,
    required this.onPresetChanged,
    required this.onChanged,
  });

  final _TrussPreset preset;
  final TextEditingController spanController;
  final TextEditingController heightController;
  final List<TextEditingController> loadControllers;
  final TrussModel? model;
  final TrussResult? result;
  final String? error;
  final ValueChanged<_TrussPreset> onPresetChanged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'محلل الجملونات المستوية',
          subtitle: '2D Truss Solver · Method of Joints',
          icon: Icons.schema_rounded,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final item in _TrussPreset.values)
              ChoiceChip(
                label: Text(_trussName(item)),
                selected: preset == item,
                onSelected: (_) => onPresetChanged(item),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: 160,
              child: _numberField('طول البحر (m)', spanController, onChanged),
            ),
            SizedBox(
              width: 160,
              child: _numberField(
                'ارتفاع الجملون (m)',
                heightController,
                onChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'الأحمال الرأسية عند العقد (kN، موجب للأسفل وسالب للأعلى)',
          style: TextStyle(color: LabColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < loadControllers.length; i++)
              SizedBox(
                width: 112,
                child: _numberField(
                  'J${i + 1} (kN)',
                  loadControllers[i],
                  onChanged,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final drawing = _drawing();
            final analysis = _analysis();
            if (constraints.maxWidth < 850) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [drawing, const SizedBox(height: 14), analysis],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: drawing),
                const SizedBox(width: 14),
                Expanded(flex: 5, child: analysis),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _drawing() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        height: 310,
        decoration: BoxDecoration(
          color: LabColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: LabColors.border),
        ),
        child: model == null || result == null
            ? Center(
                child: Text(
                  error ?? 'تعذر حل الجملون',
                  style: TextStyle(color: LabColors.muted),
                ),
              )
            : CustomPaint(
                painter: TrussPainter(model: model!, result: result!),
                child: const SizedBox.expand(),
              ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        runSpacing: 6,
        children: [
          _LegendDot(color: LabColors.teal, label: 'شد'),
          _LegendDot(color: LabColors.amber, label: 'انضغاط'),
          _LegendDot(color: LabColors.muted, label: 'قوة صفرية'),
          _LegendDot(color: LabColors.red, label: 'حمل'),
        ],
      ),
    ],
  );

  Widget _analysis() {
    if (model == null || result == null) {
      return _errorBox(error ?? 'تعذر حل الجملون؛ تحقق من استقراره.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'ردود الأفعال',
          style: TextStyle(color: LabColors.amber, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Metric(
              label: 'Pin · H',
              value: '${_format(result!.reactionX)} kN',
            ),
            _Metric(
              label: 'Pin · V',
              value: '${_format(result!.reactionPinY)} kN',
            ),
            _Metric(
              label: 'Roller · V',
              value: '${_format(result!.reactionRollerY)} kN',
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'قوى الأعضاء بطريقة العقد',
          style: TextStyle(color: LabColors.amber, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 22,
            headingRowHeight: 38,
            dataRowMinHeight: 38,
            dataRowMaxHeight: 45,
            columns: const [
              DataColumn(label: Text('الضلع')),
              DataColumn(label: Text('القوة (kN)')),
              DataColumn(label: Text('النوع')),
            ],
            rows: [
              for (var i = 0; i < model!.members.length; i++)
                DataRow(
                  cells: [
                    DataCell(Text(model!.members[i].label)),
                    DataCell(Text(_format(result!.memberForces[i]))),
                    DataCell(
                      Text(
                        result!.memberForces[i].abs() < 1e-7
                            ? 'قوة صفرية'
                            : result!.memberForces[i] > 0
                            ? 'شد'
                            : 'انضغاط',
                        style: TextStyle(
                          color: result!.memberForces[i].abs() < 1e-7
                              ? LabColors.muted
                              : result!.memberForces[i] > 0
                              ? LabColors.teal
                              : LabColors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  static String _trussName(_TrussPreset preset) => switch (preset) {
    _TrussPreset.triangle => 'جملون مثلث بسيط',
    _TrussPreset.pratt => 'Pratt',
    _TrussPreset.warren => 'Warren',
  };
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 130),
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: LabColors.background,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: LabColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: LabColors.muted, fontSize: 10)),
        const SizedBox(height: 4),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: TextStyle(
              color: LabColors.teal,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ],
    ),
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(color: LabColors.muted, fontSize: 10)),
    ],
  );
}

Widget _numberField(
  String label,
  TextEditingController controller,
  VoidCallback onChanged, {
  String? key,
}) => TextField(
  key: key == null ? null : ValueKey(key),
  controller: controller,
  keyboardType: const TextInputType.numberWithOptions(
    decimal: true,
    signed: true,
  ),
  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*'))],
  onChanged: (_) => onChanged(),
  decoration: InputDecoration(
    labelText: label,
    isDense: true,
    suffixIcon: clearFieldButton(controller, onChanged),
  ),
);

Widget _errorBox(String message) => Container(
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(
    color: LabColors.red.withValues(alpha: .08),
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: LabColors.red.withValues(alpha: .35)),
  ),
  child: Text(message, style: TextStyle(color: LabColors.red, fontSize: 12)),
);

String _format(double value) {
  if (!value.isFinite) return '—';
  return value.toStringAsFixed(2);
}
