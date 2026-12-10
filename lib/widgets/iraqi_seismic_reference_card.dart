import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';

class _Governorate {
  const _Governorate(this.arabic, this.english, this.zone);

  final String arabic;
  final String english;
  final double zone;
}

class IraqiSeismicReferenceCard extends StatefulWidget {
  const IraqiSeismicReferenceCard({super.key});

  @override
  State<IraqiSeismicReferenceCard> createState() =>
      _IraqiSeismicReferenceCardState();
}

class _IraqiSeismicReferenceCardState extends State<IraqiSeismicReferenceCard> {
  static const _governorates = [
    _Governorate('بغداد', 'Baghdad', .075),
    _Governorate('البصرة', 'Basra', .05),
    _Governorate('أربيل', 'Erbil', .15),
    _Governorate('السليمانية', 'Sulaymaniyah', .20),
    _Governorate('نينوى (الموصل)', 'Nineveh (Mosul)', .10),
    _Governorate('النجف', 'Najaf', .05),
    _Governorate('كربلاء', 'Karbala', .075),
    _Governorate('كركوك', 'Kirkuk', .15),
    _Governorate('دهوك', 'Duhok', .15),
    _Governorate('الأنبار', 'Al Anbar', .05),
    _Governorate('ديالى', 'Diyala', .15),
    _Governorate('واسط', 'Wasit', .075),
    _Governorate('ميسان', 'Maysan', .05),
    _Governorate('ذي قار', 'Dhi Qar', .05),
    _Governorate('المثنى', 'Al Muthanna', .05),
    _Governorate('القادسية', 'Al-Qadisiyyah', .05),
    _Governorate('بابل', 'Babil', .075),
    _Governorate('صلاح الدين', 'Saladin', .10),
  ];
  static const _soilFactors = [0.8, 1.0, 1.2, 1.4, 1.7];

  final _weightController = TextEditingController(text: '10000');
  final _zoneController = TextEditingController(text: '0.075');
  int _governorateIndex = 0;
  int _soilIndex = 2;
  double _importanceFactor = 1.0;
  double _responseFactor = 5.0;

  @override
  void dispose() {
    _weightController.dispose();
    _zoneController.dispose();
    super.dispose();
  }

  String _text(BuildContext context, String arabic, String english) =>
      context.beamText(arabic, english);

  @override
  Widget build(BuildContext context) {
    final weight = double.tryParse(_weightController.text) ?? 0;
    final zoneFactor = double.tryParse(_zoneController.text) ?? 0;
    final soilFactor = _soilFactors[_soilIndex];
    final coefficient =
        zoneFactor * soilFactor * _importanceFactor / _responseFactor;
    final baseShear = coefficient * weight;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabSectionTitle(
            title: _text(
              context,
              'المدونات العراقية',
              'Iraqi Seismic & Concrete Reference',
            ),
            subtitle: _text(
              context,
              'مدونة الزلازل SBC 303 · مدونة الخرسانة SBC 304 / IQS',
              'Seismic SBC 303 · Concrete SBC 304 / IQS',
            ),
            icon: Icons.landscape_rounded,
          ),
          const SizedBox(height: 8),
          Text(
            _text(
              context,
              'حاسبة قص القاعدة التقديرية المبسطة: V = Cs × W؛ عوامل المناطق والتربة أدناه قيم أولية إرشادية وليست بديلاً عن خريطة الخطر الزلزالي والنص المعتمد للمشروع.',
              'Preliminary simplified base-shear estimate: V = Cs × W. The governorate and soil factors below are indicative defaults, not a substitute for the project-adopted seismic hazard map and code.',
            ),
            style: TextStyle(color: LabColors.muted, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<int>(
                  initialValue: _governorateIndex,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: _text(context, 'المحافظة', 'Governorate'),
                  ),
                  items: List.generate(
                    _governorates.length,
                    (index) => DropdownMenuItem(
                      value: index,
                      child: Text(
                        _text(
                          context,
                          _governorates[index].arabic,
                          _governorates[index].english,
                        ),
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _governorateIndex = value;
                        _zoneController.text = _governorates[value].zone
                            .toStringAsFixed(3);
                      });
                    }
                  },
                ),
              ),
              SizedBox(
                width: 175,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: _zoneController,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _text(
                        context,
                        'معامل المنطقة Z',
                        'Zone factor Z',
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<int>(
                  initialValue: _soilIndex,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: _text(context, 'نوع التربة', 'Soil type'),
                  ),
                  items: List.generate(
                    _soilFactors.length,
                    (index) => DropdownMenuItem(
                      value: index,
                      child: Text(
                        '${_text(context, 'الفئة', 'Class')} ${String.fromCharCode(65 + index)} · Fs ${_soilFactors[index].toStringAsFixed(1)}',
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) setState(() => _soilIndex = value);
                  },
                ),
              ),
              SizedBox(
                width: 175,
                child: DropdownButtonFormField<double>(
                  initialValue: _importanceFactor,
                  decoration: InputDecoration(
                    labelText: _text(
                      context,
                      'معامل الأهمية I',
                      'Importance factor I',
                    ),
                  ),
                  items: const [1.0, 1.25, 1.5]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: LtrText(value.toStringAsFixed(2)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _importanceFactor = value);
                    }
                  },
                ),
              ),
              SizedBox(
                width: 175,
                child: DropdownButtonFormField<double>(
                  initialValue: _responseFactor,
                  decoration: InputDecoration(
                    labelText: _text(
                      context,
                      'معامل السلوك R',
                      'Response factor R',
                    ),
                  ),
                  items: const [3.0, 5.0, 8.0]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: LtrText(value.toStringAsFixed(1)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _responseFactor = value);
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: _weightController,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _text(
                        context,
                        'الوزن الزلزالي W',
                        'Seismic weight W',
                      ),
                      suffixText: 'kN',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _result(
            _text(context, 'معامل المنطقة Z', 'Zone factor Z'),
            '${zoneFactor.toStringAsFixed(3)} · ${_text(context, 'قيمة ابتدائية', 'editable default')}',
          ),
          _result(
            'Cs = Z × Fs × I / R',
            '${zoneFactor.toStringAsFixed(3)} × ${soilFactor.toStringAsFixed(1)} × ${_importanceFactor.toStringAsFixed(2)} / ${_responseFactor.toStringAsFixed(1)} = ${coefficient.toStringAsFixed(4)}',
          ),
          _result(
            'V = Cs × W',
            weight.isFinite &&
                    weight > 0 &&
                    zoneFactor.isFinite &&
                    zoneFactor > 0
                ? '${coefficient.toStringAsFixed(4)} × ${weight.toStringAsFixed(2)} kN = ${baseShear.toStringAsFixed(2)} kN'
                : _text(
                    context,
                    'أدخل وزناً موجباً',
                    'Enter a positive weight',
                  ),
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _result(String label, String value, {bool highlight = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: highlight ? LabColors.text : LabColors.muted,
                ),
              ),
            ),
            Flexible(
              child: LtrText(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: highlight ? LabColors.teal : LabColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}
