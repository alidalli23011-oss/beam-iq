import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/dxf_export.dart';

enum _CadTool { select, line, polyline, rectangle, circle, dimension }

class Cad2DStudioScreen extends StatefulWidget {
  const Cad2DStudioScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<Cad2DStudioScreen> createState() => _Cad2DStudioScreenState();
}

class _Cad2DStudioScreenState extends State<Cad2DStudioScreen> {
  final List<DxfEntity> _entities = [];
  final List<List<DxfEntity>> _undo = [];
  final List<List<DxfEntity>> _redo = [];
  final List<DxfPoint> _polylineDraft = [];
  _CadTool _tool = _CadTool.select;
  DxfPoint? _firstPoint;
  DxfPoint? _cursor;
  int? _selectedIndex;
  bool _osnap = true;
  bool _ortho = false;
  double _zoom = 1;
  double _startZoom = 1;
  Offset _pan = Offset.zero;
  Offset _startPan = Offset.zero;

  double get _worldScale => 52 * _zoom;

  DxfPoint _toWorld(Offset point, Size size) => DxfPoint(
    (point.dx - size.width / 2 - _pan.dx) / _worldScale,
    -(point.dy - size.height / 2 - _pan.dy) / _worldScale,
  );

  Offset _toScreen(DxfPoint point, Size size, double zoom, Offset pan) =>
      Offset(
        size.width / 2 + pan.dx + point.x * 52 * zoom,
        size.height / 2 + pan.dy - point.y * 52 * zoom,
      );

  void _saveUndo() {
    _undo.add(List<DxfEntity>.of(_entities));
    if (_undo.length > 50) _undo.removeAt(0);
    _redo.clear();
  }

  void _addEntities(Iterable<DxfEntity> entities) {
    final additions = entities.toList();
    if (additions.isEmpty) return;
    setState(() {
      _saveUndo();
      _entities.addAll(additions);
      _firstPoint = null;
      _selectedIndex = null;
    });
  }

  void _undoAction() {
    if (_undo.isEmpty) return;
    setState(() {
      _redo.add(List<DxfEntity>.of(_entities));
      _entities
        ..clear()
        ..addAll(_undo.removeLast());
      _selectedIndex = null;
    });
  }

  void _redoAction() {
    if (_redo.isEmpty) return;
    setState(() {
      _undo.add(List<DxfEntity>.of(_entities));
      _entities
        ..clear()
        ..addAll(_redo.removeLast());
      _selectedIndex = null;
    });
  }

  DxfPoint _snap(DxfPoint point, Size size) {
    return _snapTarget(point, size) ?? point;
  }

  DxfPoint? _snapTarget(DxfPoint point, Size size) {
    if (!_osnap) return null;
    final candidates = <DxfPoint>[];
    for (final entity in _entities) {
      switch (entity) {
        case DxfLine(:final start, :final end):
          candidates
            ..add(start)
            ..add(end)
            ..add(DxfPoint((start.x + end.x) / 2, (start.y + end.y) / 2));
        case DxfPolyline(:final points):
          candidates.addAll(points);
          for (var i = 0; i + 1 < points.length; i++) {
            candidates.add(
              DxfPoint(
                (points[i].x + points[i + 1].x) / 2,
                (points[i].y + points[i + 1].y) / 2,
              ),
            );
          }
        case DxfCircle(:final center):
          candidates.add(center);
        case DxfText():
          break;
      }
    }
    DxfPoint? best;
    var distance = 14.0;
    for (final candidate in candidates) {
      final screen = _toScreen(candidate, size, _zoom, _pan);
      final candidateDistance =
          (screen - _toScreen(point, size, _zoom, _pan)).distance;
      if (candidateDistance < distance) {
        distance = candidateDistance;
        best = candidate;
      }
    }
    return best;
  }

  DxfPoint _applyOrtho(DxfPoint origin, DxfPoint target) {
    if (!_ortho) return target;
    final dx = target.x - origin.x;
    final dy = target.y - origin.y;
    return dx.abs() >= dy.abs()
        ? DxfPoint(target.x, origin.y)
        : DxfPoint(origin.x, target.y);
  }

