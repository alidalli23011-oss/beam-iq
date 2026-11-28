import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../lab_theme.dart';

class _UnitDefinition {
  const _UnitDefinition(this.symbol, this.name, this.toBase);

  final String symbol;
  final String name;
  final double toBase;
}

class _UnitCategory {
  const _UnitCategory(this.name, this.symbol, this.units, this.description);

  final String name;
  final String symbol;
  final List<_UnitDefinition> units;
  final String description;
}

const _categories = [
  _UnitCategory('القوة', 'F', [
    _UnitDefinition('kN', 'كيلو نيوتن', 1000),
    _UnitDefinition('lb', 'رطل قوة (lbf)', 4.4482216152605),
  ], '1 kN = 224.809 lb'),
  _UnitCategory('الإجهاد والضغط', 'σ', [
    _UnitDefinition('MPa', 'ميغاباسكال', 1000000),
    _UnitDefinition('psi', 'رطل/بوصة²', 6894.757293168),
    _UnitDefinition('kPa', 'كيلوباسكال', 1000),
  ], '1 MPa = 1000 kPa ≈ 145.038 psi'),
  _UnitCategory('العزم', 'M', [
    _UnitDefinition('kN·m', 'كيلو نيوتن · متر', 1000),
    _UnitDefinition('lb·ft', 'رطل قوة · قدم', 1.3558179483314),
  ], '1 kN·m ≈ 737.562 lb·ft'),
  _UnitCategory('الطول', 'L', [
    _UnitDefinition('m', 'متر', 1),
    _UnitDefinition('ft', 'قدم', 0.3048),
    _UnitDefinition('in', 'بوصة', 0.0254),
  ], '1 m ≈ 3.28084 ft = 39.3701 in'),
  _UnitCategory('الكثافة', 'ρ', [
    _UnitDefinition('kg/m³', 'كيلوغرام/متر³', 1),
    _UnitDefinition('lb/ft³', 'رطل/قدم³', 16.01846337396),
  ], '1 kg/m³ ≈ 0.062428 lb/ft³'),
];

class UnitConverterPage extends StatefulWidget {
  const UnitConverterPage({super.key});

  @override
  State<UnitConverterPage> createState() => _UnitConverterPageState();
}

class _UnitConverterPageState extends State<UnitConverterPage> {
  final _inputController = TextEditingController(text: '1');
  int _categoryIndex = 0;
  int _fromIndex = 0;
  int _toIndex = 1;

