import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/frame_truss_dsm.dart';
import '../widgets/step_by_step_solution_tile.dart';

class FrameTrussAnalyzerScreen extends StatefulWidget {
  const FrameTrussAnalyzerScreen({super.key});

  @override
  State<FrameTrussAnalyzerScreen> createState() =>
      _FrameTrussAnalyzerScreenState();
}

class _FrameTrussAnalyzerScreenState extends State<FrameTrussAnalyzerScreen> {
  late DsmModel _model = _portalFrame();
  DsmResult? _result;
  String? _analysisError;
  int _selectedNode = 2;
  int _selectedMember = 1;
  bool _showDeflectedShape = true;
  bool _showReactions = true;
  bool _showMemberForces = true;

  final _nodeX = TextEditingController();
  final _nodeY = TextEditingController();
  final _loadX = TextEditingController();
  final _loadY = TextEditingController();
  final _loadMoment = TextEditingController();
  final _memberE = TextEditingController(text: '200');
  final _memberA = TextEditingController(text: '30');
  final _memberI = TextEditingController(text: '8000');

  String _t(String ar, String en) => context.beamText(ar, en);

  @override
  void initState() {
    super.initState();
    _syncEditors();
    _analyze();
  }

  @override
  void dispose() {
    for (final controller in [
      _nodeX,
      _nodeY,
      _loadX,
      _loadY,
      _loadMoment,
      _memberE,
      _memberA,
      _memberI,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  DsmModel _portalFrame() => const DsmModel(
    type: DsmStructureType.frame,
    nodes: [
      DsmNode(x: 0, y: 0, fixX: true, fixY: true, fixRotation: true),
      DsmNode(x: 0, y: 4),
      DsmNode(x: 6, y: 4, loadX: 0, loadY: -30),
      DsmNode(x: 6, y: 0, fixX: true, fixY: true, fixRotation: true),
    ],
    members: [
      DsmMember(start: 0, end: 1),
      DsmMember(start: 1, end: 2),
      DsmMember(start: 2, end: 3),
    ],
  );

  DsmModel _trussPreset({required bool warren}) => DsmModel(
    type: DsmStructureType.truss,
    nodes: [
      const DsmNode(x: 0, y: 0, fixX: true, fixY: true),
      const DsmNode(x: 2, y: 0, fixY: true),
      const DsmNode(x: 4, y: 0, fixY: true),
      const DsmNode(x: 6, y: 0, fixX: true, fixY: true, loadY: -20),
      const DsmNode(x: 1, y: 2, loadY: -15),
      const DsmNode(x: 3, y: 2, loadY: -15),
      const DsmNode(x: 5, y: 2, loadY: -15),
    ],
    members: [
      const DsmMember(start: 0, end: 1),
      const DsmMember(start: 1, end: 2),
      const DsmMember(start: 2, end: 3),
      const DsmMember(start: 4, end: 5),
      const DsmMember(start: 5, end: 6),
      const DsmMember(start: 0, end: 4),
      const DsmMember(start: 4, end: 1),
      const DsmMember(start: 1, end: 5),
      const DsmMember(start: 5, end: 2),
      const DsmMember(start: 2, end: 6),
      const DsmMember(start: 6, end: 3),
      if (!warren) ...[
        const DsmMember(start: 0, end: 5),
        const DsmMember(start: 5, end: 3),
      ],
    ],
  );

  void _syncEditors() {
    if (_model.nodes.isNotEmpty) {
      _selectedNode = _selectedNode.clamp(0, _model.nodes.length - 1);
      final node = _model.nodes[_selectedNode];
      _nodeX.text = node.x.toStringAsFixed(2);
      _nodeY.text = node.y.toStringAsFixed(2);
      _loadX.text = node.loadX.toStringAsFixed(2);
      _loadY.text = node.loadY.toStringAsFixed(2);
      _loadMoment.text = node.loadMoment.toStringAsFixed(2);
    }
    if (_model.members.isNotEmpty) {
      _selectedMember = _selectedMember.clamp(0, _model.members.length - 1);
      final member = _model.members[_selectedMember];
      _memberE.text = member.elasticModulusGpa.toStringAsFixed(0);
      _memberA.text = member.areaCm2.toStringAsFixed(1);
      _memberI.text = member.inertiaCm4.toStringAsFixed(0);
    }
  }

  void _analyze() {
    try {
      _result = solveFrameTruss(_model);
      _analysisError = null;
    } on ArgumentError catch (error) {
      _result = null;
      _analysisError = error.message.toString();
    } on StateError catch (error) {
      _result = null;
      _analysisError = error.message;
    }
  }

  void _replaceNode(int index, DsmNode node) {
    final nodes = [..._model.nodes];
    nodes[index] = node;
    _model = _model.copyWith(nodes: nodes);
    _analyze();
  }

  void _updateSelectedNode() {
    final x = double.tryParse(_nodeX.text);
    final y = double.tryParse(_nodeY.text);
    final px = double.tryParse(_loadX.text);
    final py = double.tryParse(_loadY.text);
    final moment = double.tryParse(_loadMoment.text);
    if ([
      x,
      y,
      px,
      py,
      moment,
    ].any((value) => value == null || !value.isFinite)) {
      setState(
        () => _analysisError = _t(
          'أدخل قيمًا رقمية صالحة للعقدة والحمل.',
          'Enter valid numeric node coordinates and loads.',
        ),
      );
      return;
    }
    final node = _model.nodes[_selectedNode];
    setState(() {
      _replaceNode(
        _selectedNode,
        node.copyWith(x: x, y: y, loadX: px, loadY: py, loadMoment: moment),
      );
    });
  }

  void _applyMemberProperties() {
    final e = double.tryParse(_memberE.text);
    final area = double.tryParse(_memberA.text);
    final inertia = double.tryParse(_memberI.text);
    if ([
      e,
      area,
      inertia,
    ].any((value) => value == null || !value.isFinite || value <= 0)) {
      setState(
        () => _analysisError = _t(
          'يجب أن تكون خواص المقطع موجبة.',
          'Member properties must be positive finite values.',
        ),
      );
      return;
    }
    final members = [..._model.members];
    members[_selectedMember] = members[_selectedMember].copyWith(
      elasticModulusGpa: e,
      areaCm2: area,
      inertiaCm4: inertia,
    );
    setState(() {
      _model = _model.copyWith(members: members);
      _analyze();
    });
  }

  void _toggleSupport(String dof) {
    final node = _model.nodes[_selectedNode];
    final updated = switch (dof) {
      'x' => node.copyWith(fixX: !node.fixX),
      'y' => node.copyWith(fixY: !node.fixY),
      _ => node.copyWith(fixRotation: !node.fixRotation),
    };
    setState(() => _replaceNode(_selectedNode, updated));
    _syncEditors();
  }

  void _addNode() {
    final nodes = [
      ..._model.nodes,
      DsmNode(
        x: (_model.nodes.map((node) => node.x).reduce(math.max) + 1).toDouble(),
        y: 0,
      ),
    ];
    setState(() {
      _model = _model.copyWith(nodes: nodes);
      _selectedNode = nodes.length - 1;
      _syncEditors();
      _analyze();
    });
  }

  void _addMember() {
    if (_model.nodes.length < 2) return;
    var end = (_selectedNode + 1) % _model.nodes.length;
    if (_model.nodes[_selectedNode].x == _model.nodes[end].x &&
        _model.nodes[_selectedNode].y == _model.nodes[end].y) {
      end = (_selectedNode + 2) % _model.nodes.length;
    }
    setState(() {
      _model = _model.copyWith(
        members: [
          ..._model.members,
          DsmMember(start: _selectedNode, end: end),
        ],
      );
      _selectedMember = _model.members.length - 1;
      _syncEditors();
      _analyze();
    });
  }

  void _deleteMember() {
    if (_model.members.length <= 1) return;
    final members = [..._model.members]..removeAt(_selectedMember);
    setState(() {
      _model = _model.copyWith(members: members);
      _selectedMember = _selectedMember.clamp(0, members.length - 1);
      _syncEditors();
      _analyze();
    });
  }

  void _selectPreset(DsmModel model) {
    setState(() {
      _model = model;
      _selectedNode = 0;
      _selectedMember = 0;
      _syncEditors();
      _analyze();
    });
  }

  @override
  Widget build(BuildContext context) => LabPage(
    eyebrow: _t('التحليل الإنشائي', 'Structural analysis'),
    title: _t(
      'محلل الإطارات والجمالونات 2D',
      '2D Frame & Truss Analyzer (DSM)',
    ),
    description: _t(
      'حل وتحليل المنشآت المستوية بطريقة الصلابة المباشرة.',
      'Solve and inspect planar structures using the direct stiffness method.',
    ),
    icon: Icons.account_tree_rounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _modelCard(),
        const SizedBox(height: 12),
        _editorCard(),
        const SizedBox(height: 12),
        _canvasCard(),
        if (_result != null) ...[
          const SizedBox(height: 12),
          _resultCard(_result!),
          const SizedBox(height: 12),
          _stepsCard(_result!),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => _export(_result!),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(
                _t(
                  'تصدير ورقة الحسابات (PDF)',
                  'Export Calculation Sheet (PDF)',
                ),
              ),
            ),
          ),
        ] else if (_analysisError != null)
          _errorCard(_analysisError!),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            _t(
              'تحليل خطي مرن من المرتبة الأولى مع خواص مقطع ثابتة وأحمال عقدية. لا يشمل اللاخطية أو مفاصل داخلية/أحمال موزعة أو تأثيرات المرتبة الثانية. راجع الاتزان والاستقرار وشروط الإسناد قبل اعتماد النتائج.',
              'Linear-elastic first-order analysis with constant member properties and nodal loads. Nonlinearity, internal hinges, distributed member loads, and second-order effects are not included. Verify equilibrium, stability, and support conditions before using results.',
            ),
            style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
          ),
        ),
      ],
    ),
  );

  Widget _modelCard() => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t(
            'نوع التحليل والنماذج السريعة',
            'Analysis type and quick presets',
          ),
          icon: Icons.account_tree_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _presetButton(
              _t('إطار بوابة', 'Portal Frame'),
              () => _selectPreset(_portalFrame()),
            ),
            _presetButton(
              _t('جمالون Warren', 'Warren Truss'),
              () => _selectPreset(_trussPreset(warren: true)),
            ),
            _presetButton(
              _t('جمالون Pratt', 'Pratt Truss'),
              () => _selectPreset(_trussPreset(warren: false)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SegmentedButton<DsmStructureType>(
          segments: [
            ButtonSegment(
              value: DsmStructureType.frame,
              label: Text(_t('إطار 2D', '2D Frame')),
              icon: const Icon(Icons.account_tree_rounded),
            ),
            ButtonSegment(
              value: DsmStructureType.truss,
              label: Text(_t('جمالون 2D', '2D Truss')),
              icon: const Icon(Icons.change_history_rounded),
            ),
          ],
          selected: {_model.type},
          onSelectionChanged: (value) => setState(() {
            _model = _model.copyWith(type: value.first);
            _analyze();
          }),
        ),
      ],
    ),
  );

  Widget _presetButton(String label, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.flash_on_rounded, size: 17),
        label: Text(label),
      );

  Widget _editorCard() => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t(
            'محرر العقد والعناصر والأحمال',
            'Node, member, and load editor',
          ),
          icon: Icons.edit_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 170,
              child: DropdownButtonFormField<int>(
                initialValue: _selectedNode,
                decoration: InputDecoration(
                  labelText: _t('العقدة المحددة', 'Selected node'),
                ),
                items: [
                  for (var index = 0; index < _model.nodes.length; index++)
                    DropdownMenuItem(
                      value: index,
                      child: Text('N${index + 1}'),
                    ),
                ],
                onChanged: (index) {
                  if (index == null) return;
                  setState(() {
                    _selectedNode = index;
                    _syncEditors();
                  });
                },
              ),
            ),
            _field(_nodeX, _t('الإحداثي X', 'Coordinate X'), 'm'),
            _field(_nodeY, _t('الإحداثي Y', 'Coordinate Y'), 'm'),
            _field(_loadX, _t('الحمل Fx', 'Load Fx'), 'kN'),
            _field(_loadY, _t('الحمل Fy', 'Load Fy'), 'kN'),
            if (_model.type == DsmStructureType.frame)
              _field(_loadMoment, _t('العزم Mz', 'Moment Mz'), 'kN·m'),
            FilledButton.tonal(
              onPressed: _updateSelectedNode,
              child: Text(_t('تطبيق', 'Apply')),
            ),
            OutlinedButton.icon(
              onPressed: _addNode,
              icon: const Icon(Icons.add_rounded),
              label: Text(_t('إضافة عقدة', 'Add node')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _supportToggle(
              _t('تثبيت X', 'Fix X'),
              _model.nodes[_selectedNode].fixX,
              () => _toggleSupport('x'),
            ),
            _supportToggle(
              _t('تثبيت Y', 'Fix Y'),
              _model.nodes[_selectedNode].fixY,
              () => _toggleSupport('y'),
            ),
            if (_model.type == DsmStructureType.frame)
              _supportToggle(
                _t('تثبيت الدوران', 'Fix rotation'),
                _model.nodes[_selectedNode].fixRotation,
                () => _toggleSupport('r'),
              ),
          ],
        ),
        const Divider(height: 24),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 170,
              child: DropdownButtonFormField<int>(
                initialValue: _selectedMember,
                decoration: InputDecoration(
                  labelText: _t('العنصر المحدد', 'Selected member'),
                ),
                items: [
                  for (var index = 0; index < _model.members.length; index++)
                    DropdownMenuItem(
                      value: index,
                      child: Text('M${index + 1}'),
                    ),
                ],
                onChanged: (index) {
                  if (index == null) return;
                  setState(() {
                    _selectedMember = index;
                    _syncEditors();
                  });
                },
              ),
            ),
            SizedBox(
              width: 160,
              child: DropdownButtonFormField<int>(
                initialValue: _model.members[_selectedMember].start,
                decoration: InputDecoration(
                  labelText: _t('عقدة البداية', 'Start node'),
                ),
                items: [
                  for (var index = 0; index < _model.nodes.length; index++)
                    DropdownMenuItem(
                      value: index,
                      child: Text('N${index + 1}'),
                    ),
                ],
                onChanged: (index) {
                  if (index == null) return;
                  final members = [..._model.members];
                  members[_selectedMember] = members[_selectedMember].copyWith(
                    start: index,
                  );
                  setState(() {
                    _model = _model.copyWith(members: members);
                    _analyze();
                  });
                },
              ),
            ),
            SizedBox(
              width: 160,
              child: DropdownButtonFormField<int>(
                initialValue: _model.members[_selectedMember].end,
                decoration: InputDecoration(
                  labelText: _t('عقدة النهاية', 'End node'),
                ),
                items: [
                  for (var index = 0; index < _model.nodes.length; index++)
                    DropdownMenuItem(
                      value: index,
                      child: Text('N${index + 1}'),
                    ),
                ],
                onChanged: (index) {
                  if (index == null) return;
                  final members = [..._model.members];
                  members[_selectedMember] = members[_selectedMember].copyWith(
                    end: index,
                  );
                  setState(() {
                    _model = _model.copyWith(members: members);
                    _analyze();
                  });
                },
              ),
            ),
            _field(_memberE, _t('معامل المرونة E', 'Elastic modulus E'), 'GPa'),
            _field(_memberA, _t('المساحة A', 'Area A'), 'cm²'),
            if (_model.type == DsmStructureType.frame)
              _field(_memberI, _t('عزم القصور I', 'Inertia I'), 'cm⁴'),
            FilledButton.tonal(
              onPressed: _applyMemberProperties,
              child: Text(_t('تطبيق الخواص', 'Apply properties')),
            ),
            OutlinedButton.icon(
              onPressed: _addMember,
              icon: const Icon(Icons.add_rounded),
              label: Text(_t('إضافة عنصر', 'Add member')),
            ),
            IconButton(
              tooltip: _t('حذف العنصر', 'Delete member'),
              onPressed: _model.members.length > 1 ? _deleteMember : null,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _supportToggle(String label, bool selected, VoidCallback onPressed) =>
      FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onPressed(),
        selectedColor: LabColors.selectedBlue,
        checkmarkColor: LabColors.teal,
      );

  Widget _field(TextEditingController controller, String label, String unit) =>
      SizedBox(
        width: 155,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(labelText: label, suffixText: unit),
          ),
        ),
      );

  Widget _canvasCard() => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t(
            'المخطط الإنشائي التفاعلي',
            'Interactive structural canvas',
          ),
          subtitle: _t(
            'انقر على عقدة لاختيارها؛ اسحب للتنقل وكبّر للتقريب.',
            'Tap a node to select; pan and pinch to zoom.',
          ),
          icon: Icons.gesture_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 4,
          children: [
            _displayToggle(
              _t('الشكل المشوه', 'Deflected shape'),
              _showDeflectedShape,
              (value) => setState(() => _showDeflectedShape = value),
            ),
            _displayToggle(
              _t('ردود الأفعال', 'Reactions'),
              _showReactions,
              (value) => setState(() => _showReactions = value),
            ),
            _displayToggle(
              _t('قوى العناصر', 'Member forces'),
              _showMemberForces,
              (value) => setState(() => _showMemberForces = value),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            color: LabColors.background,
            height: 430,
            child: InteractiveViewer(
              minScale: .65,
              maxScale: 3.5,
              boundaryMargin: const EdgeInsets.all(100),
              child: SizedBox(
                width: 900,
                height: 500,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    final index = _nearestNode(details.localPosition);
                    if (index == null) return;
                    setState(() {
                      _selectedNode = index;
                      _syncEditors();
                    });
                  },
                  child: CustomPaint(
                    painter: _StructurePainter(
                      model: _model,
                      result: _result,
                      selectedNode: _selectedNode,
                      showDeflectedShape: _showDeflectedShape,
                      showReactions: _showReactions,
                      showMemberForces: _showMemberForces,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_analysisError != null) ...[
          const SizedBox(height: 8),
          Text(_analysisError!, style: TextStyle(color: LabColors.red)),
        ],
      ],
    ),
  );

  int? _nearestNode(Offset position) {
    final transform = _StructureTransform(_model.nodes, const Size(900, 500));
    final hitRadius = 24.0;
    var bestDistance = hitRadius;
    int? best;
    for (var index = 0; index < _model.nodes.length; index++) {
      final screen = transform.point(
        Offset(_model.nodes[index].x, _model.nodes[index].y),
      );
      final distance = (screen - position).distance;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = index;
      }
    }
    return best;
  }

  Widget _displayToggle(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeTrackColor: LabColors.teal,
      ),
      Text(label, style: TextStyle(color: LabColors.muted, fontSize: 11)),
    ],
  );

  Widget _resultCard(DsmResult result) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _t('نتائج التحليل', 'Analysis results'),
          icon: Icons.analytics_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _metric(_t('عدد العقد', 'Nodes'), '${_model.nodes.length}', ''),
            _metric(
              _t('عدد العناصر', 'Members'),
              '${_model.members.length}',
              '',
            ),
            _metric(
              _t('أكبر إزاحة انتقالية', 'Maximum translation'),
              _maxTranslation(result).toStringAsExponential(2),
              'm',
            ),
            _metric(
              _t('مجموع ردود الأفعال X / Y', 'Total reactions X / Y'),
              '${result.reactions.fold<double>(0, (s, r) => s + r[0]).toStringAsFixed(2)} / ${result.reactions.fold<double>(0, (s, r) => s + r[1]).toStringAsFixed(2)}',
              'kN',
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _t(
            'فحوص الاتزان: ΣFx = ${result.equilibriumResidualX.toStringAsExponential(2)} kN · ΣFy = ${result.equilibriumResidualY.toStringAsExponential(2)} kN · ΣM = ${result.equilibriumResidualMoment.toStringAsExponential(2)} kN·m',
            'Equilibrium residuals: ΣFx = ${result.equilibriumResidualX.toStringAsExponential(2)} kN · ΣFy = ${result.equilibriumResidualY.toStringAsExponential(2)} kN · ΣM = ${result.equilibriumResidualMoment.toStringAsExponential(2)} kN·m',
          ),
          style: TextStyle(color: LabColors.teal, fontSize: 11),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(_t('العنصر', 'Member'))),
              DataColumn(label: Text(_t('محوري kN', 'Axial kN'))),
              if (_model.type == DsmStructureType.frame) ...[
                DataColumn(label: Text(_t('أقصى قص kN', 'Max shear kN'))),
                DataColumn(label: Text(_t('أقصى عزم kN·m', 'Max moment kN·m'))),
              ],
            ],
            rows: [
              for (var index = 0; index < result.memberResults.length; index++)
                DataRow(
                  cells: [
                    DataCell(Text('M${index + 1}')),
                    DataCell(
                      Text(
                        result.memberResults[index].axialKn.toStringAsFixed(2),
                      ),
                    ),
                    if (_model.type == DsmStructureType.frame) ...[
                      DataCell(
                        Text(
                          result.memberResults[index].maxShearKn
                              .toStringAsFixed(2),
                        ),
                      ),
                      DataCell(
                        Text(
                          result.memberResults[index].maxMomentKnM
                              .toStringAsFixed(2),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (var index = 0; index < _model.nodes.length; index++)
          if (_model.nodes[index].fixX ||
              _model.nodes[index].fixY ||
              _model.nodes[index].fixRotation)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                'N${index + 1} · Rx ${result.reactions[index][0].toStringAsFixed(2)} kN · Ry ${result.reactions[index][1].toStringAsFixed(2)} kN · Mz ${result.reactions[index][2].toStringAsFixed(2)} kN·m',
                style: TextStyle(color: LabColors.text, fontSize: 11),
              ),
            ),
      ],
    ),
  );

  double _maxTranslation(DsmResult result) => result.displacements
      .map(
        (displacement) => math.sqrt(
          displacement[0] * displacement[0] + displacement[1] * displacement[1],
        ),
      )
      .reduce(math.max);

  Widget _metric(String label, String value, String unit) => Container(
    constraints: const BoxConstraints(minWidth: 140),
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
        const SizedBox(height: 4),
        Text(
          '$value $unit',
          style: TextStyle(color: LabColors.teal, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _stepsCard(DsmResult result) => StepByStepSolutionTile(
    children: [
      _step(
        _t('درجات الحرية', 'Degrees of freedom'),
        _model.type == DsmStructureType.frame
            ? _t(
                'لكل عقدة (ux, uy, θz)، إجمالي ${_model.nodes.length * 3} درجة حرية قبل القيود.',
                'Each node has (ux, uy, θz), for ${_model.nodes.length * 3} total DOFs before restraints.',
              )
            : _t(
                'لكل عقدة (ux, uy)، إجمالي ${_model.nodes.length * 2} درجة حرية قبل القيود.',
                'Each node has (ux, uy), for ${_model.nodes.length * 2} total DOFs before restraints.',
              ),
      ),
      _step(
        _t('مصفوفة العنصر المحلية', 'Local member stiffness'),
        _model.type == DsmStructureType.frame
            ? 'EA/L and 12EI/L³, 6EI/L², 4EI/L, 2EI/L terms are assembled from E, A, I, and each member length.'
            : 'k_local = (EA/L)[[1,−1],[−1,1]] along each member axis.',
      ),
      _step(
        _t('التحويل والتجميع', 'Transformation and assembly'),
        _t(
          'تُحوّل مصفوفة كل عنصر إلى الإحداثيات العامة بواسطة TᵀkT ثم تجمع في K.',
          'Each element is transformed to global coordinates using TᵀkT, then assembled into K.',
        ),
      ),
      _step(
        _t('شروط الإسناد والحل', 'Supports and solution'),
        'Apply restraints and solve Kff·uf = Ff for ${result.freeDofCount} free DOFs using pivoted Gaussian elimination.',
      ),
      _step(
        _t('الإزاحات وردود الأفعال', 'Displacements and reactions'),
        'u = ${_maxTranslation(result).toStringAsExponential(3)} m max translation; reactions from R = Ku − F; equilibrium residuals ΣFx=${result.equilibriumResidualX.toStringAsExponential(2)} kN, ΣFy=${result.equilibriumResidualY.toStringAsExponential(2)} kN.',
      ),
      _step(
        _t('قوى نهايات العناصر', 'Member end forces'),
        _t(
          'تستخرج القوى الداخلية المحلية من q = k_local·(T·u_element)؛ تعرض القوة المحورية والقص والعزوم الطرفية.',
          'Local end forces are recovered from q = k_local·(T·u_element); axial, shear, and end moments are reported.',
        ),
      ),
    ],
  );

  Widget _step(String title, String detail) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: TextStyle(color: LabColors.amber)),
        const SizedBox(height: 3),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            detail,
            style: TextStyle(color: LabColors.text, fontSize: 11, height: 1.5),
          ),
        ),
      ],
    ),
  );

  Widget _errorCard(String error) => LabCard(
    child: Row(
      children: [
        Icon(Icons.error_outline_rounded, color: LabColors.red),
        const SizedBox(width: 8),
        Expanded(
          child: Text(error, style: TextStyle(color: LabColors.red)),
        ),
      ],
    ),
  );

  Future<void> _export(DsmResult result) async {
    try {
      await exportCalculationPdf(
        title: _t(
          'تحليل الإطارات والجمالونات بطريقة الصلابة المباشرة',
          '2D Frame and Truss Direct Stiffness Analysis',
        ),
        fileName: 'frame_truss_dsm_calculation_sheet.pdf',
        isArabic: context.isBeamArabic,
        inputs: [
          'Structure type = ${_model.type.name}',
          'Nodes = ${_model.nodes.length}; members = ${_model.members.length}',
          for (var index = 0; index < _model.nodes.length; index++)
            'N${index + 1}: x=${_model.nodes[index].x} m; y=${_model.nodes[index].y} m; Fx=${_model.nodes[index].loadX} kN; Fy=${_model.nodes[index].loadY} kN; Mz=${_model.nodes[index].loadMoment} kN.m; supports=${_model.nodes[index].fixX ? 'x' : ''}${_model.nodes[index].fixY ? 'y' : ''}${_model.nodes[index].fixRotation ? 'rz' : ''}',
          for (var index = 0; index < _model.members.length; index++)
            'M${index + 1}: N${_model.members[index].start + 1} -> N${_model.members[index].end + 1}; E=${_model.members[index].elasticModulusGpa} GPa; A=${_model.members[index].areaCm2} cm2; I=${_model.members[index].inertiaCm4} cm4',
        ],
        steps: [
          'Global DOFs = ${_model.nodes.length * (_model.type == DsmStructureType.frame ? 3 : 2)}; free DOFs = ${result.freeDofCount}',
          'Transform local element stiffness to global coordinates, assemble K, apply supports, and solve Kff uf = Ff.',
          'Recover reactions R = Ku - F and member local end actions q = klocal T uelement.',
          'Equilibrium residuals: ΣFx=${result.equilibriumResidualX.toStringAsExponential(3)} kN; ΣFy=${result.equilibriumResidualY.toStringAsExponential(3)} kN; ΣM=${result.equilibriumResidualMoment.toStringAsExponential(3)} kN.m',
        ],
        results: [
          for (var index = 0; index < result.displacements.length; index++)
            'N${index + 1}: ux=${result.displacements[index][0].toStringAsExponential(4)} m; uy=${result.displacements[index][1].toStringAsExponential(4)} m; rz=${result.displacements[index].length > 2 ? result.displacements[index][2].toStringAsExponential(4) : 'n/a'}',
          for (var index = 0; index < result.memberResults.length; index++)
            'M${index + 1}: axial=${result.memberResults[index].axialKn.toStringAsFixed(2)} kN; shear=${result.memberResults[index].maxShearKn.toStringAsFixed(2)} kN; moment=${result.memberResults[index].maxMomentKnM.toStringAsFixed(2)} kN.m',
          for (var index = 0; index < result.reactions.length; index++)
            if (result.reactions[index].any((value) => value != 0))
              'N${index + 1} reaction: Rx=${result.reactions[index][0].toStringAsFixed(2)} kN; Ry=${result.reactions[index][1].toStringAsFixed(2)} kN; Mz=${result.reactions[index][2].toStringAsFixed(2)} kN.m',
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

class _StructurePainter extends CustomPainter {
  const _StructurePainter({
    required this.model,
    required this.result,
    required this.selectedNode,
    required this.showDeflectedShape,
    required this.showReactions,
    required this.showMemberForces,
  });

  final DsmModel model;
  final DsmResult? result;
  final int selectedNode;
  final bool showDeflectedShape;
  final bool showReactions;
  final bool showMemberForces;

  @override
  void paint(Canvas canvas, Size size) {
    final transform = _StructureTransform(model.nodes, size);
    final memberPaint = Paint()
      ..color = LabColors.teal
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    // ignore: unused_local_variable`n// ignore: unused_local_variable
 Paint()
      ..color = LabColors.amber
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < model.members.length; index++) {
      final member = model.members[index];
      final start = transform.point(
        Offset(model.nodes[member.start].x, model.nodes[member.start].y),
      );
      final end = transform.point(
        Offset(model.nodes[member.end].x, model.nodes[member.end].y),
      );
      canvas.drawLine(start, end, memberPaint);
      _label(
        canvas,
        'M${index + 1}',
        Offset.lerp(start, end, .5)!,
        LabColors.text,
      );
      if (showMemberForces && result != null) {
        final force = result!.memberResults[index];
        final center = Offset.lerp(start, end, .5)!;
        final label = model.type == DsmStructureType.frame
            ? 'N ${force.axialKn.toStringAsFixed(1)}  V ${force.maxShearKn.toStringAsFixed(1)}  M ${force.maxMomentKnM.toStringAsFixed(1)}'
            : 'N ${force.axialKn.toStringAsFixed(1)} kN';
        _label(canvas, label, center + const Offset(0, -20), LabColors.amber);
      }
      if (showDeflectedShape && result != null) {
        final deflectedStart = _deflectedPoint(member.start, transform);
        final deflectedEnd = _deflectedPoint(member.end, transform);
        canvas.drawLine(
          deflectedStart,
          deflectedEnd,
          Paint()
            ..color = LabColors.red
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );
      }
    }
    for (var index = 0; index < model.nodes.length; index++) {
      final node = model.nodes[index];
      final point = transform.point(Offset(node.x, node.y));
      canvas.drawCircle(
        point,
        index == selectedNode ? 8 : 6,
        Paint()
          ..color = index == selectedNode ? LabColors.amber : LabColors.text,
      );
      _label(
        canvas,
        'N${index + 1}',
        point + const Offset(8, -16),
        LabColors.text,
      );
      _drawSupport(canvas, point, node);
      if (node.loadX != 0) {
        _arrow(
          canvas,
          point,
          Offset(node.loadX.sign * -28, 0),
          '${node.loadX.toStringAsFixed(1)} kN',
          LabColors.amber,
        );
      }
      if (node.loadY != 0) {
        _arrow(
          canvas,
          point,
          Offset(0, node.loadY.sign * -34),
          '${node.loadY.toStringAsFixed(1)} kN',
          LabColors.amber,
        );
      }
      if (node.loadMoment != 0 && model.type == DsmStructureType.frame) {
        _label(
          canvas,
          '↻ ${node.loadMoment.toStringAsFixed(1)} kN·m',
          point + const Offset(14, 14),
          LabColors.amber,
        );
      }
      if (showReactions && result != null) {
        final reaction = result!.reactions[index];
        if (reaction[0] != 0 || reaction[1] != 0) {
          _label(
            canvas,
            'R ${reaction[0].toStringAsFixed(1)}, ${reaction[1].toStringAsFixed(1)} kN',
            point + const Offset(8, 24),
            LabColors.teal,
          );
        }
      }
    }
  }

  Offset _deflectedPoint(int index, _StructureTransform transform) {
    final node = model.nodes[index];
    final displacement = result!.displacements[index];
    final scale = transform.scale * 20;
    return transform.point(
      Offset(
        node.x + displacement[0] * scale,
        node.y + displacement[1] * scale,
      ),
    );
  }

  void _drawSupport(Canvas canvas, Offset point, DsmNode node) {
    if (!node.fixX && !node.fixY && !node.fixRotation) return;
    final supportPaint = Paint()
      ..color = LabColors.muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    if (node.fixX && node.fixY) {
      final path = Path()
        ..moveTo(point.dx, point.dy + 3)
        ..lineTo(point.dx - 11, point.dy + 20)
        ..lineTo(point.dx + 11, point.dy + 20)
        ..close();
      canvas.drawPath(path, supportPaint);
      canvas.drawLine(
        Offset(point.dx - 15, point.dy + 22),
        Offset(point.dx + 15, point.dy + 22),
        supportPaint,
      );
      if (node.fixRotation) {
        canvas.drawRect(
          Rect.fromLTWH(point.dx - 12, point.dy + 2, 24, 8),
          Paint()..color = LabColors.muted.withValues(alpha: .25),
        );
      }
    } else {
      if (node.fixX) {
        canvas.drawLine(
          Offset(point.dx - 20, point.dy - 8),
          Offset(point.dx - 20, point.dy + 8),
          supportPaint,
        );
        canvas.drawLine(
          Offset(point.dx - 20, point.dy - 8),
          Offset(point.dx - 9, point.dy),
          supportPaint,
        );
        canvas.drawLine(
          Offset(point.dx - 20, point.dy + 8),
          Offset(point.dx - 9, point.dy),
          supportPaint,
        );
      }
      if (node.fixY) {
        canvas.drawCircle(Offset(point.dx, point.dy + 15), 7, supportPaint);
        canvas.drawLine(
          Offset(point.dx - 12, point.dy + 24),
          Offset(point.dx + 12, point.dy + 24),
          supportPaint,
        );
      }
    }
  }

  void _arrow(
    Canvas canvas,
    Offset start,
    Offset delta,
    String label,
    Color color,
  ) {
    final end = start + delta;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, paint);
    final direction = (start - end) / (start - end).distance;
    final side = Offset(-direction.dy, direction.dx);
    canvas.drawLine(end, end + direction * 8 + side * 4, paint);
    canvas.drawLine(end, end + direction * 8 - side * 4, paint);
    _label(
      canvas,
      label,
      Offset.lerp(start, end, .5)! + const Offset(3, -8),
      color,
    );
  }

  void _label(Canvas canvas, String text, Offset position, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 220);
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _StructurePainter oldDelegate) => true;
}

class _StructureTransform {
  const _StructureTransform(this.nodes, this.size);

  final List<DsmNode> nodes;
  final Size size;

  double get scale {
    final minX = nodes.map((node) => node.x).reduce(math.min);
    final maxX = nodes.map((node) => node.x).reduce(math.max);
    final minY = nodes.map((node) => node.y).reduce(math.min);
    final maxY = nodes.map((node) => node.y).reduce(math.max);
    final spanX = math.max(.5, maxX - minX);
    final spanY = math.max(.5, maxY - minY);
    return math.min((size.width - 180) / spanX, (size.height - 180) / spanY);
  }

  Offset point(Offset position) {
    final minX = nodes.map((node) => node.x).reduce(math.min);
    final maxX = nodes.map((node) => node.x).reduce(math.max);
    final minY = nodes.map((node) => node.y).reduce(math.min);
    final maxY = nodes.map((node) => node.y).reduce(math.max);
    final factor = scale;
    final originX = (size.width - (maxX - minX) * factor) / 2;
    final originY = (size.height - (maxY - minY) * factor) / 2;
    return Offset(
      originX + (position.dx - minX) * factor,
      size.height - originY - (position.dy - minY) * factor,
    );
  }
}