  void _handleTap(Offset localPosition, Size size) {
    var point = _snap(_toWorld(localPosition, size), size);
    setState(() => _cursor = point);
    if (_tool == _CadTool.select) {
      setState(() => _selectedIndex = _hitTest(point));
      return;
    }
    if (_tool == _CadTool.polyline) {
      if (_ortho && _polylineDraft.isNotEmpty) {
        point = _applyOrtho(_polylineDraft.last, point);
      }
      setState(() => _polylineDraft.add(point));
      return;
    }
    if (_firstPoint == null) {
      setState(() => _firstPoint = point);
      return;
    }
    final start = _firstPoint!;
    point = _applyOrtho(start, point);
    switch (_tool) {
      case _CadTool.line:
        _addEntities([DxfLine(start, point)]);
      case _CadTool.rectangle:
        _addEntities([
          DxfPolyline([
            start,
            DxfPoint(point.x, start.y),
            point,
            DxfPoint(start.x, point.y),
          ], closed: true),
        ]);
      case _CadTool.circle:
        final radius = math.sqrt(
          math.pow(point.x - start.x, 2) + math.pow(point.y - start.y, 2),
        );
        if (radius > 0) _addEntities([DxfCircle(start, radius)]);
      case _CadTool.dimension:
        _addDimension(start, point);
      case _CadTool.select || _CadTool.polyline:
        break;
    }
  }

  int? _hitTest(DxfPoint point) {
    final tolerance = 0.16 / _zoom;
    for (var i = _entities.length - 1; i >= 0; i--) {
      final entity = _entities[i];
      if (entity case DxfLine(:final start, :final end)) {
        if (_distanceToSegment(point, start, end) <= tolerance) return i;
      } else if (entity case DxfPolyline(:final points)) {
        for (var j = 0; j + 1 < points.length; j++) {
          if (_distanceToSegment(point, points[j], points[j + 1]) <=
              tolerance) {
            return i;
          }
        }
      } else if (entity case DxfCircle(:final center, :final radius)) {
        if ((_distance(point, center) - radius).abs() <= tolerance) return i;
      }
    }
    return null;
  }

  double _distance(DxfPoint a, DxfPoint b) =>
      math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

  double _distanceToSegment(DxfPoint point, DxfPoint a, DxfPoint b) {
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final lengthSquared = dx * dx + dy * dy;
    if (lengthSquared == 0) return _distance(point, a);
    final t = (((point.x - a.x) * dx + (point.y - a.y) * dy) / lengthSquared)
        .clamp(0.0, 1.0);
    return _distance(point, DxfPoint(a.x + t * dx, a.y + t * dy));
  }

  void _addDimension(DxfPoint start, DxfPoint end) {
    final length = _distance(start, end);
    if (length <= 0) return;
    final offset = 0.12;
    final dx = end.x - start.x;
    final dy = end.y - start.y;
    final nx = -dy / length * offset;
    final ny = dx / length * offset;
    _addEntities([
      DxfLine(start, DxfPoint(start.x + nx, start.y + ny)),
      DxfLine(end, DxfPoint(end.x + nx, end.y + ny)),
      DxfLine(
        DxfPoint(start.x + nx, start.y + ny),
        DxfPoint(end.x + nx, end.y + ny),
      ),
      DxfText(
        DxfPoint((start.x + end.x) / 2 + nx, (start.y + end.y) / 2 + ny),
        '${length.toStringAsFixed(2)} m',
        0.16,
      ),
    ]);
  }

  void _finishPolyline() {
    if (_polylineDraft.length < 2) return;
    _addEntities([DxfPolyline(List.of(_polylineDraft))]);
    _polylineDraft.clear();
  }

