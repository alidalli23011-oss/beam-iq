import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/navigation_history_controller.dart';
import '../utils/workspace_data.dart';
import '../widgets/workspace_actions.dart';

enum _ToolkitTab { bbs, concrete, masonry, checklists }

enum _ChecklistKind { foundations, slabs, masonry }

class SiteEngineerToolkitScreen extends StatefulWidget {
  const SiteEngineerToolkitScreen({
    super.key,
    this.initialTabIndex,
    this.onNavigation,
  });

  final int? initialTabIndex;
  final NavigationStepCallback? onNavigation;

  @override
  State<SiteEngineerToolkitScreen> createState() =>
      _SiteEngineerToolkitScreenState();
}

class _SiteEngineerToolkitScreenState extends State<SiteEngineerToolkitScreen> {
  _ToolkitTab _tab = _ToolkitTab.bbs;
  final _bbsTableScroll = ScrollController();
  final List<_BbsItem> _bars = [
    _BbsItem(element: 'قاعدة F1', diameter: 16, length: '2.40', count: '24'),
    _BbsItem(element: 'عمود C1', diameter: 12, length: '3.20', count: '8'),
  ];
  int _lapFactor = 40;
  int _hookFactor = 12;

  final _concreteVolume = TextEditingController(text: '10');
  String _mixRatio = '1:2:4';
  double _concreteWaste = 5;

  final _wallLength = TextEditingController(text: '10');
  final _wallHeight = TextEditingController(text: '3');
  final _wallThickness = TextEditingController(text: '0.24');
  final _openings = TextEditingController(text: '2');
  String _masonryType = 'طابوق عراقي';

