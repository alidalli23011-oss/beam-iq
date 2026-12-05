import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../models/mesh_model.dart';
import '../widgets/interactive_3d_viewer.dart';

enum StructuralElement { column, footing, beam }

class StructuralLabScreen extends StatefulWidget {
  const StructuralLabScreen({super.key});

  @override
  State<StructuralLabScreen> createState() => _StructuralLabScreenState();
}

class _StructuralLabScreenState extends State<StructuralLabScreen> {
  final _widthController = TextEditingController(text: '0.40');
  final _depthController = TextEditingController(text: '0.40');
  final _heightController = TextEditingController(text: '3.00');
  StructuralElement _element = StructuralElement.column;
  double _bars = 8;
  double _tieSpacing = 150;
  int _resetToken = 0;

  double get _width => _read(_widthController, .4);
  double get _depth => _read(_depthController, .4);
  double get _height => _read(_heightController, 3);
  int get _barCount => _bars.round();
  bool get _valid =>
      [
        double.tryParse(_widthController.text),
        double.tryParse(_depthController.text),
        double.tryParse(_heightController.text),
      ].every(
        (value) => value != null && value.isFinite && value > 0 && value <= 30,
      );

  double _read(TextEditingController controller, double fallback) {
    final value = double.tryParse(controller.text);
    return value != null && value > 0 ? value : fallback;
  }

  void _selectElement(StructuralElement element) {
    setState(() {
      _element = element;
      final values = switch (element) {
        StructuralElement.column => ('0.40', '0.40', '3.00'),
        StructuralElement.footing => ('2.00', '2.00', '0.50'),
        StructuralElement.beam => ('5.00', '0.30', '0.50'),
      };
      _widthController.text = values.$1;
      _depthController.text = values.$2;
      _heightController.text = values.$3;
    });
  }

