import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/dxf_export.dart';

enum SectionShape { rectangle, triangle, circle, tSection, iSection }

class _RectPart {
  const _RectPart(this.x, this.y, this.width, this.height);

  final double x;
  final double y;
  final double width;
  final double height;
  double get area => width * height;
  double get centerX => x + width / 2;
  double get centerY => y + height / 2;
  double get localIx => width * math.pow(height, 3) / 12;
  double get localIy => height * math.pow(width, 3) / 12;
}

class _SectionResult {
  const _SectionResult({
    required this.area,
    required this.xBar,
    required this.yBar,
    required this.ix,
    required this.iy,
    required this.width,
    required this.height,
    required this.parts,
    this.isCircle = false,
    this.isTriangle = false,
  });

  final double area;
  final double xBar;
  final double yBar;
  final double ix;
  final double iy;
  final double width;
  final double height;
  final List<_RectPart> parts;
  final bool isCircle;
  final bool isTriangle;
}

class SectionPropertiesPage extends StatefulWidget {
  const SectionPropertiesPage({super.key});

  @override
  State<SectionPropertiesPage> createState() => _SectionPropertiesPageState();
}

class _SectionPropertiesPageState extends State<SectionPropertiesPage> {
  final Map<String, TextEditingController> _fields = {
    'width': TextEditingController(text: '200'),
    'height': TextEditingController(text: '300'),
    'diameter': TextEditingController(text: '200'),
    'flangeWidth': TextEditingController(text: '200'),
    'flangeThickness': TextEditingController(text: '30'),
    'webThickness': TextEditingController(text: '20'),
  };
  SectionShape _shape = SectionShape.rectangle;
  String _unit = 'mm';

  double? _value(String key) => double.tryParse(_fields[key]!.text);
  double get _factor => _unit == 'cm' ? 10 : 1;
  double? _mm(String key) {
    final value = _value(key);
    return value == null ? null : value * _factor;
  }

