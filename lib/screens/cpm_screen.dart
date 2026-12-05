import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';

class _Activity {
  _Activity(this.id, this.duration, this.predecessors);
  final String id;
  final TextEditingController duration;
  final TextEditingController predecessors;
  void dispose() {
    duration.dispose();
    predecessors.dispose();
  }
}

class CpmScreen extends StatefulWidget {
  const CpmScreen({super.key});
  @override
  State<CpmScreen> createState() => _CpmScreenState();
}

class _CpmScreenState extends State<CpmScreen> {
  final _activities = <_Activity>[
    _Activity('A', TextEditingController(text: '4'), TextEditingController()),
    _Activity('B', TextEditingController(text: '3'), TextEditingController()),
    _Activity(
      'C',
      TextEditingController(text: '5'),
      TextEditingController(text: 'A'),
    ),
    _Activity(
      'D',
      TextEditingController(text: '2'),
      TextEditingController(text: 'B'),
    ),
    _Activity(
      'E',
      TextEditingController(text: '3'),
      TextEditingController(text: 'C,D'),
    ),
  ];

  @override
  void dispose() {
    for (final activity in _activities) {
      activity.dispose();
    }
    super.dispose();
  }

  List<String> _preds(_Activity activity) => activity.predecessors.text
      .split(RegExp(r'[,،\s]+'))
      .map((value) => value.trim().toUpperCase())
      .where((value) => value.isNotEmpty)
      .toList();

  ({List<_Activity> order, String? error}) _topologicalOrder() {
    final byId = {for (final activity in _activities) activity.id: activity};
    final indegree = {for (final activity in _activities) activity.id: 0};
    final successors = {
      for (final activity in _activities) activity.id: <String>[],
    };
    for (final activity in _activities) {
      final duration = double.tryParse(activity.duration.text);
      if (duration == null || !duration.isFinite || duration < 0) {
        return (
          order: <_Activity>[],
          error: 'أدخل مدة رقمية غير سالبة للنشاط ${activity.id}.',
        );
      }
      for (final predecessor in _preds(activity)) {
        if (!byId.containsKey(predecessor)) {
          return (
            order: <_Activity>[],
            error: 'النشاط السابق $predecessor غير موجود.',
          );
        }
        indegree[activity.id] = indegree[activity.id]! + 1;
        successors[predecessor]!.add(activity.id);
      }
    }
    final ready = <String>[
      for (final activity in _activities)
        if (indegree[activity.id] == 0) activity.id,
    ];
    final order = <_Activity>[];
    while (ready.isNotEmpty) {
      final id = ready.removeAt(0);
      order.add(byId[id]!);
      for (final next in successors[id]!) {
        indegree[next] = indegree[next]! - 1;
        if (indegree[next] == 0) ready.add(next);
      }
    }
    if (order.length != _activities.length) {
      return (
        order: order,
        error: 'العلاقات تحتوي على حلقة؛ راجع الأنشطة السابقة.',
      );
    }
    return (order: order, error: null);
  }

