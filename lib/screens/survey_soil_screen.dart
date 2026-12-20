import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';
import '../widgets/workspace_actions.dart';

class SurveySoilScreen extends StatefulWidget {
  const SurveySoilScreen({
    super.key,
    this.initialWorkspace,
    this.embedded = false,
  });

  final Map<String, dynamic>? initialWorkspace;
  final bool embedded;
  @override
  State<SurveySoilScreen> createState() => _SurveySoilScreenState();
}

class _SurveySoilScreenState extends State<SurveySoilScreen> {
  final _levelTableScroll = ScrollController();
  final bm = TextEditingController(text: '35.50');
  final List<_LevelObservation> _observations = [
    _LevelObservation(bs: '1.45'),
    _LevelObservation(intermediate: '1.80'),
    _LevelObservation(fs: '2.15'),
  ];
  final wet = TextEditingController(text: '220'),
      dry = TextEditingController(text: '180'),
      gamma = TextEditingController(text: '16'),
      qu = TextEditingController(text: '450'),
      fsf = TextEditingController(text: '3');
  double n(TextEditingController c) => double.tryParse(c.text) ?? 0;
  Map<String, Object?> get _workspace => {
    'bm': bm.text,
    'wet': wet.text,
    'dry': dry.text,
    'gamma': gamma.text,
    'qu': qu.text,
    'fsf': fsf.text,
    'observations': [
      for (final item in _observations)
        {
          'bs': item.bs.text,
          'intermediate': item.intermediate.text,
          'fs': item.fs.text,
        },
    ],
  };

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final inputs = <String, TextEditingController>{
      'bm': bm,
      'wet': wet,
      'dry': dry,
      'gamma': gamma,
      'qu': qu,
      'fsf': fsf,
    };
    for (final entry in inputs.entries) {
      if (data[entry.key] is! String) {
        throw FormatException(
          'Invalid surveying workspace field: ${entry.key}.',
        );
      }
    }
    final source = data['observations'];
    if (source is! List || source.isEmpty) {
      throw const FormatException('Invalid surveying observations.');
    }
    final readings = <_LevelObservation>[];
    for (final item in source) {
      if (item is! Map<String, dynamic> ||
          item['bs'] is! String ||
          item['intermediate'] is! String ||
          item['fs'] is! String) {
        for (final reading in readings) {
          reading.dispose();
        }
        throw const FormatException('Invalid surveying observation row.');
      }
      readings.add(
        _LevelObservation(
          bs: item['bs'] as String,
          intermediate: item['intermediate'] as String,
          fs: item['fs'] as String,
        ),
      );
    }
    setState(() {
      for (final entry in inputs.entries) {
        entry.value.text = data[entry.key] as String;
      }
      for (final observation in _observations) {
        observation.dispose();
      }
      _observations
        ..clear()
        ..addAll(readings);
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialWorkspace case final data?) _applyWorkspace(data);
  }

  List<_LevelRow?> get _levelRows {
    final benchmark = double.tryParse(bm.text);
    if (benchmark == null || !benchmark.isFinite) return const [];
    var rl = benchmark;
    double? hi;
    final rows = <_LevelRow?>[];
    for (final observation in _observations) {
      final rawReadings = [
        observation.bs.text.trim(),
        observation.intermediate.text.trim(),
        observation.fs.text.trim(),
      ];
      final readings = [
        for (final raw in rawReadings)
          raw.isEmpty ? null : double.tryParse(raw),
      ];
      final readingCount = rawReadings
          .where((value) => value.isNotEmpty)
          .length;
      if (readingCount == 0) {
        rows.add(null);
        continue;
      }
      if (readingCount != 1 ||
          List.generate(
            3,
            (index) => rawReadings[index].isNotEmpty && readings[index] == null,
          ).any((invalid) => invalid) ||
          readings.any(
            (value) => value != null && (!value.isFinite || value < 0),
          )) {
        return const [];
      }
      final backSight = readings[0];
      final intermediate = readings[1];
      final foreSight = readings[2];
      if (backSight != null) {
        hi = rl + backSight;
      } else if (hi == null) {
        return const [];
      }
      if (intermediate != null) {
        rl = hi - intermediate;
      } else if (foreSight != null) {
        rl = hi - foreSight;
      }
      rows.add(
        _LevelRow(
          backSight: backSight,
          intermediate: intermediate,
          foreSight: foreSight,
          hi: hi,
          rl: rl,
        ),
      );
    }
    return rows;
  }

