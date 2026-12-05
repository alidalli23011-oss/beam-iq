import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';

class TransportationScreen extends StatefulWidget {
  const TransportationScreen({super.key});
  @override
  State<TransportationScreen> createState() => _TransportationScreenState();
}

class _TransportationScreenState extends State<TransportationScreen> {
  final _radius = TextEditingController(text: '250');
  final _delta = TextEditingController(text: '45');
  final _speed = TextEditingController(text: '80');
  final _reaction = TextEditingController(text: '2.5');
  final _friction = TextEditingController(text: '0.35');
  double _n(TextEditingController c) => double.tryParse(c.text) ?? 0;

  @override
  void dispose() {
    for (final c in [_radius, _delta, _speed, _reaction, _friction]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _n(_radius);
    final delta = _n(_delta) * math.pi / 180;
    final tangent = r * math.tan(delta / 2);
    final length = r * delta;
    final chord = 2 * r * math.sin(delta / 2);
    final external = r * (1 / math.cos(delta / 2) - 1);
    final middle = r * (1 - math.cos(delta / 2));
    final speed = _n(_speed);
    final ssd =
        .278 * speed * _n(_reaction) +
        speed * speed / (254 * (_n(_friction) + 0));
    return LabPage(
      eyebrow: 'المرحلة الرابعة',
      title: 'مختبر هندسة الطرق والمواصلات',
      description: context.beamText(
        'احسب المنحنيات ومسافة التوقف الآمنة.',
        'Calculate road curves and stopping sight distance.',
      ),
      icon: Icons.add_road_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final curve = _curveCard(tangent, length, chord, external, middle);
          final stopping = _ssdCard(ssd);
          if (constraints.maxWidth < 850) {
            return Column(
              children: [curve, const SizedBox(height: 12), stopping],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: curve),
              const SizedBox(width: 12),
              Expanded(child: stopping),
            ],
          );
        },
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String unit) => SizedBox(
    width: 170,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: c,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: clearFieldButton(c, () => setState(() {})),
          suffix: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(unit),
          ),
        ),
      ),
    ),
  );

  Widget _curveCard(
    double tangent,
    double length,
    double chord,
    double external,
    double middle,
  ) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'المنحنى الأفقي الدائري',
          subtitle: 'Simple circular curve',
          icon: Icons.alt_route_rounded,
        ),
        const SizedBox(height: 12),
        _field(_radius, 'نصف القطر R', 'm'),
        _field(_delta, 'زاوية الانحراف Δ', '°'),
        const SizedBox(height: 10),
        _result('T = R tan(Δ/2)', tangent, 'm'),
        _result('L = πRΔ/180', length, 'm'),
        _result('C = 2R sin(Δ/2)', chord, 'm'),
        _result('E = R(sec(Δ/2) − 1)', external, 'm'),
        _result('M = R(1 − cos(Δ/2))', middle, 'm'),
      ],
    ),
  );

  Widget _ssdCard(double ssd) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'مسافة الرؤية للتوقف SSD',
          subtitle: 'SSD = 0.278 Vt + V²/(254f)',
          icon: Icons.visibility_rounded,
        ),
        const SizedBox(height: 12),
        _field(_speed, 'السرعة التصميمية V', 'km/h'),
        _field(_reaction, 'زمن الإدراك t', 's'),
        _field(_friction, 'معامل الاحتكاك f', ''),
        const SizedBox(height: 12),
        _result('مسافة الرؤية للتوقف', ssd, 'm'),
        Text(
          'المعادلة تفترض طريقاً مستوياً؛ لا تشمل تأثير الميل الطولي.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _result(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        LtrText(
          '${value.isFinite ? value.toStringAsFixed(2) : '—'} $unit',
          style: TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}