  @override
  void dispose() {
    _widthController.dispose();
    _depthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _makeScene();
    final volume = _valid ? _width * _depth * _height : null;
    final steelMass = _valid ? _estimateSteelMass() : null;
    return LabPage(
      eyebrow: 'المختبر الإنشائي',
      title: 'عارض الخرسانة والتسليح ثلاثي الأبعاد',
      description: context.beamText(
        'استعرض العنصر الخرساني وقفص التسليح ثلاثي الأبعاد.',
        'Inspect concrete members and reinforcement in 3D.',
      ),
      icon: Icons.view_in_ar_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewer = _viewerPanel(scene);
          final controls = _controlsPanel(volume, steelMass);
          if (constraints.maxWidth < 850) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [viewer, const SizedBox(height: 14), controls],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: viewer),
              const SizedBox(width: 14),
              SizedBox(width: 340, child: controls),
            ],
          );
        },
      ),
    );
  }

  Widget _viewerPanel(List<MeshModel> scene) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: LabSectionTitle(
                  title: 'عارض المجسم والتسليح',
                  subtitle: 'اسحب لتدوير العنصر في الفضاء',
                  icon: Icons.threed_rotation_rounded,
                ),
              ),
              IconButton(
                tooltip: 'إعادة المنظور الأيزومتري',
                onPressed: () => setState(() => _resetToken++),
                icon: Icon(Icons.view_in_ar_rounded, color: LabColors.teal),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Interactive3DViewer(
            key: ValueKey(_element),
            meshes: scene,
            resetToken: _resetToken,
            height: 390,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 15,
            runSpacing: 8,
            children: [
              _LegendDot(color: LabColors.teal, label: 'الخرسانة'),
              _LegendDot(color: LabColors.amber, label: 'حديد التسليح'),
              _LegendDot(color: LabColors.muted, label: 'الكانات'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controlsPanel(double? volume, double? mass) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'تخصيص العنصر',
            subtitle: 'تتحدث النتيجة والمجسم مباشرة',
            icon: Icons.tune_rounded,
          ),
          const SizedBox(height: 15),
          SegmentedButton<StructuralElement>(
            segments: const [
              ButtonSegment(
                value: StructuralElement.column,
                label: Text('عمود'),
                icon: Icon(Icons.view_column_rounded, size: 15),
              ),
              ButtonSegment(
                value: StructuralElement.footing,
                label: Text('قاعدة'),
                icon: Icon(Icons.foundation_rounded, size: 15),
              ),
              ButtonSegment(
                value: StructuralElement.beam,
                label: Text('عتبة'),
                icon: Icon(Icons.horizontal_rule_rounded, size: 15),
              ),
            ],
            selected: {_element},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => _selectElement(selection.first),
          ),
          const SizedBox(height: 16),
          _StructureDimension(
            label: _element == StructuralElement.beam ? 'طول العتبة' : 'العرض',
            controller: _widthController,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          _StructureDimension(
            label: _element == StructuralElement.beam ? 'عرض المقطع' : 'العمق',
            controller: _depthController,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          _StructureDimension(
            label: _element == StructuralElement.column
                ? 'ارتفاع العمود'
                : _element == StructuralElement.footing
                ? 'سمك القاعدة'
                : 'ارتفاع المقطع',
            controller: _heightController,
            onChanged: () => setState(() {}),
          ),
          if (!_valid)
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'أدخل أبعاداً موجبة لا تتجاوز 30 m.',
                style: TextStyle(color: LabColors.red, fontSize: 10),
              ),
            ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'عدد الأسياخ الطولية',
                  style: TextStyle(fontSize: 10),
                ),
              ),
              LtrText(
                '$_barCount bars',
                style: TextStyle(color: LabColors.amber, fontSize: 10),
              ),
            ],
          ),
          Slider(
            value: _bars,
            min: 4,
            max: 16,
            divisions: 12,
            onChanged: (value) => setState(() => _bars = value),
          ),
          Row(
            children: [
              const Expanded(
                child: Text('تباعد الكانات', style: TextStyle(fontSize: 10)),
              ),
              LtrText(
                '${_tieSpacing.round()} mm',
                style: TextStyle(color: LabColors.amber, fontSize: 10),
              ),
            ],
          ),
          Slider(
            value: _tieSpacing,
            min: 100,
            max: 300,
            divisions: 20,
            onChanged: (value) => setState(() => _tieSpacing = value),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'حجم الخرسانة',
                  value: volume?.toStringAsFixed(3),
                  unit: 'm³',
                  icon: Icons.view_in_ar_rounded,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _MetricCard(
                  label: 'وزن الحديد التقريبي',
                  value: mass?.toStringAsFixed(1),
                  unit: 'kg',
                  icon: Icons.straighten_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            'تقدير تعليمي للتسليح: أسياخ طولية Ø16 mm وكانات Ø8 mm، ولا يغني عن تصميم التفصيل الإنشائي.',
            style: TextStyle(color: LabColors.muted, fontSize: 9, height: 1.5),
          ),
        ],
      ),
    );
  }

  List<MeshModel> _makeScene() {
    final length = _width;
    final depth = _depth;
    final height = _height;
    final concrete = MeshModel.box(
      name: 'Concrete',
      width: length,
      height: height,
      depth: depth,
      fillAlpha: .09,
      edgeWidth: 1.4,
    );
    final vertices = <Vec3>[];
    final edges = <MeshEdge>[];
    void addLine(Vec3 start, Vec3 end, Color color, {double width = 2.4}) {
      final index = vertices.length;
      vertices.addAll([start, end]);
      edges.add(MeshEdge(index, index + 1, color: color));
    }

    if (_element == StructuralElement.footing) {
      final cover = math.min(.06, math.min(length, depth) * .12);
      final bottom = -height / 2 + cover;
      final count = math.max(2, (_barCount / 2).ceil());
      for (var index = 0; index < count; index++) {
        final t = count == 1 ? .5 : index / (count - 1);
        final x = -length / 2 + cover + (length - 2 * cover) * t;
        final z = -depth / 2 + cover + (depth - 2 * cover) * t;
        addLine(
          Vec3(-length / 2 + cover, bottom, z),
          Vec3(length / 2 - cover, bottom, z),
          LabColors.amber,
        );
        addLine(
          Vec3(x, bottom, -depth / 2 + cover),
          Vec3(x, bottom, depth / 2 - cover),
          LabColors.amber,
        );
      }
    } else {
      final verticalAxis = _element == StructuralElement.column;
      final coverX = math.min(.045, length * .12);
      final coverZ = math.min(.045, depth * .12);
      final coverY = math.min(.045, height * .12);
      final barPositions = _perimeterPoints(
        length / 2 - coverX,
        depth / 2 - coverZ,
        _barCount,
      );
      for (final point in barPositions) {
        if (verticalAxis) {
          addLine(
            Vec3(point.dx, -height / 2 + coverY, point.dy),
            Vec3(point.dx, height / 2 - coverY, point.dy),
            LabColors.amber,
            width: 2.7,
          );
        } else {
          addLine(
            Vec3(-length / 2 + coverX, point.dy, point.dx),
            Vec3(length / 2 - coverX, point.dy, point.dx),
            LabColors.amber,
            width: 2.7,
          );
        }
      }

      final stirrupCount = math.max(
        2,
        (height * 1000 / _tieSpacing).ceil() + 1,
      );
      final loopX = length / 2 - coverX;
      final loopZ = depth / 2 - coverZ;
      for (var index = 0; index < stirrupCount; index++) {
        final t = index / (stirrupCount - 1);
        if (verticalAxis) {
          final y = -height / 2 + coverY + (height - 2 * coverY) * t;
          _addLoop(addLine, [
            Vec3(-loopX, y, -loopZ),
            Vec3(loopX, y, -loopZ),
            Vec3(loopX, y, loopZ),
            Vec3(-loopX, y, loopZ),
          ]);
        } else {
          final x = -length / 2 + coverX + (length - 2 * coverX) * t;
          _addLoop(addLine, [
            Vec3(x, -height / 2 + coverY, -loopZ),
            Vec3(x, height / 2 - coverY, -loopZ),
            Vec3(x, height / 2 - coverY, loopZ),
            Vec3(x, -height / 2 + coverY, loopZ),
          ]);
        }
      }
    }

    final steel = MeshModel(
      name: 'Rebar cage',
      vertices: vertices,
      edges: edges,
      color: LabColors.amber,
      edgeWidth: 2.6,
      fillFaces: false,
    );
    return [concrete, steel];
  }

  List<Offset> _perimeterPoints(double halfWidth, double halfDepth, int count) {
    final perimeter = 4 * (halfWidth + halfDepth);
    return List.generate(count, (index) {
      var distance = index * perimeter / count;
      if (distance < 2 * halfWidth) {
        return Offset(-halfWidth + distance, -halfDepth);
      }
      distance -= 2 * halfWidth;
      if (distance < 2 * halfDepth) {
        return Offset(halfWidth, -halfDepth + distance);
      }
      distance -= 2 * halfDepth;
      if (distance < 2 * halfWidth) {
        return Offset(halfWidth - distance, halfDepth);
      }
      distance -= 2 * halfWidth;
      return Offset(-halfWidth, halfDepth - distance);
    });
  }

  void _addLoop(
    void Function(Vec3, Vec3, Color, {double width}) addLine,
    List<Vec3> points,
  ) {
    for (var index = 0; index < points.length; index++) {
      addLine(
        points[index],
        points[(index + 1) % points.length],
        LabColors.amber.withValues(alpha: .75),
        width: 1.2,
      );
    }
  }

  double _estimateSteelMass() {
    final longitudinalLength = _element == StructuralElement.footing
        ? (_barCount / 2) * (_width + _depth) * .82
        : _barCount *
              (_element == StructuralElement.column ? _height : _width) *
              .92;
    final tieAxis = _element == StructuralElement.column
        ? _height
        : _element == StructuralElement.beam
        ? _width
        : 0.0;
    final ties = tieAxis == 0
        ? 0
        : math.max(2, (tieAxis * 1000 / _tieSpacing).ceil() + 1);
    final perimeter = 2 * (_width + _depth) * .88;
    final longitudinalMass = longitudinalLength * (16 * 16 / 162);
    final tieMass = ties * perimeter * (8 * 8 / 162);
    return longitudinalMass + tieMass;
  }
}

class _StructureDimension extends StatelessWidget {
  const _StructureDimension({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10)),
        const SizedBox(height: 5),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            onChanged: (_) => onChanged(),
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              suffix: Padding(
                padding: EdgeInsets.only(left: 6),
                child: Text('m'),
              ),
              suffixIcon: clearFieldButton(controller, onChanged),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
  });

  final String label;
  final String? value;
  final String unit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: LabColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LabColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: LabColors.teal),
          const SizedBox(height: 7),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: LabColors.muted, fontSize: 9),
          ),
          const SizedBox(height: 5),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? '—',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  unit,
                  style: TextStyle(color: LabColors.teal, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: LabColors.muted, fontSize: 9)),
      ],
    );
  }
}