  Future<void> _export() async {
    try {
      await downloadDxf(_entities);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تنزيل ملف DXF بنجاح.')),
        );
      }
    } on UnsupportedError catch (error) {
      _showMessage(error.message ?? 'التنزيل غير متاح على هذا النظام.');
    } on ArgumentError catch (error) {
      _showMessage(error.message?.toString() ?? 'تحقق من عناصر الرسم.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _clear() {
    if (_entities.isEmpty && _polylineDraft.isEmpty) return;
    setState(() {
      _saveUndo();
      _entities.clear();
      _polylineDraft.clear();
      _firstPoint = null;
      _selectedIndex = null;
    });
  }

  Future<void> _exactInput() async {
    final first = TextEditingController();
    final second = TextEditingController();
    final isCircle = _tool == _CadTool.circle;
    final isRectangle = _tool == _CadTool.rectangle;
    final isLine = _tool == _CadTool.line;
    if (!isCircle && !isRectangle && !isLine) {
      _showMessage('الإدخال الدقيق متاح للخط والمستطيل والدائرة.');
      return;
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إدخال رقمي دقيق'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _numberField(
              first,
              isLine
                  ? 'الطول (m)'
                  : isRectangle
                  ? 'العرض (m)'
                  : 'نصف القطر (m)',
            ),
            if (!isCircle)
              _numberField(second, isLine ? 'الزاوية (°)' : 'الارتفاع (m)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            key: const ValueKey('cad-exact-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    if (accepted == true) {
      final a = double.tryParse(first.text);
      final b = double.tryParse(second.text);
      if (a == null ||
          !a.isFinite ||
          a <= 0 ||
          (!isCircle && (b == null || !b.isFinite))) {
        _showMessage('أدخل قيماً رقمية صحيحة وأكبر من صفر.');
      } else {
        final start = _cursor ?? DxfPoint(0, 0);
        if (isLine) {
          final radians = b! * math.pi / 180;
          _addEntities([
            DxfLine(
              start,
              DxfPoint(
                start.x + a * math.cos(radians),
                start.y + a * math.sin(radians),
              ),
            ),
          ]);
        } else if (isRectangle && b! > 0) {
          _addEntities([
            DxfPolyline([
              start,
              DxfPoint(start.x + a, start.y),
              DxfPoint(start.x + a, start.y + b),
              DxfPoint(start.x, start.y + b),
            ], closed: true),
          ]);
        } else if (isCircle) {
          _addEntities([DxfCircle(start, a)]);
        } else {
          _showMessage('أدخل ارتفاعاً موجباً.');
        }
      }
    }
    first.dispose();
    second.dispose();
  }

  Widget _numberField(TextEditingController controller, String label) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
        ),
      );

  void _loadTemplate(String name) {
    final entities = switch (name) {
      'T-Beam' => <DxfEntity>[
        const DxfPolyline([
          DxfPoint(-2.4, 1.2),
          DxfPoint(2.4, 1.2),
          DxfPoint(2.4, 0.8),
          DxfPoint(0.3, 0.8),
          DxfPoint(0.3, -1.2),
          DxfPoint(-0.3, -1.2),
          DxfPoint(-0.3, 0.8),
          DxfPoint(-2.4, 0.8),
        ], closed: true),
        const DxfText(DxfPoint(-0.55, -0.05), 'T-BEAM', 0.2),
      ],
      'أساس منفرد' => <DxfEntity>[
        const DxfPolyline([
          DxfPoint(-1.5, -1.2),
          DxfPoint(1.5, -1.2),
          DxfPoint(1.5, 1.2),
          DxfPoint(-1.5, 1.2),
        ], closed: true),
        const DxfPolyline([
          DxfPoint(-0.35, -0.35),
          DxfPoint(0.35, -0.35),
          DxfPoint(0.35, 0.35),
          DxfPoint(-0.35, 0.35),
        ], closed: true),
        const DxfText(DxfPoint(-0.8, -1.5), 'ISOLATED FOOTING', 0.16),
      ],
      _ => <DxfEntity>[
        const DxfLine(DxfPoint(-3, -1), DxfPoint(3, -1)),
        const DxfLine(DxfPoint(-3, -1), DxfPoint(0, 1.4)),
        const DxfLine(DxfPoint(0, 1.4), DxfPoint(3, -1)),
        const DxfLine(DxfPoint(0, -1), DxfPoint(0, 1.4)),
        const DxfText(DxfPoint(-0.6, 1.65), 'SIMPLE TRUSS', 0.18),
      ],
    };
    setState(() {
      _saveUndo();
      _entities
        ..clear()
        ..addAll(entities);
      _polylineDraft.clear();
      _firstPoint = null;
      _selectedIndex = null;
      _pan = Offset.zero;
      _zoom = 1;
    });
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startZoom = _zoom;
    _startPan = _pan;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, Size size) {
    final nextZoom = (_startZoom * details.scale).clamp(0.2, 8.0);
    final focal = details.localFocalPoint;
    final center = Offset(size.width / 2, size.height / 2);
    final anchorWorld = (focal - center - _startPan) / (_startZoom * 52);
    setState(() {
      _zoom = nextZoom;
      _pan = focal - center - anchorWorld * (_zoom * 52);
      _cursor = _toWorld(focal, size);
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LabSectionTitle(
                title: 'قوالب هندسية جاهزة',
                subtitle: 'ابدأ برسمة إنشائية قابلة للتعديل',
                icon: Icons.dashboard_customize_rounded,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final template in ['T-Beam', 'أساس منفرد', 'جملون بسيط'])
                    OutlinedButton(
                      key: ValueKey('cad-template-$template'),
                      onPressed: () => _loadTemplate(template),
                      child: Text(template),
                    ),
                ],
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
                title: 'أدوات الرسم والدقة',
                subtitle:
                    'حدد الأداة ثم انقر نقاط الرسم؛ اسحب للتحريك واستخدم إصبعين للتكبير',
                icon: Icons.architecture_rounded,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final entry in _toolEntries)
                    ChoiceChip(
                      key: ValueKey('cad-tool-${entry.$1.name}'),
                      selected: _tool == entry.$1,
                      avatar: Icon(entry.$2, size: 16),
                      label: Text(entry.$3),
                      onSelected: (_) => setState(() {
                        _tool = entry.$1;
                        _firstPoint = null;
                        _polylineDraft.clear();
                      }),
                    ),
                  IconButton.filledTonal(
                    key: const ValueKey('cad-undo'),
                    tooltip: 'تراجع',
                    onPressed: _undoAction,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('cad-redo'),
                    tooltip: 'إعادة',
                    onPressed: _redoAction,
                    icon: const Icon(Icons.redo_rounded),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('cad-clear'),
                    tooltip: 'مسح اللوحة',
                    onPressed: _clear,
                    icon: const Icon(Icons.delete_sweep_rounded),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('cad-exact'),
                    tooltip: 'إدخال دقيق',
                    onPressed: _exactInput,
                    icon: const Icon(Icons.pin_rounded),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('cad-osnap'),
                    tooltip: 'التقاط ذكي OSNAP',
                    onPressed: () => setState(() => _osnap = !_osnap),
                    style: IconButton.styleFrom(
                      foregroundColor: _osnap
                          ? LabColors.teal
                          : LabColors.muted,
                      backgroundColor: _osnap
                          ? LabColors.selectedBlue
                          : LabColors.surfaceRaised,
                    ),
                    icon: const Icon(Icons.my_location_rounded),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('cad-ortho'),
                    tooltip: 'تعامد ORTHO',
                    onPressed: () => setState(() => _ortho = !_ortho),
                    style: IconButton.styleFrom(
                      foregroundColor: _ortho
                          ? LabColors.amber
                          : LabColors.muted,
                      backgroundColor: _ortho
                          ? LabColors.selectedOrange
                          : LabColors.surfaceRaised,
                    ),
                    icon: const Icon(Icons.square_foot_rounded),
                  ),
                  if (_tool == _CadTool.polyline)
                    OutlinedButton.icon(
                      key: const ValueKey('cad-finish-polyline'),
                      onPressed: _finishPolyline,
                      icon: const Icon(Icons.done_rounded),
                      label: const Text('إنهاء'),
                    ),
                  FilledButton.tonalIcon(
                    key: const ValueKey('cad-export'),
                    onPressed: _export,
                    icon: const Icon(Icons.file_download_outlined),
                    label: const Text('تصدير DXF'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                key: const ValueKey('cad-canvas'),
                height: math.min(
                  560,
                  math.max(320, MediaQuery.sizeOf(context).height * .52),
                ),
                decoration: BoxDecoration(
                  color: LabColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LabColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    final snappedCursor = _cursor == null
                        ? null
                        : _snapTarget(_cursor!, size);
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: MouseRegion(
                            onHover: (event) => setState(
                              () =>
                                  _cursor = _toWorld(event.localPosition, size),
                            ),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onScaleStart: _onScaleStart,
                              onScaleUpdate: (details) =>
                                  _onScaleUpdate(details, size),
                              onTapUp: (details) =>
                                  _handleTap(details.localPosition, size),
                              child: CustomPaint(
                                painter: _CadCanvasPainter(
                                  entities: _entities,
                                  draft: _polylineDraft,
                                  firstPoint: _firstPoint,
                                  cursor: _cursor,
                                  snapPoint: snappedCursor,
                                  selectedIndex: _selectedIndex,
                                  zoom: _zoom,
                                  pan: _pan,
                                ),
                                size: Size.infinite,
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: 8,
                          top: 8,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: LabColors.surface.withValues(alpha: .92),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: LabColors.border),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  'X ${(_cursor?.x ?? 0).toStringAsFixed(2)} m   '
                                  'Y ${(_cursor?.y ?? 0).toStringAsFixed(2)} m',
                                  key: const ValueKey('cad-live-coordinates'),
                                  style: TextStyle(
                                    color: LabColors.text,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          end: 8,
                          top: 8,
                          child: Text(
                            '${_entities.length} عنصر · ${(_zoom * 100).round()}%',
                            style: TextStyle(
                              color: LabColors.muted,
                              fontSize: 10,
                              shadows: [
                                Shadow(
                                  color: LabColors.background,
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (_polylineDraft.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Text(
                    'نقاط الخط المتعدد: ${_polylineDraft.length}',
                    style: TextStyle(color: LabColors.muted, fontSize: 11),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _AidStatus(
                    label: 'OSNAP',
                    value: _osnap ? 'مفعل' : 'متوقف',
                    color: _osnap ? LabColors.teal : LabColors.muted,
                  ),
                  _AidStatus(
                    label: 'ORTHO',
                    value: _ortho ? 'مفعل' : 'متوقف',
                    color: _ortho ? LabColors.amber : LabColors.muted,
                  ),
                  Text(
                    'التقاط: نهاية ▢  منتصف △  مركز ○',
                    style: TextStyle(color: LabColors.muted, fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(height: 85),
            ],
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return content;
    }

    return LabPage(
      eyebrow: 'الرسم الهندسي الرقمي',
      title: 'استوديو الأوتوكاد المصغر',
      description: context.beamText(
        'ارسم هندسياً ثنائياً وصدر ملفات AutoCAD DXF.',
        'Draft 2D engineering drawings and export AutoCAD DXF.',
      ),
      icon: Icons.draw_rounded,
      child: content,
    );
  }

  static const _toolEntries = <(_CadTool, IconData, String)>[
    (_CadTool.select, Icons.near_me_rounded, 'تحديد'),
    (_CadTool.line, Icons.show_chart_rounded, 'خط'),
    (_CadTool.polyline, Icons.polyline_rounded, 'متعدد'),
    (_CadTool.rectangle, Icons.rectangle_outlined, 'مستطيل'),
    (_CadTool.circle, Icons.circle_outlined, 'دائرة'),
    (_CadTool.dimension, Icons.straighten_rounded, 'بُعد'),
  ];
}

class _AidStatus extends StatelessWidget {
  const _AidStatus({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    '$label: $value',
    style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 10),
  );
}

class _CadCanvasPainter extends CustomPainter {
  const _CadCanvasPainter({
    required this.entities,
    required this.draft,
    required this.firstPoint,
    required this.cursor,
    required this.snapPoint,
    required this.selectedIndex,
    required this.zoom,
    required this.pan,
  });

  final List<DxfEntity> entities;
  final List<DxfPoint> draft;
  final DxfPoint? firstPoint, cursor, snapPoint;
  final int? selectedIndex;
  final double zoom;
  final Offset pan;

  Offset _map(DxfPoint point, Size size) => Offset(
    size.width / 2 + pan.dx + point.x * 52 * zoom,
    size.height / 2 + pan.dy - point.y * 52 * zoom,
  );

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    for (var index = 0; index < entities.length; index++) {
      _drawEntity(canvas, size, entities[index], index == selectedIndex);
    }
    if (draft.isNotEmpty) {
      final points = [
        ...draft.map((point) => _map(point, size)),
        if (cursor != null) _map(cursor!, size),
      ];
      if (points.length > 1) {
        canvas.drawPoints(
          ui.PointMode.polygon,
          points,
          Paint()
            ..color = LabColors.amber
            ..strokeWidth = 2,
        );
      }
      for (final point in points) {
        canvas.drawCircle(point, 3.5, Paint()..color = LabColors.amber);
      }
    }
    if (firstPoint != null && cursor != null) {
      canvas.drawLine(
        _map(firstPoint!, size),
        _map(cursor!, size),
        Paint()
          ..color = LabColors.amber.withValues(alpha: .8)
          ..strokeWidth = 1.5,
      );
    }
    if (snapPoint != null && cursor != null) {
      final p = _map(snapPoint!, size);
      final endpoint = entities.any((entity) {
        if (entity case DxfLine(:final start, :final end)) {
          return _same(start, snapPoint!) || _same(end, snapPoint!);
        }
        if (entity case DxfPolyline(:final points)) {
          return points.any((point) => _same(point, snapPoint!));
        }
        return false;
      });
      final center = entities.any(
        (entity) => entity is DxfCircle && _same(entity.center, snapPoint!),
      );
      final paint = Paint()
        ..color = LabColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      if (center) {
        canvas.drawCircle(p, 6, paint);
      } else if (endpoint) {
        canvas.drawRect(Rect.fromCenter(center: p, width: 9, height: 9), paint);
      } else {
        final path = Path()
          ..moveTo(p.dx, p.dy - 6)
          ..lineTo(p.dx + 6, p.dy + 5)
          ..lineTo(p.dx - 6, p.dy + 5)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final spacing = 52 * zoom;
    if (spacing < 7) return;
    final majorEvery = spacing < 15 ? 5 : 5;
    final minor = Paint()
      ..color = LabColors.grid.withValues(alpha: .62)
      ..strokeWidth = .55;
    final major = Paint()
      ..color = LabColors.teal.withValues(alpha: .22)
      ..strokeWidth = .8;
    final center = Offset(size.width / 2 + pan.dx, size.height / 2 + pan.dy);
    final firstX = ((-center.dx / spacing).floor());
    final lastX = (((size.width - center.dx) / spacing).ceil());
    for (var i = firstX; i <= lastX; i++) {
      final x = center.dx + i * spacing;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        i % majorEvery == 0 ? major : minor,
      );
    }
    final firstY = ((-center.dy / spacing).floor());
    final lastY = (((size.height - center.dy) / spacing).ceil());
    for (var i = firstY; i <= lastY; i++) {
      final y = center.dy + i * spacing;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i % majorEvery == 0 ? major : minor,
      );
    }
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      Paint()
        ..color = LabColors.amber.withValues(alpha: .6)
        ..strokeWidth = 1.1,
    );
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      Paint()
        ..color = LabColors.amber.withValues(alpha: .6)
        ..strokeWidth = 1.1,
    );
  }

  void _drawEntity(Canvas canvas, Size size, DxfEntity entity, bool selected) {
    final color = selected ? LabColors.amber : LabColors.teal;
    final paint = Paint()
      ..color = color
      ..strokeWidth = selected ? 3 : 2
      ..style = PaintingStyle.stroke;
    switch (entity) {
      case DxfLine(:final start, :final end):
        canvas.drawLine(_map(start, size), _map(end, size), paint);
      case DxfPolyline(:final points, :final closed):
        if (points.length < 2) return;
        final path = Path()
          ..moveTo(_map(points.first, size).dx, _map(points.first, size).dy);
        for (final point in points.skip(1)) {
          final mapped = _map(point, size);
          path.lineTo(mapped.dx, mapped.dy);
        }
        if (closed) path.close();
        canvas.drawPath(path, paint);
      case DxfCircle(:final center, :final radius):
        canvas.drawCircle(_map(center, size), radius * 52 * zoom, paint);
      case DxfText(:final position, :final value, :final height):
        final text = TextPainter(
          text: TextSpan(
            text: value,
            style: TextStyle(
              color: color,
              fontSize: (height * 52 * zoom).clamp(9, 24),
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(canvas, _map(position, size));
    }
  }

  bool _same(DxfPoint a, DxfPoint b) =>
      (a.x - b.x).abs() < 1e-8 && (a.y - b.y).abs() < 1e-8;

  @override
  bool shouldRepaint(covariant _CadCanvasPainter oldDelegate) => true;
}