  void _changeUnit(String unit) {
    if (unit == _unit) return;
    final factor = unit == 'cm' ? 0.1 : 10.0;
    for (final controller in _fields.values) {
      final value = double.tryParse(controller.text);
      if (value == null) continue;
      final text = fmtNumber(value * factor, precision: 6);
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    setState(() => _unit = unit);
  }

  String? get _validationError {
    final dims = switch (_shape) {
      SectionShape.rectangle || SectionShape.triangle => [_mm('width'), _mm('height')],
      SectionShape.circle => [_mm('diameter')],
      SectionShape.tSection || SectionShape.iSection => [
        _mm('flangeWidth'),
        _mm('height'),
        _mm('flangeThickness'),
        _mm('webThickness'),
      ],
    };
    if (dims.any((value) => value == null || value <= 0)) {
      return 'أدخل أبعاداً رقمية أكبر من صفر.';
    }
    if (_shape == SectionShape.tSection || _shape == SectionShape.iSection) {
      final width = _mm('flangeWidth')!;
      final height = _mm('height')!;
      final flange = _mm('flangeThickness')!;
      final web = _mm('webThickness')!;
      if (flange >= height ||
          web > width ||
          (_shape == SectionShape.iSection && flange * 2 >= height)) {
        return 'يجب أن يكون سمك الجناح أقل من الارتفاع وسمك الجذع لا يتجاوز عرض الجناح.';
      }
    }
    return null;
  }

  _SectionResult? get _result {
    if (_validationError != null) return null;
    final parts = <_RectPart>[];
    var width = 0.0;
    var height = 0.0;
    var circle = false;
    var triangle = false;
    switch (_shape) {
      case SectionShape.rectangle:
        width = _mm('width')!;
        height = _mm('height')!;
        parts.add(_RectPart(0, 0, width, height));
      case SectionShape.triangle:
        width = _mm('width')!;
        height = _mm('height')!;
        triangle = true;
      case SectionShape.circle:
        width = height = _mm('diameter')!;
        circle = true;
      case SectionShape.tSection:
        width = _mm('flangeWidth')!;
        height = _mm('height')!;
        final flange = _mm('flangeThickness')!;
        final web = _mm('webThickness')!;
        parts
          ..add(_RectPart((width - web) / 2, 0, web, height - flange))
          ..add(_RectPart(0, height - flange, width, flange));
      case SectionShape.iSection:
        width = _mm('flangeWidth')!;
        height = _mm('height')!;
        final flange = _mm('flangeThickness')!;
        final web = _mm('webThickness')!;
        parts
          ..add(_RectPart(0, 0, width, flange))
          ..add(_RectPart((width - web) / 2, flange, web, height - 2 * flange))
          ..add(_RectPart(0, height - flange, width, flange));
    }

    if (triangle) {
      final area = 0.5 * width * height;
      final xBar = width / 3;
      final yBar = height / 3;
      final ix = width * math.pow(height, 3) / 36;
      final iy = height * math.pow(width, 3) / 36;
      return _SectionResult(
        area: area,
        xBar: xBar,
        yBar: yBar,
        ix: ix,
        iy: iy,
        width: width,
        height: height,
        parts: const [],
        isTriangle: true,
      );
    }

    if (circle) {
      final radius = width / 2;
      final area = math.pi * radius * radius;
      final inertia = math.pi * math.pow(radius, 4) / 4;
      return _SectionResult(
        area: area,
        xBar: radius,
        yBar: radius,
        ix: inertia,
        iy: inertia,
        width: width,
        height: height,
        parts: const [],
        isCircle: true,
      );
    }

    final area = parts.fold<double>(0, (sum, part) => sum + part.area);
    final xBar =
        parts.fold<double>(0, (sum, part) => sum + part.area * part.centerX) /
        area;
    final yBar =
        parts.fold<double>(0, (sum, part) => sum + part.area * part.centerY) /
        area;
    final ix = parts.fold<double>(
      0,
      (sum, part) =>
          sum + part.localIx + part.area * math.pow(part.centerY - yBar, 2),
    );
    final iy = parts.fold<double>(
      0,
      (sum, part) =>
          sum + part.localIy + part.area * math.pow(part.centerX - xBar, 2),
    );
    return _SectionResult(
      area: area,
      xBar: xBar,
      yBar: yBar,
      ix: ix,
      iy: iy,
      width: width,
      height: height,
      parts: parts,
    );
  }

  Future<void> _exportSection(_SectionResult? result) async {
    if (result == null) return;
    final entities = <DxfEntity>[];
    if (result.isCircle) {
      entities.add(DxfCircle(DxfPoint(0, 0), result.width / 2 / _factor));
    } else if (result.isTriangle) {
      entities.add(
        DxfPolyline([
          DxfPoint(0, 0),
          DxfPoint(result.width / _factor, 0),
          DxfPoint(0, result.height / _factor),
        ], closed: true),
      );
    } else {
      for (final part in result.parts) {
        entities.add(
          DxfPolyline([
            DxfPoint(part.x / _factor, part.y / _factor),
            DxfPoint((part.x + part.width) / _factor, part.y / _factor),
            DxfPoint(
              (part.x + part.width) / _factor,
              (part.y + part.height) / _factor,
            ),
            DxfPoint(part.x / _factor, (part.y + part.height) / _factor),
          ], closed: true),
        );
      }
    }
    entities.add(
      DxfText(
        DxfPoint(result.xBar / _factor, result.yBar / _factor),
        'CG ${fmtNumber(result.xBar / _factor)} ${fmtNumber(result.yBar / _factor)} $_unit',
        3,
      ),
    );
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
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return LabPage(
      eyebrow: 'هندسة المساحات والمقاطع',
      title: 'خواص المقاطع ومركز الثقل',
      description: context.beamText(
        'احسب المساحة ومركز الثقل وعزوم القصور.',
        'Calculate area, centroid, and moments of inertia.',
      ),
      icon: Icons.category_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final controls = _SectionControls(
            shape: _shape,
            unit: _unit,
            fields: _fields,
            onShapeChanged: (shape) => setState(() => _shape = shape),
            onUnitChanged: _changeUnit,
            onChanged: () => setState(() {}),
          );
          final results = _SectionAnalysis(
            shape: _shape,
            result: result,
            error: _validationError,
            unit: _unit,
          );
          if (constraints.maxWidth < 850) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                controls,
                const SizedBox(height: 16),
                results,
                const SizedBox(height: 10),
                _SectionDxfButton(
                  enabled: result != null,
                  onPressed: () => _exportSection(result),
                ),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 350, child: controls),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    results,
                    const SizedBox(height: 10),
                    _SectionDxfButton(
                      enabled: result != null,
                      onPressed: () => _exportSection(result),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionDxfButton extends StatelessWidget {
  const _SectionDxfButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    key: const ValueKey('section-dxf-export'),
    onPressed: enabled ? onPressed : null,
    icon: const Icon(Icons.file_download_outlined),
    label: const Text('تصدير المقطع إلى AutoCAD (.dxf)'),
  );
}

class _SectionControls extends StatelessWidget {
  const _SectionControls({
    required this.shape,
    required this.unit,
    required this.fields,
    required this.onShapeChanged,
    required this.onUnitChanged,
    required this.onChanged,
  });

  final SectionShape shape;
  final String unit;
  final Map<String, TextEditingController> fields;
  final ValueChanged<SectionShape> onShapeChanged;
  final ValueChanged<String> onUnitChanged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'شكل المقطع وأبعاده',
            subtitle: 'أدخل الأبعاد الهندسية للمقطع',
            icon: Icons.tune_rounded,
          ),
          const SizedBox(height: 17),
          DropdownButtonFormField<SectionShape>(
            initialValue: shape,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'الشكل الهندسي'),
            items: const [
              DropdownMenuItem(
                value: SectionShape.rectangle,
                child: Text(
                  'مستطيل · Rectangle',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              DropdownMenuItem(
                value: SectionShape.triangle,
                child: Text(
                  'مثلث · Triangle',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              DropdownMenuItem(
                value: SectionShape.circle,
                child: Text('دائرة · Circle', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: SectionShape.tSection,
                child: Text(
                  'مقطع T · T-Section',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              DropdownMenuItem(
                value: SectionShape.iSection,
                child: Text(
                  'مقطع I · I-Section',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            onChanged: (value) {
              if (value != null) onShapeChanged(value);
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text('وحدة الأبعاد', style: TextStyle(fontSize: 11)),
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'mm', label: Text('mm')),
                  ButtonSegment(value: 'cm', label: Text('cm')),
                ],
                selected: {unit},
                showSelectedIcon: false,
                onSelectionChanged: (value) => onUnitChanged(value.first),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._dimensionFields().map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: _DimensionField(
                label: field.$1,
                symbol: field.$2,
                controller: fields[field.$3]!,
                unit: unit,
                onChanged: onChanged,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: LabColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'المحور X أفقي والمحور Y رأسي، ومرجع الإحداثيات عند الركن السفلي الأيسر للمقطع.',
              style: TextStyle(
                color: LabColors.muted,
                fontSize: 10,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<(String, String, String)> _dimensionFields() => switch (shape) {
    SectionShape.rectangle || SectionShape.triangle => [
      ('العرض (القاعدة)', 'b', 'width'),
      ('الارتفاع', 'h', 'height'),
    ],
    SectionShape.circle => [('القطر', 'D', 'diameter')],
    SectionShape.tSection || SectionShape.iSection => [
      ('عرض الجناح', 'B', 'flangeWidth'),
      ('الارتفاع الكلي', 'H', 'height'),
      ('سمك الجناح', 'tᶠ', 'flangeThickness'),
      ('سمك الجذع', 'tʷ', 'webThickness'),
    ],
  };
}

class _DimensionField extends StatelessWidget {
  const _DimensionField({
    required this.label,
    required this.symbol,
    required this.controller,
    required this.unit,
    required this.onChanged,
  });

  final String label;
  final String symbol;
  final TextEditingController controller;
  final String unit;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 11)),
            const SizedBox(width: 7),
            LtrText(
              symbol,
              style: TextStyle(
                color: LabColors.muted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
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
              suffixIcon: clearFieldButton(controller, onChanged),
              suffix: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(
                  unit,
                  style: TextStyle(color: LabColors.muted, fontSize: 11),
                ),
              ),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionAnalysis extends StatelessWidget {
  const _SectionAnalysis({
    required this.shape,
    required this.result,
    required this.error,
    required this.unit,
  });

  final SectionShape shape;
  final _SectionResult? result;
  final String? error;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final data = result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LabSectionTitle(
                title: 'الرسم الهندسي ومركز الثقل',
                subtitle: 'المقطع مرسوم بمقياس متناسب مع أبعاده',
                icon: Icons.center_focus_strong_rounded,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 300,
                child: data == null
                    ? Center(
                        child: Icon(
                          Icons.error_outline_rounded,
                          color: LabColors.red,
                          size: 38,
                        ),
                      )
                    : CustomPaint(
                        painter: _SectionPainter(result: data, shape: shape),
                        child: const SizedBox.expand(),
                      ),
              ),
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: LabColors.red, fontSize: 10),
                ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        if (data != null) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 520 ? 2 : 4;
              final gap = 9.0;
              final tileWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              final items = [
                (
                  'المساحة A',
                  fmtNumber(data.area / math.pow(_unitFactor(unit), 2)),
                  '$unit²',
                ),
                (
                  'مركز الثقل x̄',
                  fmtNumber(data.xBar / _unitFactor(unit)),
                  unit,
                ),
                (
                  'مركز الثقل ȳ',
                  fmtNumber(data.yBar / _unitFactor(unit)),
                  unit,
                ),
                (
                  'عزم Ix',
                  fmtNumber(data.ix / math.pow(_unitFactor(unit), 4)),
                  '$unit⁴',
                ),
                (
                  'عزم Iy',
                  fmtNumber(data.iy / math.pow(_unitFactor(unit), 4)),
                  '$unit⁴',
                ),
              ];
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: items.map((item) {
                  return SizedBox(
                    width: tileWidth,
                    child: LabCard(
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            style: TextStyle(
                              fontSize: 9,
                              color: LabColors.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LtrText(
                            item.$2,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          LtrText(
                            item.$3,
                            style: TextStyle(
                              fontSize: 9,
                              color: LabColors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 13),
          _FormulaPanel(result: data, shape: shape, unit: unit),
        ],
      ],
    );
  }

  double _unitFactor(String unit) => unit == 'cm' ? 10 : 1;
}

class _FormulaPanel extends StatelessWidget {
  const _FormulaPanel({
    required this.result,
    required this.shape,
    required this.unit,
  });

  final _SectionResult result;
  final SectionShape shape;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final dimsUnit = unit;
    final steps = switch (shape) {
      SectionShape.rectangle => [
        'A = b × h',
        'x̄ = b ÷ 2    ،    ȳ = h ÷ 2',
        'Ix = bh³ ÷ 12    ،    Iy = hb³ ÷ 12',
      ],
      SectionShape.triangle => [
        'A = ½ × b × h',
        'x̄ = b ÷ 3    ،    ȳ = h ÷ 3',
        'Ix = bh³ ÷ 36    ،    Iy = hb³ ÷ 36',
      ],
      SectionShape.circle => [
        'A = πD² ÷ 4',
        'x̄ = ȳ = D ÷ 2',
        'Ix = Iy = πD⁴ ÷ 64',
      ],
      SectionShape.tSection => [
        'A = A_web + A_flange',
        'ȳ = Σ(Aᵢ yᵢ) ÷ ΣAᵢ    ،    x̄ = B ÷ 2',
        'Ix = Σ[Iᵢ + Aᵢ(yᵢ − ȳ)²]    (محور موازي)',
        'Iy = Σ[Iᵢ + Aᵢ(xᵢ − x̄)²]',
      ],
      SectionShape.iSection => [
        'A = 2(B × tᶠ) + tʷ(H − 2tᶠ)',
        'ȳ = Σ(Aᵢ yᵢ) ÷ ΣAᵢ    ،    x̄ = B ÷ 2',
        'Ix = Σ[Iᵢ + Aᵢ(yᵢ − ȳ)²]    (محور موازي)',
        'Iy = Σ[Iᵢ + Aᵢ(xᵢ − x̄)²]',
      ],
    };

    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'قوانين وخطوات الحساب',
            subtitle: 'نظرية المحاور المتوازية للمقاطع المركبة',
            icon: Icons.functions_rounded,
          ),
          const SizedBox(height: 13),
          for (var index = 0; index < steps.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}.',
                    style: TextStyle(
                      color: LabColors.teal,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LtrText(
                      steps[index],
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.5,
                        color: LabColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Divider(color: LabColors.border),
          LtrText(
            'A = ${fmtNumber(result.area / math.pow(unit == 'cm' ? 10 : 1, 2))} $dimsUnit²   •   x̄ = ${fmtNumber(result.xBar / (unit == 'cm' ? 10 : 1))} $dimsUnit   •   ȳ = ${fmtNumber(result.yBar / (unit == 'cm' ? 10 : 1))} $dimsUnit',
            style: TextStyle(color: LabColors.teal, fontSize: 10, height: 1.7),
          ),
        ],
      ),
    );
  }
}

class _SectionPainter extends CustomPainter {
  const _SectionPainter({required this.result, required this.shape});

  final _SectionResult result;
  final SectionShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final margin = 44.0;
    final scale = math.min(
      (size.width - margin * 2) / result.width,
      (size.height - margin * 2) / result.height,
    );
    final drawWidth = result.width * scale;
    final drawHeight = result.height * scale;
    final left = (size.width - drawWidth) / 2;
    final top = (size.height - drawHeight) / 2;

    final fill = Paint()
      ..color = LabColors.teal.withValues(alpha: .12)
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = LabColors.teal
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    if (result.isCircle) {
      final rect = Rect.fromLTWH(left, top, drawWidth, drawHeight);
      canvas.drawOval(rect, fill);
      canvas.drawOval(rect, outline);
    } else if (result.isTriangle) {
      Offset mapPoint(double x, double y) =>
          Offset(left + x * scale, top + (result.height - y) * scale);
      final path = Path();
      final p1 = mapPoint(0, 0);
      final p2 = mapPoint(result.width, 0);
      final p3 = mapPoint(0, result.height);
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(p2.dx, p2.dy);
      path.lineTo(p3.dx, p3.dy);
      path.close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, outline);
    } else {
      Offset mapPoint(double x, double y) =>
          Offset(left + x * scale, top + (result.height - y) * scale);
      final path = Path();
      if (shape == SectionShape.rectangle) {
        path.addRect(Rect.fromLTWH(left, top, drawWidth, drawHeight));
      } else {
        final flangeThickness = shape == SectionShape.tSection
            ? result.parts[1].height
            : result.parts[0].height;
        final webThickness = shape == SectionShape.tSection
            ? result.parts[0].width
            : result.parts[1].width;
        final mid = result.width / 2;
        final points = shape == SectionShape.tSection
            ? [
                Offset(0, result.height),
                Offset(result.width, result.height),
                Offset(result.width, result.height - flangeThickness),
                Offset(mid + webThickness / 2, result.height - flangeThickness),
                Offset(mid + webThickness / 2, 0),
                Offset(mid - webThickness / 2, 0),
                Offset(mid - webThickness / 2, result.height - flangeThickness),
                Offset(0, result.height - flangeThickness),
              ]
            : [
                Offset(0, 0),
                Offset(result.width, 0),
                Offset(result.width, flangeThickness),
                Offset(mid + webThickness / 2, flangeThickness),
                Offset(mid + webThickness / 2, result.height - flangeThickness),
                Offset(result.width, result.height - flangeThickness),
                Offset(result.width, result.height),
                Offset(0, result.height),
                Offset(0, result.height - flangeThickness),
                Offset(mid - webThickness / 2, result.height - flangeThickness),
                Offset(mid - webThickness / 2, flangeThickness),
                Offset(0, flangeThickness),
              ];
        final first = mapPoint(points.first.dx, points.first.dy);
        path.moveTo(first.dx, first.dy);
        for (final point in points.skip(1)) {
          final mapped = mapPoint(point.dx, point.dy);
          path.lineTo(mapped.dx, mapped.dy);
        }
        path.close();
      }
      canvas.drawPath(path, fill);
      canvas.drawPath(path, outline);
    }

    final centroid = Offset(
      left + result.xBar * scale,
      top + (result.height - result.yBar) * scale,
    );
    final dashedPaint = Paint()
      ..color = LabColors.amber.withValues(alpha: .75)
      ..strokeWidth = 1;
    _drawDashed(
      canvas,
      Offset(left - 12, centroid.dy),
      Offset(left + drawWidth + 12, centroid.dy),
      dashedPaint,
    );
    _drawDashed(
      canvas,
      Offset(centroid.dx, top - 12),
      Offset(centroid.dx, top + drawHeight + 12),
      dashedPaint,
    );
    canvas.drawCircle(centroid, 5, Paint()..color = LabColors.amber);
    canvas.drawCircle(
      centroid,
      8,
      Paint()
        ..color = LabColors.amber.withValues(alpha: .35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    _label(
      canvas,
      'C (x̄, ȳ)',
      Offset(centroid.dx + 10, centroid.dy - 20),
      LabColors.amber,
      size: 10,
    );
    _label(
      canvas,
      'X',
      Offset(left + drawWidth + 14, top + drawHeight + 7),
      LabColors.muted,
      size: 10,
    );
    _label(canvas, 'Y', Offset(left - 14, top - 24), LabColors.muted, size: 10);
  }

  void _drawDashed(Canvas canvas, Offset start, Offset end, Paint paint) {
    final delta = end - start;
    final distance = delta.distance;
    final direction = delta / distance;
    for (var i = 0.0; i < distance; i += 9) {
      canvas.drawLine(
        start + direction * i,
        start + direction * math.min(i + 5, distance),
        paint,
      );
    }
  }

  void _label(
    Canvas canvas,
    String text,
    Offset at,
    Color color, {
    double size = 10,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _SectionPainter oldDelegate) => true;
}