  @override
  Widget build(BuildContext context) {
    final ordering = _topologicalOrder();
    final earlyStart = <String, double>{};
    final earlyFinish = <String, double>{};
    final lateStart = <String, double>{};
    final lateFinish = <String, double>{};
    final successors = {
      for (final activity in _activities) activity.id: <String>[],
    };
    for (final activity in _activities) {
      for (final predecessor in _preds(activity)) {
        successors[predecessor]?.add(activity.id);
      }
    }

    if (ordering.error == null) {
      for (final activity in ordering.order) {
        final start = _preds(activity).fold<double>(
          0,
          (maxFinish, id) => maxFinish > (earlyFinish[id] ?? 0)
              ? maxFinish
              : (earlyFinish[id] ?? 0),
        );
        earlyStart[activity.id] = start;
        earlyFinish[activity.id] =
            start + (double.tryParse(activity.duration.text) ?? 0);
      }
      final projectDuration = earlyFinish.values.fold<double>(
        0,
        (a, b) => a > b ? a : b,
      );
      for (final activity in ordering.order.reversed) {
        final finish = successors[activity.id]!.isEmpty
            ? projectDuration
            : successors[activity.id]!
                  .map((id) => lateStart[id]!)
                  .reduce((a, b) => a < b ? a : b);
        lateFinish[activity.id] = finish;
        lateStart[activity.id] =
            finish - (double.tryParse(activity.duration.text) ?? 0);
      }
    }
    final critical = <String>{
      for (final activity in _activities)
        if (ordering.error == null &&
            (lateStart[activity.id]! - earlyStart[activity.id]!).abs() < 1e-8)
          activity.id,
    };
    final projectDuration = earlyFinish.values.fold<double>(
      0,
      (a, b) => a > b ? a : b,
    );

    return LabPage(
      eyebrow: 'المرحلة الثالثة',
      title: 'مختبر الإدارة الهندسية — CPM',
      description: context.beamText(
        'احسب المسار الحرج ومدة المشروع.',
        'Calculate the critical path and project duration.',
      ),
      icon: Icons.account_tree_rounded,
      child: LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LabSectionTitle(
              title: 'شبكة الأنشطة',
              subtitle: 'اكتب المعرفات السابقة مفصولة بفواصل',
              icon: Icons.schema_rounded,
            ),
            const SizedBox(height: 12),
            for (final activity in _activities)
              LayoutBuilder(
                builder: (context, constraints) {
                  final remove = _activities.length > 2
                      ? IconButton(
                          tooltip: 'حذف النشاط',
                          onPressed: () => setState(() {
                            _activities.remove(activity);
                            activity.dispose();
                          }),
                          icon: Icon(
                            Icons.delete_outline,
                            color: LabColors.red,
                          ),
                        )
                      : const SizedBox.shrink();
                  if (constraints.maxWidth < 560) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: LabColors.background,
                        border: Border.all(color: LabColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: LabColors.teal.withValues(alpha: .1),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: LtrText(
                                  activity.id,
                                  style: TextStyle(
                                    color: LabColors.teal,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              remove,
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              SizedBox(
                                width: 140,
                                child: _field(
                                  activity.duration,
                                  'المدة',
                                  'يوم',
                                ),
                              ),
                              SizedBox(
                                width: 180,
                                child: _field(
                                  activity.predecessors,
                                  'الأنشطة السابقة',
                                  '',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: LtrText(
                            activity.id,
                            style: TextStyle(color: LabColors.teal),
                          ),
                        ),
                        Expanded(
                          child: _field(activity.duration, 'المدة', 'يوم'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _field(
                            activity.predecessors,
                            'الأنشطة السابقة',
                            '',
                          ),
                        ),
                        remove,
                      ],
                    ),
                  );
                },
              ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    final id = String.fromCharCode(65 + _activities.length);
                    _activities.add(
                      _Activity(
                        id,
                        TextEditingController(text: '1'),
                        TextEditingController(),
                      ),
                    );
                  }),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة نشاط'),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    for (final activity in _activities) {
                      activity.dispose();
                    }
                    _activities
                      ..clear()
                      ..addAll([
                        _Activity(
                          'A',
                          TextEditingController(text: '4'),
                          TextEditingController(),
                        ),
                        _Activity(
                          'B',
                          TextEditingController(text: '3'),
                          TextEditingController(),
                        ),
                        _Activity(
                          'C',
                          TextEditingController(text: '5'),
                          TextEditingController(text: 'A'),
                        ),
                        _Activity(
                          'D',
                          TextEditingController(text: '2'),
                          TextEditingController(text: 'B'),
                        ),
                        _Activity(
                          'E',
                          TextEditingController(text: '3'),
                          TextEditingController(text: 'C,D'),
                        ),
                      ]);
                  }),
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(
                    context.beamText('تحميل مثال جامعي', 'Load sample'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (ordering.error != null)
              Text(ordering.error!, style: TextStyle(color: LabColors.red))
            else ...[
              _result('مدة المشروع', projectDuration, 'يوم'),
              Text(
                'المسار الحرج: ${critical.join(' → ')}',
                style: TextStyle(
                  color: LabColors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final activity in ordering.order)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${activity.id}: ES ${earlyStart[activity.id]!.toStringAsFixed(1)}  EF ${earlyFinish[activity.id]!.toStringAsFixed(1)}  LS ${lateStart[activity.id]!.toStringAsFixed(1)}  LF ${lateFinish[activity.id]!.toStringAsFixed(1)}  Float ${(lateStart[activity.id]! - earlyStart[activity.id]!).toStringAsFixed(1)}',
                      style: TextStyle(
                        color: critical.contains(activity.id)
                            ? LabColors.teal
                            : LabColors.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, String unit) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: controller,
          onChanged: (_) => setState(() {}),
          keyboardType: label == 'الأنشطة السابقة'
              ? TextInputType.text
              : const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'مسح الحقل',
                    visualDensity: VisualDensity.compact,
                    iconSize: 17,
                    onPressed: () {
                      controller.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
            suffix: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(unit),
            ),
            isDense: true,
          ),
        ),
      );

  Widget _result(String label, double value, String unit) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        LtrText(
          '${value.toStringAsFixed(2)} $unit',
          style: TextStyle(color: LabColors.teal),
        ),
      ],
    ),
  );
}