  _UnitCategory get _category => _categories[_categoryIndex];
  double? get _input => double.tryParse(_inputController.text);
  double? get _converted {
    final value = _input;
    if (value == null) return null;
    return value *
        _category.units[_fromIndex].toBase /
        _category.units[_toIndex].toBase;
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _changeCategory(int index) {
    setState(() {
      _categoryIndex = index;
      _fromIndex = 0;
      _toIndex = 1;
      if (_toIndex >= _category.units.length) _toIndex = 0;
    });
  }

  void _swap() {
    final converted = _converted;
    setState(() {
      final previousFrom = _fromIndex;
      _fromIndex = _toIndex;
      _toIndex = previousFrom;
      if (converted != null) {
        _inputController.text = converted.toStringAsPrecision(8);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final category = _category;
    final value = _converted;
    return LabPage(
      eyebrow: 'حسابات وتحويلات هندسية',
      title: 'محول الوحدات الهندسي',
      description:
          'تحويلات فورية دقيقة لوحدات الأحمال والإجهاد والعزوم والأطوال والكثافة المستخدمة في الهندسة المدنية.',
      icon: Icons.swap_horiz_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 620 ? 2 : 5;
          final gap = 8.0;
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: List.generate(_categories.length, (index) {
                  final item = _categories[index];
                  return SizedBox(
                    width: width,
                    child: _CategoryButton(
                      title: item.name,
                      symbol: item.symbol,
                      selected: index == _categoryIndex,
                      onTap: () => _changeCategory(index),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 15),
              LabCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LabSectionTitle(
                      title: 'تحويل ${category.name}',
                      subtitle: category.description,
                      icon: Icons.calculate_rounded,
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, innerConstraints) {
                        if (innerConstraints.maxWidth < 560) {
                          return Column(
                            children: [
                              _ValueInput(
                                controller: _inputController,
                                unit: category.units[_fromIndex],
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 9),
                              Align(
                                alignment: Alignment.center,
                                child: IconButton.filledTonal(
                                  onPressed: _swap,
                                  tooltip: 'تبديل الوحدات',
                                  icon: const Icon(Icons.swap_vert_rounded),
                                ),
                              ),
                              const SizedBox(height: 9),
                              _ResultPanel(
                                value: value,
                                unit: category.units[_toIndex],
                                onUnitChanged: (index) =>
                                    setState(() => _toIndex = index),
                                units: category.units,
                              ),
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: _ValueInput(
                                controller: _inputController,
                                unit: category.units[_fromIndex],
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 10,
                              ),
                              child: IconButton.filledTonal(
                                onPressed: _swap,
                                tooltip: 'تبديل الوحدات',
                                icon: const Icon(Icons.swap_horiz_rounded),
                              ),
                            ),
                            Expanded(
                              child: _ResultPanel(
                                value: value,
                                unit: category.units[_toIndex],
                                onUnitChanged: (index) =>
                                    setState(() => _toIndex = index),
                                units: category.units,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: LabColors.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: LtrText(
                        value == null
                            ? 'أدخل قيمة رقمية لعرض نتيجة التحويل.'
                            : '${_formatInput(_input!)} ${category.units[_fromIndex].symbol} = ${_formatInput(value)} ${category.units[_toIndex].symbol}',
                        style: const TextStyle(
                          color: LabColors.teal,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              LabCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LabSectionTitle(
                      title: 'مرجع سريع',
                      subtitle: 'عوامل تحويل شائعة في المسائل المدنية',
                      icon: Icons.menu_book_rounded,
                    ),
                    const SizedBox(height: 13),
                    for (final item in _categories)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: LtrText(
                                item.description,
                                style: const TextStyle(
                                  color: LabColors.muted,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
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

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.title,
    required this.symbol,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String symbol;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? LabColors.teal.withValues(alpha: .1)
              : LabColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? LabColors.teal.withValues(alpha: .4)
                : LabColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LtrText(
              symbol,
              style: TextStyle(
                color: selected ? LabColors.teal : LabColors.muted,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueInput extends StatelessWidget {
  const _ValueInput({
    required this.controller,
    required this.unit,
    required this.onChanged,
  });

  final TextEditingController controller;
  final _UnitDefinition unit;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'القيمة',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  hintText: 'أدخل قيمة',
                  suffixIcon: clearFieldButton(controller, () => onChanged('')),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                ],
                onChanged: onChanged,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              decoration: BoxDecoration(
                color: LabColors.surfaceRaised,
                borderRadius: BorderRadius.circular(10),
              ),
              child: LtrText(
                unit.symbol,
                style: const TextStyle(
                  color: LabColors.teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.value,
    required this.unit,
    required this.onUnitChanged,
    required this.units,
  });

  final double? value;
  final _UnitDefinition unit;
  final ValueChanged<int> onUnitChanged;
  final List<_UnitDefinition> units;

  @override
  Widget build(BuildContext context) {
    final index = units.indexOf(unit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'النتيجة',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 55,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(
                  color: LabColors.background,
                  border: Border.all(color: LabColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: LtrText(
                  value == null ? '—' : _formatInput(value!),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<int>(
              value: index,
              dropdownColor: LabColors.surfaceRaised,
              borderRadius: BorderRadius.circular(12),
              items: [
                for (var i = 0; i < units.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: LtrText(
                      units[i].symbol,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) onUnitChanged(value);
              },
            ),
          ],
        ),
      ],
    );
  }
}

String _formatInput(double value) {
  if (!value.isFinite) return '—';
  if (value == 0) return '0';
  if (value.abs() >= 1e8 || value.abs() < 1e-5) {
    return value.toStringAsExponential(4);
  }
  return value.toStringAsPrecision(7).replaceFirst(RegExp(r'\.?0+$'), '');
}