  List<_LevelRow> get _validLevelRows =>
      _levelRows.whereType<_LevelRow>().toList(growable: false);

  double get _sumBs => _observations.fold(
    0,
    (sum, point) => sum + (double.tryParse(point.bs.text) ?? 0),
  );
  double get _sumFs => _observations.fold(
    0,
    (sum, point) => sum + (double.tryParse(point.fs.text) ?? 0),
  );
  @override
  void dispose() {
    for (final c in [bm, wet, dry, gamma, qu, fsf]) {
      c.dispose();
    }
    for (final point in _observations) {
      point.dispose();
    }
    _levelTableScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double w = n(dry) == 0 ? 0.0 : (n(wet) - n(dry)) / n(dry) * 100;
    final double gd = n(gamma) == 0
        ? 0.0
        : (n(gamma) / (1 + w / 100)).toDouble();
    final double qall = n(fsf) == 0 ? 0.0 : n(qu) / n(fsf);
    final double gdValue = gd, wValue = w, qallValue = qall;

    final content = LayoutBuilder(
      builder: (c, x) {
        final second = _soilCard(wValue, gdValue, qallValue);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _levelCard(),
            const SizedBox(height: 12),
            SizedBox(
              width: x.maxWidth < 850 ? null : (x.maxWidth - 12) / 2,
              child: second,
            ),
            const SizedBox(height: 100),
          ],
        );
      },
    );

    if (widget.embedded) {
      return content;
    }

    return LabPage(
      eyebrow: 'المرحلة الثانية والثالثة',
      title: 'مختبر المساحة والتربة',
      description: context.beamText(
        'احسب المناسيب وخصائص التربة وقابلية التحمل.',
        'Calculate elevations, soil properties, and bearing capacity.',
      ),
      icon: Icons.landscape_rounded,
      child: content,
    );
  }

  Widget _field(TextEditingController c, String l, String u) => SizedBox(
    width: 150,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: c,
        onChanged: (v) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l,
          suffix: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(u),
          ),
          suffixIcon: c.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'مسح الحقل',
                  visualDensity: VisualDensity.compact,
                  iconSize: 16,
                  onPressed: () {
                    c.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 24,
            minHeight: 24,
          ),
        ),
      ),
    ),
  );
  Widget _levelCard() => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkspaceActions(
          tool: 'survey_soil',
          data: _workspace,
          onImport: _applyWorkspace,
          isArabic: true,
        ),
        const SizedBox(height: 8),
        const LabSectionTitle(
          title: 'جدول التسوية الهندسية الآلي',
          subtitle: 'Leveling Table · HI method',
          icon: Icons.terrain_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 210,
              child: _field(bm, 'منسوب الروبير الأول BM', 'm'),
            ),
            SizedBox(
              width: 310,
              child: Text(
                'أدخل قراءة واحدة فقط لكل صف: BS أو IS أو FS. عند نقطة تحويل، سجّل FS ثم BS في الصف التالي.',
                style: TextStyle(color: LabColors.muted, fontSize: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Scrollbar(
          controller: _levelTableScroll,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _levelTableScroll,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            child: DataTable(
              columnSpacing: 14,
              headingRowHeight: 40,
              dataRowMinHeight: 52,
              dataRowMaxHeight: 60,
              columns: const [
                DataColumn(label: Text('النقطة')),
                DataColumn(label: Text('BS (m)')),
                DataColumn(label: Text('IS (m)')),
                DataColumn(label: Text('FS (m)')),
                DataColumn(label: Text('HI (m)')),
                DataColumn(label: Text('RL الجديد (m)')),
                DataColumn(label: Text('')),
              ],
              rows: [
                for (var index = 0; index < _observations.length; index++)
                  DataRow(
                    cells: [
                      DataCell(Text('نقطة ${index + 1}')),
                      DataCell(
                        _readingField(_observations[index].bs, 'BS-$index'),
                      ),
                      DataCell(
                        _readingField(
                          _observations[index].intermediate,
                          'IS-$index',
                        ),
                      ),
                      DataCell(
                        _readingField(_observations[index].fs, 'FS-$index'),
                      ),
                      DataCell(
                        Text(
                          index < _levelRows.length && _levelRows[index] != null
                              ? _levelRows[index]!.hi.toStringAsFixed(3)
                              : '—',
                        ),
                      ),
                      DataCell(
                        Text(
                          index < _levelRows.length && _levelRows[index] != null
                              ? _levelRows[index]!.rl.toStringAsFixed(3)
                              : '—',
                          style: TextStyle(color: LabColors.teal),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'حذف النقطة',
                          onPressed: _observations.length > 1
                              ? () => setState(() {
                                  _observations.removeAt(index).dispose();
                                })
                              : null,
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: LabColors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: () =>
                setState(() => _observations.add(_LevelObservation())),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة نقطة رصد'),
          ),
        ),
        const SizedBox(height: 8),
        if (_levelRows.isEmpty || _validLevelRows.isEmpty)
          Text(
            'تحقق من إدخال منسوب BM موجب/صالح وقراءة واحدة غير سالبة في كل صف.',
            style: TextStyle(color: LabColors.red, fontSize: 11),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LabColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: LabColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'التحقق الحسابي',
                  style: TextStyle(
                    color: LabColors.amber,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                _row('ΣBS − ΣFS', _sumBs - _sumFs, 'm'),
                _row(
                  'آخر RL − أول RL (BM)',
                  _validLevelRows.last.rl - n(bm),
                  'm',
                ),
                Text(
                  ((_sumBs - _sumFs) - (_validLevelRows.last.rl - n(bm)))
                              .abs() <
                          0.001
                      ? 'متوازن ✓'
                      : 'يوجد خطأ إقفال؛ راجع صفوف الرصد.',
                  style: TextStyle(
                    color:
                        ((_sumBs - _sumFs) - (_validLevelRows.last.rl - n(bm)))
                                .abs() <
                            0.001
                        ? LabColors.teal
                        : LabColors.red,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'طريقة الحساب: HI = RL السابقة + BS، وRL = HI − IS/FS.',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _readingField(TextEditingController controller, String key) =>
      SizedBox(
        width: 106,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            key: ValueKey(key),
            controller: controller,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح القراءة',
                      visualDensity: VisualDensity.compact,
                      iconSize: 15,
                      onPressed: () {
                        controller.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 24,
                minHeight: 24,
              ),
            ),
          ),
        ),
      );
  Widget _soilCard(double w, double gd, double qall) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'خصائص التربة والأساسات',
          icon: Icons.science_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _field(wet, 'الوزن الرطب', 'g'),
            _field(dry, 'الوزن الجاف', 'g'),
            _field(gamma, 'γ (اختياري)', 'kN/m³'),
            _field(qu, 'qu', 'kPa'),
            _field(fsf, 'FS', ''),
          ],
        ),
        const SizedBox(height: 12),
        _row('المحتوى المائي w', w, '%'),
        _row('تقريب γd', gd, 'kN/m³'),
        _row('قابلية التحمل المسموح qall', qall, 'kPa'),
      ],
    ),
  );
  Widget _row(String l, double v, String u) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(
      children: [
        Expanded(child: Text(l)),
        LtrText(
          '${v.isFinite ? v.toStringAsFixed(2) : '—'} $u',
          style: TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}

class _LevelObservation {
  _LevelObservation({String? bs, String? intermediate, String? fs})
    : bs = TextEditingController(text: bs ?? ''),
      intermediate = TextEditingController(text: intermediate ?? ''),
      fs = TextEditingController(text: fs ?? '');

  final TextEditingController bs;
  final TextEditingController intermediate;
  final TextEditingController fs;

  void dispose() {
    bs.dispose();
    intermediate.dispose();
    fs.dispose();
  }
}

class _LevelRow {
  const _LevelRow({
    required this.backSight,
    required this.intermediate,
    required this.foreSight,
    required this.hi,
    required this.rl,
  });

  final double? backSight;
  final double? intermediate;
  final double? foreSight;
  final double hi;
  final double rl;
}