  final Map<_ChecklistKind, List<String>> _checklistItems = const {
    _ChecklistKind.foundations: [
      'مطابقة أقطار وعدد حديد التسليح مع المخططات',
      'قياس أطوال التراكب والتثبيت والتأكد من تباعدها',
      'تثبيت الغطاء الخرساني والكراسي والبسكوت',
      'فحص نظافة القاعدة واستقرار القالب قبل الصب',
      'مطابقة أشاير الأعمدة والمناسيب والمحاور',
      'توثيق الفحص واعتماد الاستشاري قبل الصب',
    ],
    _ChecklistKind.slabs: [
      'مطابقة تسليح الجسور والسقوف والحديد الإضافي',
      'فحص مواقع الفتحات والتسليح حولها',
      'تثبيت الغطاء الخرساني والتباعد والرباط',
      'فحص القوالب والدعامات والمناسيب والاستقامة',
      'تثبيت تمديدات الخدمات دون قطع حديد التسليح',
      'تجهيز الهزاز وخطة الصب والمعالجة',
      'اعتماد الاستلام قبل بدء صب الخرسانة',
    ],
    _ChecklistKind.masonry: [
      'فحص نوع الطابوق/البلوك وسلامته قبل الاستخدام',
      'ترطيب الطابوق عند الحاجة وفق نوعه وتعليمات الموقع',
      'ضبط استقامة الجدار وشاقوليته وسماكة المونة',
      'ربط الجدران بالأعمدة وتثبيت الشبك عند الالتقاء',
      'تركيب العتبات فوق الفتحات بالارتكاز المطلوب',
      'معالجة المباني واللبخ وحماية الزوايا',
    ],
  };
  final Map<_ChecklistKind, Set<int>> _checked = {
    for (final kind in _ChecklistKind.values) kind: <int>{},
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialTabIndex case final index?) {
      _tab = _ToolkitTab.values[index.clamp(0, 3).toInt()];
    }
    try {
      final project = workspaceFromCurrentUrl();
      if (project?['tool'] == 'site_toolkit') {
        _applyWorkspace(project!['data'] as Map<String, dynamic>);
      }
    } on FormatException catch (error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Invalid project link: ${error.message}')),
          );
        }
      });
    }
  }

  Map<String, Object?> get _workspace => {
    'tab': _tab.name,
    'lapFactor': _lapFactor,
    'hookFactor': _hookFactor,
    'bars': [
      for (final item in _bars)
        {
          'element': item.element.text,
          'diameter': item.diameter,
          'length': item.length.text,
          'count': item.count.text,
        },
    ],
    'concreteVolume': _concreteVolume.text,
    'mixRatio': _mixRatio,
    'concreteWaste': _concreteWaste,
    'wallLength': _wallLength.text,
    'wallHeight': _wallHeight.text,
    'wallThickness': _wallThickness.text,
    'openings': _openings.text,
    'masonryType': _masonryType,
  };

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final tabName = data['tab'];
    if (tabName is! String ||
        !_ToolkitTab.values.any((tab) => tab.name == tabName)) {
      throw const FormatException('Invalid site-toolkit tab.');
    }
    final rawBars = data['bars'];
    if (rawBars is! List || rawBars.isEmpty) {
      throw const FormatException(
        'A site project must include a bar schedule.',
      );
    }
    final bars = rawBars.map((value) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Invalid bar schedule item.');
      }
      final diameter = int.tryParse(value['diameter']?.toString() ?? '');
      if (diameter == null || ![10, 12, 16, 20, 25].contains(diameter)) {
        throw const FormatException('Invalid bar diameter.');
      }
      return _BbsItem(
        element: value['element']?.toString() ?? '',
        diameter: diameter,
        length: value['length']?.toString() ?? '',
        count: value['count']?.toString() ?? '',
      );
    }).toList();
    final lapFactor = int.tryParse(data['lapFactor']?.toString() ?? '');
    final hookFactor = int.tryParse(data['hookFactor']?.toString() ?? '');
    final waste = double.tryParse(data['concreteWaste']?.toString() ?? '');
    final mixRatio = data['mixRatio']?.toString();
    final masonryType = data['masonryType']?.toString();
    if ((lapFactor != null && ![40, 50].contains(lapFactor)) ||
        (hookFactor != null && ![12, 16].contains(hookFactor)) ||
        (waste != null && (!waste.isFinite || waste < 0 || waste > 15)) ||
        (mixRatio != null &&
            !['1:2:4', '1:1.5:3', '1:3:6'].contains(mixRatio)) ||
        (masonryType != null &&
            !['طابوق عراقي', 'بلوك'].contains(masonryType))) {
      for (final item in bars) {
        item.dispose();
      }
      throw const FormatException('Invalid site quantity settings.');
    }
    setState(() {
      for (final item in _bars) {
        item.dispose();
      }
      _bars
        ..clear()
        ..addAll(bars);
      _tab = _ToolkitTab.values.byName(tabName);
      _lapFactor = lapFactor ?? 40;
      _hookFactor = hookFactor ?? 12;
      _concreteVolume.text = data['concreteVolume']?.toString() ?? '';
      _mixRatio = mixRatio ?? '1:2:4';
      _concreteWaste = waste ?? 5;
      _wallLength.text = data['wallLength']?.toString() ?? '';
      _wallHeight.text = data['wallHeight']?.toString() ?? '';
      _wallThickness.text = data['wallThickness']?.toString() ?? '';
      _openings.text = data['openings']?.toString() ?? '';
      _masonryType = masonryType ?? 'طابوق عراقي';
    });
  }

  Future<void> _exportReport() {
    final concrete = _concreteQuantities;
    final masonry = _masonryQuantities;
    final isArabic = context.isBeamArabic;
    final report = switch (_tab) {
      _ToolkitTab.bbs => (
        isArabic ? 'جدول تفريد حديد التسليح' : 'Bar Bending Schedule',
        [
          for (var index = 0; index < _bars.length; index++)
            '${_bars[index].element.text}: Ø${_bars[index].diameter} mm, ${_bars[index].length.text} m × ${_bars[index].count.text}',
          'Lap splice: $_lapFactor d',
          'Hook length: $_hookFactor d',
        ],
        [
          'Bar weight: D² / 162 × total length',
          'Lap length = $_lapFactor × D; hook length = $_hookFactor × D',
        ],
        [
          'Total weight: ${_totalBarWeight.toStringAsFixed(2)} kg',
          'Estimated 12 m bars: $_stockBars',
        ],
      ),
      _ToolkitTab.concrete => (
        isArabic ? 'تقدير مواد الخرسانة' : 'Concrete Quantity Estimate',
        [
          'Concrete volume: ${_concreteVolume.text} m3',
          'Mix ratio: $_mixRatio',
          'Waste allowance: ${_concreteWaste.toStringAsFixed(0)}%',
        ],
        [
          'Dry volume = wet volume × 1.54 × (1 + waste)',
          'Distribute by mix ratio',
        ],
        [
          for (final entry in concrete.entries)
            '${entry.key}: ${entry.value.toStringAsFixed(2)}',
        ],
      ),
      _ToolkitTab.masonry => (
        isArabic ? 'تقدير مواد المباني' : 'Masonry Quantity Estimate',
        [
          'Wall length: ${_wallLength.text} m',
          'Wall height: ${_wallHeight.text} m',
          'Wall thickness: ${_wallThickness.text} m',
          'Openings area: ${_openings.text} m2',
          'Unit type: $_masonryType',
        ],
        ['Net wall area = length × height - openings'],
        [
          for (final entry in masonry.entries)
            '${entry.key}: ${entry.value.toStringAsFixed(2)}',
        ],
      ),
      _ToolkitTab.checklists => (
        isArabic ? 'قائمة تدقيق الموقع' : 'Site Inspection Checklist',
        ['Checklist type: ${_tab.name}'],
        ['Mark each item after on-site inspection.'],
        [
          for (final kind in _ChecklistKind.values)
            '${_tabName(_ToolkitTab.checklists)} ${kind.name}: ${_checked[kind]!.length} / ${_checklistItems[kind]!.length} completed',
        ],
      ),
    };
    return exportCalculationPdf(
      title: report.$1,
      inputs: report.$2,
      steps: report.$3,
      results: report.$4,
      isArabic: isArabic,
    );
  }

  double? _number(TextEditingController controller) {
    final value = double.tryParse(controller.text);
    return value != null && value.isFinite ? value : null;
  }

  @override
  void dispose() {
    for (final item in _bars) {
      item.dispose();
    }
    _bbsTableScroll.dispose();
    for (final controller in [
      _concreteVolume,
      _wallLength,
      _wallHeight,
      _wallThickness,
      _openings,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  List<_BbsResult?> get _bbsResults => _bars.map((item) {
    final length = _number(item.length);
    final count = _number(item.count);
    if (length == null ||
        count == null ||
        length <= 0 ||
        count <= 0 ||
        count != count.roundToDouble()) {
      return null;
    }
    return _BbsResult(
      diameter: item.diameter,
      length: length,
      count: count,
      lap: _lapFactor * item.diameter / 1000,
      hook: _hookFactor * item.diameter / 1000,
    );
  }).toList();

  double get _totalBarWeight => _bbsResults.whereType<_BbsResult>().fold(
    0,
    (sum, result) => sum + result.weight,
  );

  int get _stockBars => _bbsResults.whereType<_BbsResult>().fold(
    0,
    (sum, result) => sum + (result.totalLength / 12).ceil(),
  );

  Map<String, double> get _concreteQuantities {
    final volume = _number(_concreteVolume);
    if (volume == null || volume <= 0) return const {};
    final ratio = _mixRatio.split(':').map(double.parse).toList();
    final totalRatio = ratio.reduce((a, b) => a + b);
    final dryVolume = volume * 1.54 * (1 + _concreteWaste / 100);
    final cementKg = dryVolume * ratio[0] / totalRatio * 1440;
    return {
      'cement': cementKg,
      'bags': cementKg / 50,
      'sand': dryVolume * ratio[1] / totalRatio,
      'gravel': dryVolume * ratio[2] / totalRatio,
      'dryVolume': dryVolume,
    };
  }

  Map<String, double> get _masonryQuantities {
    final length = _number(_wallLength);
    final height = _number(_wallHeight);
    final thickness = _number(_wallThickness);
    final openings = _number(_openings);
    if (length == null ||
        height == null ||
        thickness == null ||
        openings == null ||
        length <= 0 ||
        height <= 0 ||
        thickness <= 0 ||
        openings < 0 ||
        openings >= length * height) {
      return const {};
    }
    final netArea = length * height - openings;
    final brick = _masonryType == 'طابوق عراقي';
    final faceArea = brick ? .24 * .075 : .39 * .19;
    final unitVolume = brick ? .24 * .115 * .075 : .39 * .19 * .19;
    final units = (netArea / faceArea * 1.05).ceilToDouble();
    final wallVolume = netArea * thickness;
    final mortarWet = math.max(0.0, wallVolume - units * unitVolume);
    final mortarDry = mortarWet * 1.33 * 1.05;
    final cementKg = mortarDry / 5 * 1440;
    return {
      'area': netArea,
      'units': units,
      'mortarWet': mortarWet,
      'cementBags': cementKg / 50,
      'sand': mortarDry * 4 / 5,
    };
  }

  @override
  Widget build(BuildContext context) {
    final concrete = _concreteQuantities;
    final masonry = _masonryQuantities;
    final arabic = context.isBeamArabic;
    return LabPage(
      eyebrow: context.beamText('أدوات مهندس الموقع', 'Site engineer tools'),
      title: context.beamText(
        'حقيبة مهندس الموقع (Site Engineer Toolkit)',
        'Site Engineer Toolkit',
      ),
      description: context.beamText(
        'أدوات يومية لتفريد الحديد، تقدير مواد الخرسانة والمباني، وقوائم تدقيق الاستلام بالموقع.',
        'Daily tools for bar schedules, concrete and masonry quantities, and site inspection checklists.',
      ),
      icon: Icons.construction_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WorkspaceActions(
            tool: 'site_toolkit',
            data: _workspace,
            onImport: _applyWorkspace,
            isArabic: arabic,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: _exportReport,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(arabic ? 'تصدير تقرير PDF' : 'Export PDF report'),
            ),
          ),
          Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              for (final tab in _ToolkitTab.values)
                ChoiceChip(
                  label: Text(_tabName(tab)),
                  selected: _tab == tab,
                  onSelected: (_) {
                    if (_tab == tab) return;
                    final (arabic, english) = switch (tab) {
                      _ToolkitTab.bbs => (
                        'تفريد حديد التسليح',
                        'Bar Bending Schedule',
                      ),
                      _ToolkitTab.concrete => (
                        'مواد الخرسانة',
                        'Concrete Materials',
                      ),
                      _ToolkitTab.masonry => (
                        'الطابوق والبلوك',
                        'Brick & Block',
                      ),
                      _ToolkitTab.checklists => ('قوائم التدقيق', 'Checklists'),
                    };
                    widget.onNavigation?.call(
                      arabic,
                      english,
                      tab.index,
                      () => setState(() => _tab = tab),
                    );
                    setState(() => _tab = tab);
                  },
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .015),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                _ToolkitTab.bbs => _bbsCard(),
                _ToolkitTab.concrete => _concreteCard(concrete),
                _ToolkitTab.masonry => _masonryCard(masonry),
                _ToolkitTab.checklists => _checklistCard(),
              },
            ),
          ),
        ],
      ),
    );
  }

  static String _tabName(_ToolkitTab tab) => switch (tab) {
    _ToolkitTab.bbs => 'تفريد حديد التسليح BBS',
    _ToolkitTab.concrete => 'مواد الخرسانة',
    _ToolkitTab.masonry => 'الطابوق والبلوك',
    _ToolkitTab.checklists => 'قوائم التدقيق',
  };

  Widget _bbsCard() => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'جدول تفريد حديد التسليح',
          subtitle: 'Bar Bending Schedule · W = d² / 162 × L',
          icon: Icons.straighten_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<int>(
                key: const ValueKey('bbs-lap-factor'),
                isExpanded: true,
                initialValue: _lapFactor,
                decoration: const InputDecoration(labelText: 'التراكب'),
                items: const [
                  DropdownMenuItem(value: 40, child: Text('Lap splice = 40d')),
                  DropdownMenuItem(value: 50, child: Text('Lap splice = 50d')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _lapFactor = value);
                },
              ),
            ),
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<int>(
                key: const ValueKey('bbs-hook-factor'),
                isExpanded: true,
                initialValue: _hookFactor,
                decoration: const InputDecoration(labelText: 'طول العكفة'),
                items: const [
                  DropdownMenuItem(
                    value: 12,
                    child: Text('قياسية (12d)', style: TextStyle(fontSize: 11)),
                  ),
                  DropdownMenuItem(
                    value: 16,
                    child: Text('عكفة (16d)', style: TextStyle(fontSize: 11)),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _hookFactor = value);
                },
              ),
            ),
            OutlinedButton.icon(
              key: const ValueKey('bbs-add-item'),
              onPressed: () => setState(() => _bars.add(_BbsItem())),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة بند'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'الطول المدخل هو طول القطعة الصافي؛ يضاف طول التراكب والعكفة إلى كل قطعة. يُقدّر الشراء على أساس أسياخ تجارية بطول 12 m دون تحسين قصّ الهدر.',
          style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
        ),
        const SizedBox(height: 8),
        Scrollbar(
          controller: _bbsTableScroll,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _bbsTableScroll,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            child: DataTable(
              columnSpacing: 13,
              headingRowHeight: 40,
              dataRowMinHeight: 58,
              dataRowMaxHeight: 64,
              columns: const [
                DataColumn(label: Text('العنصر')),
                DataColumn(label: Text('القطر')),
                DataColumn(label: Text('الطول الصافي (m)')),
                DataColumn(label: Text('العدد')),
                DataColumn(label: Text('التراكب (m)')),
                DataColumn(label: Text('العكفة (m)')),
                DataColumn(label: Text('الوزن (kg)')),
                DataColumn(label: Text('')),
              ],
              rows: [
                for (var index = 0; index < _bars.length; index++)
                  DataRow(
                    cells: [
                      DataCell(
                        _bbsTextField(
                          _bars[index].element,
                          'bbs-element-$index',
                        ),
                      ),
                      DataCell(_diameterSelector(_bars[index], index)),
                      DataCell(
                        _bbsTextField(_bars[index].length, 'bbs-length-$index'),
                      ),
                      DataCell(
                        _bbsTextField(_bars[index].count, 'bbs-count-$index'),
                      ),
                      DataCell(
                        Text(_resultAt(index)?.lap.toStringAsFixed(3) ?? '—'),
                      ),
                      DataCell(
                        Text(_resultAt(index)?.hook.toStringAsFixed(3) ?? '—'),
                      ),
                      DataCell(
                        Text(
                          _resultAt(index)?.weight.toStringAsFixed(2) ?? '—',
                          style: TextStyle(color: LabColors.teal),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'حذف البند',
                          onPressed: _bars.length > 1
                              ? () => setState(
                                  () => _bars.removeAt(index).dispose(),
                                )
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
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _metric('الوزن الإجمالي', _totalBarWeight, 'kg'),
            _metric('الوزن الإجمالي', _totalBarWeight / 1000, 'طن'),
            _metric('أسياخ 12 m المقدّرة للشراء', _stockBars.toDouble(), 'سيخ'),
          ],
        ),
      ],
    ),
  );

  _BbsResult? _resultAt(int index) {
    if (index >= _bbsResults.length) return null;
    return _bbsResults[index];
  }

  Widget _bbsTextField(TextEditingController controller, String key) =>
      SizedBox(
        width: 116,
        child: TextField(
          key: ValueKey(key),
          controller: controller,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            key.startsWith('bbs-count-')
                ? FilteringTextInputFormatter.digitsOnly
                : FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          decoration: InputDecoration(
            isDense: true,
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'مسح الحقل',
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
      );

  Widget _diameterSelector(_BbsItem item, int index) => SizedBox(
    width: 100,
    child: DropdownButtonFormField<int>(
      key: ValueKey('bbs-diameter-$index-${item.diameter}'),
      isExpanded: true,
      initialValue: item.diameter,
      decoration: const InputDecoration(isDense: true),
      items: const [8, 10, 12, 16, 20, 25, 32]
          .map(
            (diameter) =>
                DropdownMenuItem(value: diameter, child: Text('Ø$diameter')),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) setState(() => item.diameter = value);
      },
    ),
  );

  Widget _concreteCard(Map<String, double> quantities) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'حاسبة مواد الخرسانة',
          subtitle: 'المعامل الجاف + الهدر يطبقان قبل توزيع النسبة',
          icon: Icons.view_in_ar_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _field(
              _concreteVolume,
              'حجم الخرسانة',
              'm³',
              'site-concrete-volume',
            ),
            SizedBox(
              width: 175,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _mixRatio,
                decoration: const InputDecoration(labelText: 'نسبة الخلط'),
                items: const [
                  DropdownMenuItem(value: '1:2:4', child: Text('1:2:4')),
                  DropdownMenuItem(value: '1:1.5:3', child: Text('1:1.5:3')),
                  DropdownMenuItem(value: '1:3:6', child: Text('1:3:6')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _mixRatio = value);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: Text('الهدر الإضافي')),
            Expanded(
              flex: 3,
              child: Slider(
                key: const ValueKey('site-concrete-waste'),
                value: _concreteWaste,
                min: 0,
                max: 15,
                divisions: 15,
                label: '${_concreteWaste.toStringAsFixed(0)}%',
                onChanged: (value) => setState(() => _concreteWaste = value),
              ),
            ),
            Text('${_concreteWaste.toStringAsFixed(0)}%'),
          ],
        ),
        if (quantities.isEmpty)
          Text(
            'أدخل حجماً موجباً صالحاً.',
            style: TextStyle(color: LabColors.red),
          )
        else ...[
          _metric('السمنت (أكياس 50 kg)', quantities['bags']!, 'كيس'),
          _metric('وزن السمنت', quantities['cement']!, 'kg'),
          _metric('الرمل', quantities['sand']!, 'm³'),
          _metric('الحصى', quantities['gravel']!, 'm³'),
          _metric('حجم المواد الجاف مع الهدر', quantities['dryVolume']!, 'm³'),
          Text(
            'الأساس الحسابي: معامل حجم جاف 1.54، كثافة سائبة للسمنت 1440 kg/m³، إضافة إلى الهدر المختار.',
            style: TextStyle(color: LabColors.muted, fontSize: 10),
          ),
        ],
      ],
    ),
  );

  Widget _masonryCard(Map<String, double> quantities) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'حاسبة الطابوق والبلوك والمونة',
          icon: Icons.grid_on_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          runSpacing: 8,
          children: [
            _field(_wallLength, 'طول الجدار', 'm', 'site-wall-length'),
            _field(_wallHeight, 'ارتفاع الجدار', 'm', 'site-wall-height'),
            _field(_wallThickness, 'سمك الجدار', 'm', 'site-wall-thickness'),
            _field(_openings, 'مساحة الأبواب والشبابيك', 'm²', 'site-openings'),
            SizedBox(
              width: 205,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _masonryType,
                decoration: const InputDecoration(labelText: 'نوع وحدة البناء'),
                items: const [
                  DropdownMenuItem(
                    value: 'طابوق عراقي',
                    child: Text('طابوق عراقي'),
                  ),
                  DropdownMenuItem(value: 'بلوك', child: Text('بلوك')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _masonryType = value);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (quantities.isEmpty)
          Text(
            'تحقق من الأبعاد؛ يجب أن تكون الفتحات أصغر من مساحة الجدار.',
            style: TextStyle(color: LabColors.red),
          )
        else ...[
          _metric('مساحة الجدار الصافية', quantities['area']!, 'm²'),
          _metric('عدد الوحدات مع هدر 5%', quantities['units']!, 'وحدة'),
          _metric('حجم المونة الرطبة', quantities['mortarWet']!, 'm³'),
          _metric(
            'السمنت للمونة (أكياس 50 kg)',
            quantities['cementBags']!,
            'كيس',
          ),
          _metric('الرمل للمونة', quantities['sand']!, 'm³'),
          Text(
            'تقدير المونة بنسبة حجمية 1:4 (سمنت:رمل)، معامل جاف 1.33 وهدر 5%. أبعاد الوحدات وموديول اللحام افتراضية؛ عدّل السمك وافحص واقع الموقع.',
            style: TextStyle(color: LabColors.muted, fontSize: 10, height: 1.5),
          ),
        ],
      ],
    ),
  );

  Widget _checklistCard() => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabSectionTitle(
          title: 'قوائم تدقيق الاستلام بالموقع',
          subtitle: 'علّم البنود وتابع نسبة الإنجاز',
          icon: Icons.checklist_rounded,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in _ChecklistKind.values)
              ChoiceChip(
                label: Text(_checklistName(kind)),
                selected: _selectedChecklist == kind,
                onSelected: (_) => setState(() => _selectedChecklist = kind),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final items = _checklistItems[_selectedChecklist]!;
            final checked = _checked[_selectedChecklist]!;
            final progress = checked.length / items.length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: LabColors.border,
                        color: LabColors.teal,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${(progress * 100).round()}%'),
                  ],
                ),
                const SizedBox(height: 8),
                for (var index = 0; index < items.length; index++)
                  Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      key: ValueKey('check-${_selectedChecklist.name}-$index'),
                      value: checked.contains(index),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: LabColors.teal,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        items[index],
                        style: const TextStyle(fontSize: 12),
                      ),
                      onChanged: (value) => setState(() {
                        if (value == true) {
                          checked.add(index);
                        } else {
                          checked.remove(index);
                        }
                      }),
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    key: const ValueKey('checklist-reset'),
                    onPressed: checked.isEmpty
                        ? null
                        : () => setState(checked.clear),
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('إعادة ضبط القائمة'),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    ),
  );

  _ChecklistKind _selectedChecklist = _ChecklistKind.foundations;

  static String _checklistName(_ChecklistKind kind) => switch (kind) {
    _ChecklistKind.foundations => 'الأسس والأعمدة',
    _ChecklistKind.slabs => 'السقوف والجسور قبل الصب',
    _ChecklistKind.masonry => 'البناء واللبخ',
  };

  Widget _field(
    TextEditingController controller,
    String label,
    String unit,
    String key,
  ) => SizedBox(
    width: 190,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        key: ValueKey(key),
        controller: controller,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'مسح الحقل',
                  visualDensity: VisualDensity.compact,
                  iconSize: 16,
                  onPressed: () {
                    controller.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
      ),
    ),
  );

  Widget _metric(String label, double value, String unit) => Container(
    constraints: const BoxConstraints(minWidth: 180),
    margin: const EdgeInsetsDirectional.only(end: 8, bottom: 8),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: LabColors.background,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: LabColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: LabColors.muted, fontSize: 10)),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '${value.toStringAsFixed(2)} $unit',
                  style: TextStyle(
                    color: LabColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'نسخ النتيجة',
              visualDensity: VisualDensity.compact,
              iconSize: 17,
              onPressed: () async {
                final text = '${value.toStringAsFixed(2)} $unit';
                await Clipboard.setData(ClipboardData(text: text));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم نسخ النتيجة'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }
              },
              icon: Icon(Icons.copy_rounded, color: LabColors.muted),
            ),
          ],
        ),
      ],
    ),
  );
}

class _BbsItem {
  _BbsItem({
    String element = 'عنصر جديد',
    this.diameter = 16,
    String length = '3',
    String count = '1',
  }) : element = TextEditingController(text: element),
       length = TextEditingController(text: length),
       count = TextEditingController(text: count);

  final TextEditingController element;
  int diameter;
  final TextEditingController length;
  final TextEditingController count;

  void dispose() {
    element.dispose();
    length.dispose();
    count.dispose();
  }
}

class _BbsResult {
  const _BbsResult({
    required this.diameter,
    required this.length,
    required this.count,
    required this.lap,
    required this.hook,
  });

  final int diameter;
  final double length;
  final double count;
  final double lap;
  final double hook;

  double get totalLength => (length + lap + hook) * count;
  double get weight => diameter * diameter / 162 * totalLength;
}
