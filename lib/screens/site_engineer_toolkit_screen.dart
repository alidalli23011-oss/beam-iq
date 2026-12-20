import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/navigation_history_controller.dart';
import '../utils/workspace_data.dart';
import '../widgets/workspace_actions.dart';

enum _ToolkitTab {
  bbs,
  rebarSub,
  concrete,
  masonry,
  curingFormwork,
  concreteCover,
  checklists,
  rfi,
}

enum _ChecklistKind { foundations, slabs, masonry }

enum _CheckStatus { none, accepted, rejected, notApplicable }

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

  // Rebar Substitution Calculator
  int _subOrigDiameter = 16;
  final _subOrigSpacing = TextEditingController(text: '150');
  int _subNewDiameter = 12;
  String _subElementType = 'سقف / بلاطة (Slab)';

  // Concrete Estimator & Pour Planner
  final _concreteVolume = TextEditingController(text: '10');
  String _mixRatio = '1:2:4';
  double _concreteWaste = 5;
  int _truckCapacity = 8;
  double _ambientTemp = 35;

  // Masonry
  final _wallLength = TextEditingController(text: '10');
  final _wallHeight = TextEditingController(text: '3');
  final _wallThickness = TextEditingController(text: '0.24');
  final _openings = TextEditingController(text: '2');
  String _masonryType = 'طابوق عراقي';

  // Curing & Formwork Removal Calculator
  String _curingElement = 'أعمدة وجوانب راسية (Columns & Beam Sides)';
  final _curingCastingDateController = TextEditingController(
    text: DateTime.now().toString().split(' ')[0],
  );
  String _curingCementType = 'سمنت اعتيادي (OPC)';

  // Concrete Cover Reference (ACI 318M)
  String _coverExposure = 'معرض للطقس أو للتربة (Exposed to weather/earth)';
  String _coverElementType = 'أعمدة وكمرات (Columns & Beams)';
  String _coverBarSize = 'Ø16 mm أو أصغر (No. 16 & smaller)';

  // Checklists
  final Map<_ChecklistKind, List<String>> _checklistItems = const {
    _ChecklistKind.foundations: [
      'مطابقة أقطار وعدد حديد التسليح مع المخططات',
      'قياس أطوال التداخل والتثبيت والتأكد من تباعدها',
      'تثبيت الغطاء الخرساني والكراسي والبسكوت',
      'فحص نظافة القاعدة واستقرار القالب قبل الصب',
      'مطابقة أشاير الأعمدة والمناسيب والمحاور',
      'توثيق الفحص واعتماد الاستشاري قبل الصب',
    ],
    _ChecklistKind.slabs: [
      'مطابقة تسليح الجسور والسقوف والحديد الإضافي والكانات',
      'فحص مواقع الفتحات والتسليح الإضافي حولها',
      'تثبيت الغطاء الخرساني (Cover) والتباعد والرباط',
      'فحص القوالب والدعامات والجكات والمناسيب والاستقامة',
      'تثبيت تمديدات الخدمات دون قطع حديد التسليح الرئيسي',
      'تجهيز الهزاز وتفقد خطة الصب والتجهيزات والمعالجة بالماء',
      'اعتماد الاستلام قبل بدء صب الخرسانة',
    ],
    _ChecklistKind.masonry: [
      'فحص نوع الطابوق/البلوك وسلامته وترطيبه بالماء قبل البناء',
      'ضبط استقامة الجدار وشاقوليته وتربيع الزوايا (90 درجة) وسماكة المونة',
      'ربط الجدران بالأعمدة (أشاير/شبك ربط) وتثبيت العتبات الخرسانية فوق الفتحات',
      'شاقولية واستواء طبقة اللبخ والطرطشة ورش الماء للمعالجة',
      'فحص استواء واستقامة السيراميك والتعامد وتطابق الفواصل',
      'معالجة المباني واللبخ بالماء ورشها بانتظام لمدة لا تقل عن 3 أيام',
    ],
  };

  final Map<_ChecklistKind, Map<int, _CheckStatus>> _checklistStatuses = {
    for (final kind in _ChecklistKind.values) kind: <int, _CheckStatus>{},
  };
  final Map<_ChecklistKind, Set<int>> _checked = {
    for (final kind in _ChecklistKind.values) kind: <int>{},
  };

  final _siteName = TextEditingController(text: 'موقع المجمع السكني');
  final _siteDate = TextEditingController(
    text: DateTime.now().toString().split(' ')[0],
  );
  final _siteInspector = TextEditingController(text: '');

  // Quick Site Memo / RFI
  final _rfiProjectName = TextEditingController(text: 'مشروع بناية سكنية');
  String _rfiCategory = 'تعارض مخططات معمارية/إنشائية';
  final _rfiRecipient = TextEditingController(text: 'المهندس الاستشاري المشرف');
  final _rfiLocation = TextEditingController(text: 'سقف الطابق الأول - المحاور C-D');
  final _rfiDescription = TextEditingController(
    text: 'وجود تعارض بين موقع دكت التكييف المعماري والجسور الإنشائية الرابطة.',
  );
  final _rfiAction = TextEditingController(
    text: 'تعديل مسار الدكت أو إضافة فتحات تسليح وتفصيلة تقوية بالجسور.',
  );
  String _rfiPriority = 'عاجلة';

  @override
  void initState() {
    super.initState();
    if (widget.initialTabIndex case final index?) {
      _tab =
          _ToolkitTab.values[index.clamp(0, _ToolkitTab.values.length - 1).toInt()];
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
    'subOrigDiameter': _subOrigDiameter,
    'subOrigSpacing': _subOrigSpacing.text,
    'subNewDiameter': _subNewDiameter,
    'subElementType': _subElementType,
    'concreteVolume': _concreteVolume.text,
    'mixRatio': _mixRatio,
    'concreteWaste': _concreteWaste,
    'truckCapacity': _truckCapacity,
    'ambientTemp': _ambientTemp,
    'wallLength': _wallLength.text,
    'wallHeight': _wallHeight.text,
    'wallThickness': _wallThickness.text,
    'openings': _openings.text,
    'masonryType': _masonryType,
    'curingElement': _curingElement,
    'curingCastingDate': _curingCastingDateController.text,
    'curingCementType': _curingCementType,
    'coverExposure': _coverExposure,
    'coverElementType': _coverElementType,
    'coverBarSize': _coverBarSize,
    'siteName': _siteName.text,
    'siteDate': _siteDate.text,
    'siteInspector': _siteInspector.text,
    'rfiProjectName': _rfiProjectName.text,
    'rfiCategory': _rfiCategory,
    'rfiRecipient': _rfiRecipient.text,
    'rfiLocation': _rfiLocation.text,
    'rfiDescription': _rfiDescription.text,
    'rfiAction': _rfiAction.text,
    'rfiPriority': _rfiPriority,
  };

  Future<void> _applyWorkspace(Map<String, dynamic> data) async {
    final tabName = data['tab'];
    _ToolkitTab? selectedTab;
    if (tabName is String) {
      try {
        selectedTab = _ToolkitTab.values.byName(tabName);
      } catch (_) {}
    }
    final rawBars = data['bars'];
    List<_BbsItem>? newBars;
    if (rawBars is List && rawBars.isNotEmpty) {
      newBars = rawBars.map((value) {
        if (value is! Map<String, dynamic>) {
          throw const FormatException('Invalid bar schedule item.');
        }
        final diameter = int.tryParse(value['diameter']?.toString() ?? '');
        if (diameter == null || ![8, 10, 12, 16, 20, 25, 32].contains(diameter)) {
          throw const FormatException('Invalid bar diameter.');
        }
        return _BbsItem(
          element: value['element']?.toString() ?? '',
          diameter: diameter,
          length: value['length']?.toString() ?? '',
          count: value['count']?.toString() ?? '',
        );
      }).toList();
    }
    final lapFactor = int.tryParse(data['lapFactor']?.toString() ?? '');
    final hookFactor = int.tryParse(data['hookFactor']?.toString() ?? '');
    final waste = double.tryParse(data['concreteWaste']?.toString() ?? '');
    final mixRatio = data['mixRatio']?.toString();
    final masonryType = data['masonryType']?.toString();

    setState(() {
      if (newBars != null) {
        for (final item in _bars) {
          item.dispose();
        }
        _bars
          ..clear()
          ..addAll(newBars);
      }
      _tab = selectedTab ?? _ToolkitTab.bbs;
      _lapFactor = lapFactor ?? 40;
      _hookFactor = hookFactor ?? 12;

      _subOrigDiameter = int.tryParse(data['subOrigDiameter']?.toString() ?? '') ?? 16;
      _subOrigSpacing.text = data['subOrigSpacing']?.toString() ?? '150';
      _subNewDiameter = int.tryParse(data['subNewDiameter']?.toString() ?? '') ?? 12;
      _subElementType = data['subElementType']?.toString() ?? 'سقف / بلاطة (Slab)';

      _concreteVolume.text = data['concreteVolume']?.toString() ?? '10';
      _mixRatio = mixRatio ?? '1:2:4';
      _concreteWaste = waste ?? 5;
      _truckCapacity = int.tryParse(data['truckCapacity']?.toString() ?? '') ?? 8;
      _ambientTemp = double.tryParse(data['ambientTemp']?.toString() ?? '') ?? 35;

      _wallLength.text = data['wallLength']?.toString() ?? '10';
      _wallHeight.text = data['wallHeight']?.toString() ?? '3';
      _wallThickness.text = data['wallThickness']?.toString() ?? '0.24';
      _openings.text = data['openings']?.toString() ?? '2';
      _masonryType = masonryType ?? 'طابوق عراقي';

      _curingElement = data['curingElement']?.toString() ?? 'أعمدة (Columns - جوانب رأسيّة)';
      _curingCastingDateController.text =
          data['curingCastingDate']?.toString() ?? DateTime.now().toString().split(' ')[0];
      _curingCementType = data['curingCementType']?.toString() ?? 'سمنت اعتيادي (OPC)';

      _coverExposure =
          data['coverExposure']?.toString() ?? 'معرض للطقس أو للتربة (Exposed to weather/earth)';
      _coverElementType =
          data['coverElementType']?.toString() ?? 'أعمدة وكمرات (Columns & Beams)';
      _coverBarSize =
          data['coverBarSize']?.toString() ?? 'Ø16 mm أو أصغر (No. 16 & smaller)';

      _siteName.text = data['siteName']?.toString() ?? 'موقع المجمع السكني';
      _siteDate.text = data['siteDate']?.toString() ?? DateTime.now().toString().split(' ')[0];
      _siteInspector.text = data['siteInspector']?.toString() ?? '';

      _rfiProjectName.text = data['rfiProjectName']?.toString() ?? 'مشروع بناية سكنية';
      _rfiCategory = data['rfiCategory']?.toString() ?? 'تعارض مخططات معمارية/إنشائية';
      _rfiRecipient.text = data['rfiRecipient']?.toString() ?? 'المهندس الاستشاري المشرف';
      _rfiLocation.text = data['rfiLocation']?.toString() ?? 'سقف الطابق الأول - المحاور C-D';
      _rfiDescription.text = data['rfiDescription']?.toString() ?? '';
      _rfiAction.text = data['rfiAction']?.toString() ?? '';
      _rfiPriority = data['rfiPriority']?.toString() ?? 'عاجلة';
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
      _ToolkitTab.rebarSub => (
        isArabic ? 'حاسبة بديل أقطار التسليح' : 'Rebar Substitution Calc',
        [
          'Original Rebar: Ø$_subOrigDiameter @ ${_subOrigSpacing.text} mm',
          'Alternative Rebar: Ø$_subNewDiameter mm',
          'Element Type: $_subElementType',
        ],
        [
          'Equivalent spacing formula: S2 = S1 × (d2 / d1)²',
          'Calculate As1 = (π/4 × d1²) / S1; As2 = (π/4 × d2²) / S2',
        ],
        [
          if (_rebarSubCalc case final sub?) ...[
            'Original As: ${sub.origAs.toStringAsFixed(0)} mm²/m',
            'Equivalent Spacing (Exact): ${sub.exactSpacing.toStringAsFixed(1)} mm',
            'Recommended Spacing: ${sub.practicalSpacing.toInt()} mm',
            'New Provided As: ${sub.newAs.toStringAsFixed(0)} mm²/m',
            'Area Change: +${sub.deltaAreaPercent.toStringAsFixed(1)}%',
          ] else
            'Invalid inputs for substitution calculation.',
        ],
      ),
      _ToolkitTab.concrete => (
        isArabic ? 'تقدير مواد وخطط صب الخرسانة' : 'Concrete Quantity & Pour Plan',
        [
          'Concrete volume: ${_concreteVolume.text} m3',
          'Mix ratio: $_mixRatio',
          'Waste allowance: ${_concreteWaste.toStringAsFixed(0)}%',
          'Mixer truck capacity: $_truckCapacity m3',
          'Ambient temperature: ${_ambientTemp.toStringAsFixed(0)} °C',
        ],
        [
          'Dry volume = wet volume × 1.54 × (1 + waste)',
          'Mixer trucks = ceil(Volume / Truck capacity)',
          'Hot weather guidelines based on ACI 305R',
        ],
        [
          for (final entry in concrete.entries)
            '${entry.key}: ${entry.value.toStringAsFixed(2)}',
          'Total Transit Mixers needed: ${_transitMixers.totalTrucks} trucks',
          'Full trucks: ${_transitMixers.fullTrucks} ($_truckCapacity m3 each)',
          'Last partial truck: ${_transitMixers.lastTruckVolume.toStringAsFixed(2)} m3',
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
      _ToolkitTab.curingFormwork => (
        isArabic ? 'مواعيد فك القوالب والمعالجة الخرسانية' : 'Curing & Formwork Schedule',
        [
          'Element Type: $_curingElement',
          'Casting Date: ${_curingCastingDateController.text}',
          'Cement Type: $_curingCementType',
        ],
        [
          'Formwork stripping rules per ACI 347 and Standard Specifications',
          'Curing checkpoints at 7, 14, 28 days post-casting',
        ],
        [
          if (_curingFormworkCalc case final calc?) ...[
            'Stripping Duration: ${calc.strippingDays} days',
            'Estimated Formwork Removal Date: ${calc.formattedRemovalDate}',
            '7-Day Curing Checkpoint: ${calc.formatted7DayDate}',
            '14-Day Curing Checkpoint: ${calc.formatted14DayDate}',
            '28-Day Target Strength Date: ${calc.formatted28DayDate}',
            'Notes: ${calc.strippingNotes}',
          ] else
            'Invalid casting date input.',
        ],
      ),
      _ToolkitTab.concreteCover => (
        isArabic ? 'مرجع الغطاء الخرساني (Concrete Cover ACI 318M)' : 'Concrete Cover (ACI 318M)',
        [
          'Exposure Condition: $_coverExposure',
          'Structural Element: $_coverElementType',
          'Bar Size Range: $_coverBarSize',
        ],
        [
          'Clear cover specifications per ACI 318M Table 20.5.1.3.1',
          'Ensures durability, fire protection, and rebar corrosion prevention',
        ],
        [
          'Minimum Concrete Cover: ${_concreteCoverCalc.coverMm} mm (${_concreteCoverCalc.coverCm} cm)',
          'ACI Standard Clause: ${_concreteCoverCalc.aciClause}',
          'Summary: ${_concreteCoverCalc.summary}',
          'Recommendations: ${_concreteCoverCalc.recommendations}',
        ],
      ),
      _ToolkitTab.checklists => (
        isArabic ? 'قوائم تدقيق الاستلام الموقعي' : 'Site Inspection Checklist',
        [
          'Site Name: ${_siteName.text}',
          'Date: ${_siteDate.text}',
          'Checklist Category: ${_checklistName(_selectedChecklist)}',
        ],
        ['Mark each item status during field inspection.'],
        [
          'Accepted: ${_countStatus(_selectedChecklist, _CheckStatus.accepted)}',
          'Rejected: ${_countStatus(_selectedChecklist, _CheckStatus.rejected)}',
          'N/A: ${_countStatus(_selectedChecklist, _CheckStatus.notApplicable)}',
          'Total items: ${_checklistItems[_selectedChecklist]!.length}',
        ],
      ),
      _ToolkitTab.rfi => (
        isArabic ? 'مذكرة موقعية / طلب استفسار فني RFI' : 'Site Memo / RFI',
        [
          'Project: ${_rfiProjectName.text}',
          'Category: $_rfiCategory',
          'Recipient: ${_rfiRecipient.text}',
          'Location: ${_rfiLocation.text}',
          'Priority: $_rfiPriority',
        ],
        ['Formal engineering query generated offline.'],
        [
          'Description: ${_rfiDescription.text}',
          'Requested Action: ${_rfiAction.text}',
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
      _subOrigSpacing,
      _concreteVolume,
      _wallLength,
      _wallHeight,
      _wallThickness,
      _openings,
      _curingCastingDateController,
      _siteName,
      _siteDate,
      _siteInspector,
      _rfiProjectName,
      _rfiRecipient,
      _rfiLocation,
      _rfiDescription,
      _rfiAction,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  // --- BBS Logic ---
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

  // --- Rebar Substitution Logic ---
  _RebarSubResult? get _rebarSubCalc {
    final origSpacing = _number(_subOrigSpacing);
    if (origSpacing == null || origSpacing <= 0) return null;
    final d1 = _subOrigDiameter.toDouble();
    final d2 = _subNewDiameter.toDouble();
    final origBarArea = math.pi / 4 * d1 * d1;
    final newBarArea = math.pi / 4 * d2 * d2;

    final origAs = origBarArea * (1000 / origSpacing);
    final exactSpacing = origSpacing * (d2 * d2) / (d1 * d1);
    final practicalSpacing = math.max(
      50.0,
      (exactSpacing / 10).floorToDouble() * 10,
    );
    final newAs = newBarArea * (1000 / practicalSpacing);
    final deltaAreaPercent = ((newAs - origAs) / origAs) * 100;

    return _RebarSubResult(
      origAs: origAs,
      exactSpacing: exactSpacing,
      practicalSpacing: practicalSpacing,
      newAs: newAs,
      deltaAreaPercent: deltaAreaPercent,
    );
  }

  // --- Concrete & Transit Mixer Logic ---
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

  ({
    double totalVolumeWithWaste,
    int fullTrucks,
    double lastTruckVolume,
    int totalTrucks,
  }) get _transitMixers {
    final v = _number(_concreteVolume) ?? 0.0;
    if (v <= 0) {
      return (
        totalVolumeWithWaste: 0,
        fullTrucks: 0,
        lastTruckVolume: 0,
        totalTrucks: 0,
      );
    }
    final totalVol = v * (1 + _concreteWaste / 100);
    final cap = math.max(1, _truckCapacity);
    final full = (totalVol / cap).floor();
    final rem = totalVol - (full * cap);
    final totalTrucks = (totalVol / cap).ceil();
    return (
      totalVolumeWithWaste: totalVol,
      fullTrucks: full,
      lastTruckVolume: rem,
      totalTrucks: totalTrucks,
    );
  }

  // --- Masonry Logic ---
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

  // --- Curing & Formwork Removal Logic ---
  _CuringFormworkResult? get _curingFormworkCalc {
    final castingDateStr = _curingCastingDateController.text.trim();
    final castingDate = DateTime.tryParse(castingDateStr);
    if (castingDate == null) return null;

    final isRhpc =
        _curingCementType.contains('سريع التصلد') ||
        _curingCementType.contains('RHPC');
    final isSrc =
        _curingCementType.contains('مقاوم للكبريتات') ||
        _curingCementType.contains('SRC');

    int days = 2;
    String notes = 'فك الجوانب الرأسية مسموح بشرط عدم التحميل ورعاية الخرسانة.';

    if (_curingElement.contains('أعمدة') || _curingElement.contains('جوانب')) {
      days = isRhpc ? 1 : (isSrc ? 3 : 2);
      notes = 'يجوز فك القوالب الرأسية بشرط ثبات الخرسانة وعدم تسليط أحمال خارجية.';
    } else if (_curingElement.contains('بلاطات - مجالات حتى 6م') ||
        _curingElement.contains('Slabs <= 6m')) {
      days = isRhpc ? 4 : (isSrc ? 10 : 7);
      notes = 'يُراعى عدم تحميل السقف بأوزان زائدة وإبقاء ركائز إعادة التدعيم (Re-shoring) عند الحاجة.';
    } else if (_curingElement.contains('بلاطات - مجالات أكبر من 6م') ||
        _curingElement.contains('Slabs > 6m')) {
      days = isRhpc ? 8 : (isSrc ? 18 : 14);
      notes = 'فك القوالب يتم تدريجياً من منتصف الفضاء إلى الأطراف مع توفير دعامات أمان متزامنة.';
    } else if (_curingElement.contains('جسور - مجالات حتى 6م') ||
        _curingElement.contains('Beams <= 6m')) {
      days = isRhpc ? 7 : (isSrc ? 18 : 14);
      notes = 'يلزم فحص مقاومة المكعبات الحقلية والتأكد من وصولها للمقاومة الكافية قبل إزالة الجكات الرئيسية.';
    } else if (_curingElement.contains('جسور - مجالات أكبر من 6م') ||
        _curingElement.contains('Beams > 6m')) {
      days = isRhpc ? 12 : (isSrc ? 28 : 21);
      notes = 'الفضاءات الكبيرة تتطلب فحص المكعبات وبلوغ 85%+ من المقاومة التصميمية المحددة f\'c.';
    }

    final removalDate = castingDate.add(Duration(days: days));
    final d7 = castingDate.add(const Duration(days: 7));
    final d14 = castingDate.add(const Duration(days: 14));
    final d28 = castingDate.add(const Duration(days: 28));

    String fmt(DateTime d) => d.toString().split(' ')[0];

    return _CuringFormworkResult(
      strippingDays: days,
      formattedRemovalDate: fmt(removalDate),
      formatted7DayDate: fmt(d7),
      formatted14DayDate: fmt(d14),
      formatted28DayDate: fmt(d28),
      strippingNotes: notes,
    );
  }

  // --- Concrete Cover Reference Logic ---
  _ConcreteCoverResult get _concreteCoverCalc {
    final exp = _coverExposure;
    final el = _coverElementType;
    final size = _coverBarSize;

    int coverMm = 40;
    String clause = 'ACI 318M Table 20.5.1.3.1';
    String summary = '';
    String rec = '';

    if (exp.contains('مصبوبة مباشرة على التربة') ||
        exp.contains('Cast against earth') ||
        el.contains('أسس')) {
      coverMm = 75;
      clause = 'ACI 318M - Table 20.5.1.3.1 (Cast against and permanently in contact with earth)';
      summary = 'الخرسانة المصبوبة مباشرة على التربة الملامسة دائماً (القواعد والأسس).';
      rec = 'استخدم بسكوت خرساني صلب سمك 75mm (7.5 cm) يثبت جيداً تحت شبكة التسليح.';
    } else if (exp.contains('معرض للطقس') || exp.contains('Exposed')) {
      if (size.contains('أكبر من')) {
        coverMm = 50;
      } else {
        coverMm = 40;
      }
      clause = 'ACI 318M - Table 20.5.1.3.1 (Exposed to earth or weather)';
      summary = 'عنصر خرساني ملامس للطقس أو التربة بعد الفك والردم.';
      rec = 'توفير غطاء خرساني بحسب قطر حديد التسليح لمنع حدوث التآكل وفقدان الالتصاق.';
    } else {
      if (el.contains('بلاطات') || el.contains('جدران')) {
        coverMm = size.contains('أكبر من') ? 40 : 20;
      } else {
        coverMm = 40;
      }
      clause = 'ACI 318M - Table 20.5.1.3.1 (Not exposed to weather or in contact with ground)';
      summary = 'عنصر خرساني داخلي غير معرض للمياه الجوفية أو العوامل الجوية.';
      rec = 'تثبيت البسكوت الداخلي بمعدل لا يقل عن 4 قطع لكل متر مربع لحماية التسليح.';
    }

    return _ConcreteCoverResult(
      coverMm: coverMm,
      coverCm: coverMm / 10.0,
      aciClause: clause,
      summary: summary,
      recommendations: rec,
    );
  }

  // --- Checklist Helpers ---
  _ChecklistKind _selectedChecklist = _ChecklistKind.foundations;

  int _countStatus(_ChecklistKind kind, _CheckStatus status) {
    final map = _checklistStatuses[kind]!;
    return map.values.where((s) => s == status).length;
  }

  void _setStatus(_ChecklistKind kind, int index, _CheckStatus status) {
    setState(() {
      if (status == _CheckStatus.none) {
        _checklistStatuses[kind]?.remove(index);
        _checked[kind]?.remove(index);
      } else {
        _checklistStatuses[kind]?[index] = status;
        if (status == _CheckStatus.accepted) {
          _checked[kind]?.add(index);
        } else {
          _checked[kind]?.remove(index);
        }
      }
    });
  }

  Future<void> _copyChecklistSummary() async {
    final kind = _selectedChecklist;
    final items = _checklistItems[kind]!;
    final map = _checklistStatuses[kind]!;

    final acceptedList = <String>[];
    final rejectedList = <String>[];
    final naList = <String>[];

    for (var i = 0; i < items.length; i++) {
      final st = map[i] ?? _CheckStatus.none;
      if (st == _CheckStatus.accepted) {
        acceptedList.add(items[i]);
      } else if (st == _CheckStatus.rejected) {
        rejectedList.add(items[i]);
      } else if (st == _CheckStatus.notApplicable) {
        naList.add(items[i]);
      }
    }

    final applicableTotal = items.length - naList.length;
    final progress = applicableTotal > 0
        ? ((acceptedList.length / applicableTotal) * 100).round()
        : 100;

    final site = _siteName.text.trim().isEmpty ? 'الموقع العام' : _siteName.text.trim();
    final date = _siteDate.text.trim().isEmpty ? 'اليوم' : _siteDate.text.trim();
    final inspector = _siteInspector.text.trim();

    final sb = StringBuffer();
    sb.writeln('📋 *تقرير فحص الاستلام الموقعي - منصة BEAM*');
    sb.writeln('🏗 *الموقع / المشروع:* $site');
    sb.writeln('📅 *التاريخ:* $date');
    if (inspector.isNotEmpty) {
      sb.writeln('👷 *المهندس الفاحص:* $inspector');
    }
    sb.writeln('📍 *فئة الفحص:* ${_checklistName(kind)}');
    sb.writeln('-----------------------------------');
    sb.writeln('📊 *نسبة الجاهزية والإنجاز:* $progress%');
    sb.writeln('✅ مقبول: ${acceptedList.length}  |  ❌ مرفوض: ${rejectedList.length}  |  ⚪ لا ينطبق: ${naList.length}');
    sb.writeln('');

    if (rejectedList.isNotEmpty) {
      sb.writeln('❌ *البنود المرفوضة (تتطلب تصحيحاً فورياً قبل الصب/المرحلة التالية):*');
      for (final item in rejectedList) {
        sb.writeln('• $item');
      }
      sb.writeln('');
    } else {
      sb.writeln('✅ *لا توجد بنود مرفوضة - العمل مقبول ومطابق للمواصفات.*');
      sb.writeln('');
    }

    if (acceptedList.isNotEmpty) {
      sb.writeln('✅ *البنود المقبولة:*');
      for (final item in acceptedList) {
        sb.writeln('• $item');
      }
      sb.writeln('');
    }

    sb.writeln('-----------------------------------');
    sb.writeln('📲 تم إنشاء التقرير بواسطة منصة BEAM الهندسية (beam-iq.pages.dev)');

    await Clipboard.setData(ClipboardData(text: sb.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم نسخ ملخص التقرير الموقعي للواتساب'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // --- RFI Generator Helper ---
  Future<void> _copyRfiText() async {
    final proj = _rfiProjectName.text.trim().isEmpty
        ? 'مشروع موقعي'
        : _rfiProjectName.text.trim();
    final cat = _rfiCategory;
    final rec = _rfiRecipient.text.trim().isEmpty
        ? 'الاستشاري'
        : _rfiRecipient.text.trim();
    final loc = _rfiLocation.text.trim().isEmpty
        ? 'الموقع العام'
        : _rfiLocation.text.trim();
    final desc = _rfiDescription.text.trim();
    final action = _rfiAction.text.trim();
    final priority = _rfiPriority;
    final date = DateTime.now().toString().split(' ')[0];

    final sb = StringBuffer();
    sb.writeln('🏛 *مذكرة موقعية / طلب استفسار فني (RFI) - منصة BEAM*');
    sb.writeln('--------------------------------------------------');
    sb.writeln('📌 *المشروع:* $proj');
    sb.writeln('📂 *نوع المذكرة:* $cat');
    sb.writeln('🚨 *الأهمية:* $priority');
    sb.writeln('📅 *التاريخ:* $date');
    sb.writeln('👤 *الموجه إليها:* $rec');
    sb.writeln('📍 *الموقع بالمنشأ:* $loc');
    sb.writeln('');
    sb.writeln('📝 *وصف الملاحظة / الاستفسار:*');
    sb.writeln(desc.isEmpty ? 'لا يوجد وصف مضاف.' : desc);
    sb.writeln('');
    sb.writeln('💡 *الإجراء المطلوب / الحل المقترح:*');
    sb.writeln(action.isEmpty ? 'مطلوب مراجعة الاستشاري وإعطاء التوجيه.' : action);
    sb.writeln('');
    sb.writeln('--------------------------------------------------');
    sb.writeln('⚠️ يرجى التكرم بالمراجعة والإجابة بالاعتماد أو التوجيه اللازم.');
    sb.writeln('📲 منصة BEAM الهندسية (beam-iq.pages.dev)');

    await Clipboard.setData(ClipboardData(text: sb.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم نسخ نص المذكرة الفنية للواتساب/الإيميل'),
          duration: Duration(seconds: 2),
        ),
      );
    }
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
        'أدوات التسليح والبدائل والكميات والاستلام الموقعي والمذكرات الفنية.',
        'Tools for reinforcement, substitutions, quantities, inspections & site RFIs.',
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
          const SizedBox(height: 8),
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
                      _ToolkitTab.rebarSub => (
                        'بديل أقطار التسليح',
                        'Rebar Substitution',
                      ),
                      _ToolkitTab.concrete => (
                        'مواد وطلب الخرسانة',
                        'Concrete Pour & Mix',
                      ),
                      _ToolkitTab.masonry => (
                        'الطابوق والبلوك',
                        'Brick & Block',
                      ),
                      _ToolkitTab.curingFormwork => (
                        'فك القوالب والمعالجة',
                        'Formwork & Curing',
                      ),
                      _ToolkitTab.concreteCover => (
                        'الغطاء الخرساني',
                        'Concrete Cover',
                      ),
                      _ToolkitTab.checklists => ('قوائم التدقيق', 'Checklists'),
                      _ToolkitTab.rfi => ('مذكرة RFI', 'Site RFI Memo'),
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
                _ToolkitTab.rebarSub => _rebarSubCard(),
                _ToolkitTab.concrete => _concreteCard(concrete),
                _ToolkitTab.masonry => _masonryCard(masonry),
                _ToolkitTab.curingFormwork => _curingFormworkCard(),
                _ToolkitTab.concreteCover => _concreteCoverCard(),
                _ToolkitTab.checklists => _checklistCard(),
                _ToolkitTab.rfi => _rfiCard(),
              },
            ),
          ),
        ],
      ),
    );
  }

  static String _tabName(_ToolkitTab tab) => switch (tab) {
    _ToolkitTab.bbs => 'تفريد حديد التسليح BBS',
    _ToolkitTab.rebarSub => 'بديل أقطار التسليح',
    _ToolkitTab.concrete => 'مواد الخرسانة',
    _ToolkitTab.masonry => 'الطابوق والبلوك',
    _ToolkitTab.curingFormwork => 'فك القوالب والمعالجة',
    _ToolkitTab.concreteCover => 'الغطاء الخرساني',
    _ToolkitTab.checklists => 'قوائم التدقيق',
    _ToolkitTab.rfi => 'مذكرة موقعية RFI',
  };

  // --- TAB 1: BBS ---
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
            physics: const ClampingScrollPhysics(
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

  // --- TAB 2: REBAR SUBSTITUTION CALCULATOR ---
  Widget _rebarSubCard() {
    final sub = _rebarSubCalc;
    final isMinSpacingWarning = sub != null && sub.practicalSpacing < 75;
    final isMaxSpacingWarning = sub != null && sub.practicalSpacing > 250;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'حاسبة بديل أقطار التسليح M-Rebar Substitution',
            subtitle:
                'مكافأة مساحة حديد التسليح (As / m) وحساب المسافة البديلة (@ Spacing)',
            icon: Icons.sync_alt_rounded,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 160,
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _subOrigDiameter,
                  decoration: const InputDecoration(
                    labelText: 'القطر الأصلي بالمخطط',
                  ),
                  items: const [8, 10, 12, 16, 20, 25, 32]
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text('Ø$d mm'),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _subOrigDiameter = v);
                  },
                ),
              ),
              _field(
                _subOrigSpacing,
                'المسافة الأصلية @',
                'mm',
                'sub-orig-spacing',
              ),
              SizedBox(
                width: 160,
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _subNewDiameter,
                  decoration: const InputDecoration(
                    labelText: 'القطر البديل المتوفر',
                  ),
                  items: const [8, 10, 12, 16, 20, 25, 32]
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text('Ø$d mm'),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _subNewDiameter = v);
                  },
                ),
              ),
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _subElementType,
                  decoration: const InputDecoration(labelText: 'نوع العنصر الإنشائي'),
                  items: const [
                    DropdownMenuItem(
                      value: 'سقف / بلاطة (Slab)',
                      child: Text('سقف / بلاطة (Slab)'),
                    ),
                    DropdownMenuItem(
                      value: 'جدار خرساني (Wall)',
                      child: Text('جدار خرساني (Wall)'),
                    ),
                    DropdownMenuItem(
                      value: 'أساس منفصل / حصيرة (Footing)',
                      child: Text('أساس (Footing/Raft)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _subElementType = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (sub == null)
            Text(
              'أدخل تباعداً صحيحاً موجباً للحصول على النتيجة.',
              style: TextStyle(color: LabColors.red),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LabColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LabColors.teal.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: LabColors.teal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'التنفيذ البديل الموصى به:  Ø$_subNewDiameter mm @ ${sub.practicalSpacing.toInt()} mm c/c',
                          style: TextStyle(
                            color: LabColors.teal,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'الحساب الدقيق للمسافة: ${sub.exactSpacing.toStringAsFixed(1)} mm  (تم التقريب للأدنى للحفاظ على كمية الحديد المطلوب As/m)',
                    style: TextStyle(color: LabColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _metric(
                  'مساحة الحديد الأصلية As',
                  sub.origAs,
                  'mm²/m',
                ),
                _metric(
                  'مساحة الحديد الجديدة As',
                  sub.newAs,
                  'mm²/m',
                ),
                _metric(
                  'فرق مساحة الحديد الإضافية',
                  sub.deltaAreaPercent,
                  '%',
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Code & Limits Alert Box
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: isMinSpacingWarning || isMaxSpacingWarning
                    ? (isMinSpacingWarning
                        ? LabColors.red.withValues(alpha: 0.08)
                        : LabColors.amber.withValues(alpha: 0.08))
                    : LabColors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isMinSpacingWarning || isMaxSpacingWarning
                      ? (isMinSpacingWarning ? LabColors.red : LabColors.amber)
                      : LabColors.teal,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isMinSpacingWarning
                            ? Icons.error_outline_rounded
                            : (isMaxSpacingWarning
                                ? Icons.warning_amber_rounded
                                : Icons.verified_rounded),
                        color: isMinSpacingWarning
                            ? LabColors.red
                            : (isMaxSpacingWarning
                                ? LabColors.amber
                                : LabColors.teal),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ملاحظة الحدود والكود القياسي ACI 318M:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: isMinSpacingWarning
                              ? LabColors.red
                              : (isMaxSpacingWarning
                                  ? LabColors.amber
                                  : LabColors.teal),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isMinSpacingWarning
                        ? '⚠️ التباعد البديل صغير جداً (${sub.practicalSpacing.toInt()} mm). ينطوي ذلك على خطر تعشيش الخرسانة وصعوبة التكثيف بالهزاز! يُنصح باستخدام قطر أكبر بدلاً من زيادة كثافة الأسياخ.'
                        : (isMaxSpacingWarning
                            ? '⚠️ التباعد البديل كبير (${sub.practicalSpacing.toInt()} mm). قد يتجاوز حد التباعد الأقصى لضبط الشقوق السطحية (250 - 300 mm) وفق كود ACI 318M. يرجى تقليل التباعد أو اعتماد قطر أصغر.'
                            : '✅ التباعد البديل (${sub.practicalSpacing.toInt()} mm) ضمن الحدود التشغيلية المعتادة لعمليات صب وتكثيف الخرسانة.'),
                    style: const TextStyle(fontSize: 11, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '⚠️ تنبيه مهني: هذه الحاسبة مخصصة للم مساعدة الميدانية السريعة. يجب دائماً إعلام المهندس الاستشاري المصمم واخذ موافقته قبل التغيير، مع التأكد من طول التراكب (Lap length) المناسب للقطر الجديد.',
              style: TextStyle(color: LabColors.amber, fontSize: 10, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  // --- TAB 3: CONCRETE POUR & MIXER PLANNER ---
  Widget _concreteCard(Map<String, double> quantities) {
    final mixers = _transitMixers;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'حاسبة مواد الخرسانة ومخطط طلبية الصب',
            subtitle:
                'حجم الخرسانة + تقدير أكياس السمنت وسيارات الخباطات وإرشادات الأجواء الحارة',
            icon: Icons.view_in_ar_rounded,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _field(
                _concreteVolume,
                'حجم الخرسانة الصافي',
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
              SizedBox(
                width: 175,
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _truckCapacity,
                  decoration: const InputDecoration(labelText: 'سعة الخباطة (Mixer)'),
                  items: const [6, 7, 8, 9, 10, 12]
                      .map(
                        (cap) => DropdownMenuItem(
                          value: cap,
                          child: Text('$cap m³ / سيارة'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _truckCapacity = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(child: Text('نسبة الهدر الإضافي')),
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
            _metric('وزن السمنت الإجمالي', quantities['cement']!, 'kg'),
            _metric('الرمل', quantities['sand']!, 'm³'),
            _metric('الحصى', quantities['gravel']!, 'm³'),
            _metric('حجم الخرسانة الكلي مع الهدر', quantities['dryVolume']!, 'm³'),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            // Transit Mixer Section
            const LabSectionTitle(
              title: 'مخطط طلبية سيارات الخباطات (Transit Mixers)',
              subtitle: 'تقدير عدد السيارات وحجم الدفعة الأخيرة',
              icon: Icons.local_shipping_rounded,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _metric(
                  'الحجم الموقعي المطلوبة طلبه',
                  mixers.totalVolumeWithWaste,
                  'm³',
                ),
                _metric(
                  'السيارات الكاملة (حمولة $_truckCapacity m³)',
                  mixers.fullTrucks.toDouble(),
                  'سيارة',
                ),
                _metric(
                  'حجم الخباطة الأخيرة الجزئية',
                  mixers.lastTruckVolume,
                  'm³',
                ),
                _metric(
                  'إجمالي السيارات المطلوبة للطلب',
                  mixers.totalTrucks.toDouble(),
                  'سيارة',
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            // Hot Weather Pouring Section
            const LabSectionTitle(
              title: 'إرشادات الصب في الأجواء الحارة (Hot Weather Concreting)',
              subtitle: 'توصيات الكود ACI 305R والتطبيقات الميدانية بالعراق',
              icon: Icons.thermostat_rounded,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(child: Text('درجة حرارة الجو المتوقعة (°C)')),
                Expanded(
                  flex: 3,
                  child: Slider(
                    value: _ambientTemp,
                    min: 20,
                    max: 50,
                    divisions: 30,
                    label: '${_ambientTemp.toStringAsFixed(0)} °C',
                    onChanged: (v) => setState(() => _ambientTemp = v),
                  ),
                ),
                Text('${_ambientTemp.toStringAsFixed(0)} °C'),
              ],
            ),
            const SizedBox(height: 8),
            _hotWeatherGuidanceCard(_ambientTemp),
          ],
        ],
      ),
    );
  }

  Widget _hotWeatherGuidanceCard(double temp) {
    final statusColor = temp < 30
        ? LabColors.teal
        : (temp < 38 ? LabColors.amber : LabColors.red);
    final statusTitle = temp < 30
        ? 'ظروف صب اعتيادية وملائمة'
        : (temp < 38 ? 'أجواء حارة - يلزم أخذ الاحتياطات' : 'أجواء حارة شديدة - تحذير وتوصيات خاصة');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                temp < 30
                    ? Icons.sentiment_satisfied_alt_rounded
                    : (temp < 38
                        ? Icons.warning_amber_rounded
                        : Icons.dangerous_rounded),
                color: statusColor,
              ),
              const SizedBox(width: 8),
              Text(
                '$statusTitle ($temp °C)',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (temp < 30) ...[
            const Text('• يفضل الصب في الساعات الاعتيادية مع إمكانية استخدام المضافات القياسية.'),
            const Text('• ركّز على المعالجة بالماء فور التجمد الابتدائي لمنع الانكماش الجاف.'),
          ] else if (temp < 38) ...[
            const Text('• يُفضل جدولة الصب في الصباح الباكر أو بعد 4 عصراً لتفادي حرارة الظهيرة.'),
            const Text('• رش الحديد والقوالب بالماء البارد قبل الصب مباشرة لتقليل امتصاص الماء وحرارة القالب.'),
            const Text('• التغطية بالخيش الرطب والمعالجة المستمرة بالماء لمدة لا تقل عن 7 أيام.'),
          ] else ...[
            const Text('• ⚠️ يُمنع الصب أوقات ذروة الحرارة (11 صباحاً - 4 عصراً). يُوصى بالصّب الليلي.'),
            const Text('• استبدال جزء من ماء الخلط بالثلج المجروش وتبريد الركام بالرش للحفاظ على حرارة الخرسانة الطازجة دون 32°C.'),
            const Text('• تنظيم سرعة وصول الخباطات لتفريغ الخرسانة خلال أقل من 45-60 دقيقة من الخلط.'),
            const Text('• المعالجة الفورية بالماء وتغطية السطح بالنايلون الخفيف لمنع التبخر السريع للشمس والرياح.'),
          ],
        ],
      ),
    );
  }

  // --- TAB 4: MASONRY ---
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

  // --- TAB 5: SITE INSPECTION CHECKLISTS ---
  Widget _checklistCard() {
    final items = _checklistItems[_selectedChecklist]!;
    final map = _checklistStatuses[_selectedChecklist]!;

    final acceptedCount = _countStatus(_selectedChecklist, _CheckStatus.accepted);
    final rejectedCount = _countStatus(_selectedChecklist, _CheckStatus.rejected);
    final naCount = _countStatus(_selectedChecklist, _CheckStatus.notApplicable);

    final applicableTotal = items.length - naCount;
    final progress = applicableTotal > 0 ? (acceptedCount / applicableTotal) : 1.0;
    final progressPercent = (progress * 100).round();

    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'قوائم تدقيق الاستلام الموقعي التفاعلية',
            subtitle: 'استلام الأعمال والحدادة والبناء وتوليد ملخص التقرير للواتساب',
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
          // Site metadata inputs
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _field(_siteName, 'اسم الموقع / المشروع', '', 'site-info-name'),
              _field(_siteDate, 'التاريخ', '', 'site-info-date'),
              _field(_siteInspector, 'اسم المهندس الفاحص', '', 'site-info-inspector'),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: LabColors.border,
                      color: progressPercent == 100 ? LabColors.teal : LabColors.amber,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$progressPercent%',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    'مقبول: $acceptedCount  |  مرفوض: $rejectedCount  |  لا ينطبق: $naCount',
                    style: TextStyle(color: LabColors.muted, fontSize: 11),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    key: const ValueKey('checklist-reset'),
                    onPressed: map.isEmpty
                        ? null
                        : () => setState(() {
                              map.clear();
                              _checked[_selectedChecklist]?.clear();
                            }),
                    icon: const Icon(Icons.restart_alt_rounded, size: 16),
                    label: const Text('إعادة ضبط القائمة', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Item Tiles
              for (var index = 0; index < items.length; index++)
                _checklistTile(index, items[index], map[index] ?? _CheckStatus.none),
              const SizedBox(height: 12),
              // Copy report summary button
              OutlinedButton.icon(
                onPressed: _copyChecklistSummary,
                icon: const Icon(Icons.copy_rounded),
                label: const Text('نسخ ملخص تقرير الاستلام (نص جاهز للواتساب)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LabColors.teal,
                  side: BorderSide(color: LabColors.teal),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _checklistTile(int index, String title, _CheckStatus currentStatus) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: switch (currentStatus) {
          _CheckStatus.accepted => LabColors.teal.withValues(alpha: 0.06),
          _CheckStatus.rejected => LabColors.red.withValues(alpha: 0.06),
          _CheckStatus.notApplicable => LabColors.background,
          _CheckStatus.none => Colors.transparent,
        },
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: switch (currentStatus) {
            _CheckStatus.accepted => LabColors.teal.withValues(alpha: 0.3),
            _CheckStatus.rejected => LabColors.red.withValues(alpha: 0.3),
            _CheckStatus.notApplicable => LabColors.border,
            _CheckStatus.none => LabColors.border.withValues(alpha: 0.5),
          },
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Main Checkbox for backwards compatibility & quick toggle
              Checkbox(
                key: ValueKey('check-${_selectedChecklist.name}-$index'),
                value: currentStatus == _CheckStatus.accepted,
                activeColor: LabColors.teal,
                visualDensity: VisualDensity.compact,
                onChanged: (val) {
                  _setStatus(
                    _selectedChecklist,
                    index,
                    val == true ? _CheckStatus.accepted : _CheckStatus.none,
                  );
                },
              ),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: currentStatus != _CheckStatus.none
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
          // Status Chips (مقبول / مرفوض / لا ينطبق)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 40, bottom: 4),
            child: Wrap(
              spacing: 6,
              children: [
                _statusChoiceChip(
                  label: 'مقبول',
                  selected: currentStatus == _CheckStatus.accepted,
                  color: LabColors.teal,
                  onTap: () => _setStatus(
                    _selectedChecklist,
                    index,
                    currentStatus == _CheckStatus.accepted
                        ? _CheckStatus.none
                        : _CheckStatus.accepted,
                  ),
                ),
                _statusChoiceChip(
                  label: 'مرفوض',
                  selected: currentStatus == _CheckStatus.rejected,
                  color: LabColors.red,
                  onTap: () => _setStatus(
                    _selectedChecklist,
                    index,
                    currentStatus == _CheckStatus.rejected
                        ? _CheckStatus.none
                        : _CheckStatus.rejected,
                  ),
                ),
                _statusChoiceChip(
                  label: 'لا ينطبق',
                  selected: currentStatus == _CheckStatus.notApplicable,
                  color: LabColors.muted,
                  onTap: () => _setStatus(
                    _selectedChecklist,
                    index,
                    currentStatus == _CheckStatus.notApplicable
                        ? _CheckStatus.none
                        : _CheckStatus.notApplicable,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChoiceChip({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : LabColors.border.withValues(alpha: 0.6),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? color : LabColors.muted,
          ),
        ),
      ),
    );
  }

  static String _checklistName(_ChecklistKind kind) => switch (kind) {
    _ChecklistKind.foundations => 'الأسس والأعمدة',
    _ChecklistKind.slabs => 'السقوف والجسور قبل الصب',
    _ChecklistKind.masonry => 'البناء واللبخ والسيراميك',
  };

  // --- TAB 6: QUICK SITE MEMO / RFI ---
  Widget _rfiCard() {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'مولّد الملاحظة الموقعية وطلب الاستفسار الفني RFI',
            subtitle:
                'صياغة مذكرات رسمية للمشاكل الموقعية أو النقص المخططاتي وإرسالها فوراً',
            icon: Icons.note_alt_rounded,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _field(_rfiProjectName, 'اسم المشروع', '', 'rfi-project-name'),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _rfiCategory,
                  decoration: const InputDecoration(labelText: 'نوع المذكرة / الطلب'),
                  items: const [
                    'تعارض مخططات معمارية/إنشائية',
                    'نقص تفاصيل إنشائية / حديد تسليح',
                    'طلب اعتماد مادة / خلطة خرسانية',
                    'ملاحظة جودة / عيب تنفيذي بالموقع',
                    'طلب استفسار فني عام (RFI)',
                  ]
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _rfiCategory = v);
                  },
                ),
              ),
              _field(_rfiRecipient, 'الموجه إليها (الاستشاري/المصمم)', '', 'rfi-recipient'),
              _field(_rfiLocation, 'الموقع بالمنشأ (المحاور/الطابق)', '', 'rfi-location'),
              SizedBox(
                width: 140,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _rfiPriority,
                  decoration: const InputDecoration(labelText: 'درجة الأهمية'),
                  items: const ['عادية', 'عاجلة', 'طارئة']
                      .map(
                        (p) => DropdownMenuItem(value: p, child: Text(p)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _rfiPriority = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _rfiDescription,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'الوصف المختصر للمشكلة أو الاستفسار الموقعي',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _rfiAction,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'الإجراء المطلوب أو الحل المقترح من مهندس الموقع',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          // Live Preview Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LabColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: LabColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.remove_red_eye_rounded, size: 16, color: LabColors.muted),
                    const SizedBox(width: 6),
                    Text(
                      'معاينة النص الرسمي الصادر:',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: LabColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '🏛 مشروع: ${_rfiProjectName.text} | نوع المذكرة: $_rfiCategory | الأهمية: $_rfiPriority\n'
                  '📍 الموقع: ${_rfiLocation.text} | الموجه إليها: ${_rfiRecipient.text}\n'
                  '📝 الوصف: ${_rfiDescription.text}\n'
                  '💡 المطلـوب: ${_rfiAction.text}',
                  style: const TextStyle(fontSize: 11, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _copyRfiText,
            icon: const Icon(Icons.send_rounded),
            label: const Text('نسخ نص رسمي للواتساب / الإيميل'),
            style: OutlinedButton.styleFrom(
              foregroundColor: LabColors.teal,
              side: BorderSide(color: LabColors.teal),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB: CURING & FORMWORK REMOVAL CALCULATOR ---
  Widget _curingFormworkCard() {
    final calc = _curingFormworkCalc;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'حاسبة مواعيد فك القوالب والمعالجة الخرسانية',
            subtitle: 'فترات الفك الدنيا وفق ACI 347 ومواعيد المعالجة ورش الماء',
            icon: Icons.calendar_month_rounded,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 250,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _curingElement,
                  decoration: const InputDecoration(labelText: 'العنصر الإنشائي'),
                  items: const [
                    'أعمدة وجوانب راسية (Columns & Beam Sides)',
                    'بلاطات - مجالات حتى 6م (Slabs <= 6m)',
                    'بلاطات - مجالات أكبر من 6م (Slabs > 6m)',
                    'جسور - مجالات حتى 6م (Beams <= 6m)',
                    'جسور - مجالات أكبر من 6م (Beams > 6m)',
                  ]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _curingElement = v);
                  },
                ),
              ),
              _field(
                _curingCastingDateController,
                'تاريخ الصب (YYYY-MM-DD)',
                '',
                'curing-casting-date',
              ),
              SizedBox(
                width: 210,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _curingCementType,
                  decoration: const InputDecoration(labelText: 'نوع السمنت المستخدم'),
                  items: const [
                    'سمنت اعتيادي (OPC)',
                    'سمنت سريع التصلد (RHPC)',
                    'سمنت مقاوم للكبريتات (SRC)',
                  ]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _curingCementType = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (calc == null)
            Text(
              'يرجى إدخال تاريخ صب صحيح بصيغة (YYYY-MM-DD).',
              style: TextStyle(color: LabColors.red),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LabColors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LabColors.teal.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.event_available_rounded, color: LabColors.teal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'تاريخ فك القالب المتوقع: ${calc.formattedRemovalDate} (${calc.strippingDays} يوم من تاريخ الصب)',
                          style: TextStyle(
                            color: LabColors.teal,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    calc.strippingNotes,
                    style: TextStyle(color: LabColors.muted, fontSize: 11, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const LabSectionTitle(
              title: 'محطات ومعالم المعالجة بالماء (Curing Checkpoints)',
              subtitle: 'المواعيد الحرجة للرش المائي واختبار المكعبات',
              icon: Icons.water_drop_rounded,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _dateMetric('معالجة 7 أيام (70% مقاومة)', calc.formatted7DayDate),
                _dateMetric('معالجة 14 يوماً (85% مقاومة)', calc.formatted14DayDate),
                _dateMetric('هدف 28 يوماً (100% f\'c)', calc.formatted28DayDate),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // --- TAB: CONCRETE COVER REFERENCE (ACI 318M) ---
  Widget _concreteCoverCard() {
    final cover = _concreteCoverCalc;
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'دليل الغطاء الخرساني الأدنى (Concrete Cover - ACI 318M)',
            subtitle: 'الغطاء الخرساني الصافي حسب بيئة التعرض ونوع العنصر وقطر التسليح',
            icon: Icons.layers_rounded,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 250,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _coverExposure,
                  decoration: const InputDecoration(labelText: 'ظروف التعرض والبيئة'),
                  items: const [
                    'مصبوبة مباشرة على التربة ودائمة التماس (Cast against earth)',
                    'معرض للطقس أو للتربة (Exposed to weather/earth)',
                    'غير معرضة للطقس أو التربة - عناصر داخلية (Not exposed)',
                  ]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _coverExposure = v);
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _coverElementType,
                  decoration: const InputDecoration(labelText: 'نوع العنصر الإنشائي'),
                  items: const [
                    'أسس وقواعد (Foundations & Footings)',
                    'أعمدة وكمرات (Columns & Beams)',
                    'بلاطات وسقوف وجدران (Slabs, Joists & Walls)',
                  ]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _coverElementType = v);
                  },
                ),
              ),
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _coverBarSize,
                  decoration: const InputDecoration(labelText: 'حجم حديد التسليح'),
                  items: const [
                    'Ø16 mm أو أصغر (No. 16 & smaller)',
                    'أكبر من Ø16 mm (No. 19 to No. 57)',
                  ]
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _coverBarSize = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LabColors.teal.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: LabColors.teal.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.shield_rounded, color: LabColors.teal),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'الغطاء الخرساني الصافي المطلوب: ${cover.coverMm} mm  (${cover.coverCm.toStringAsFixed(1)} cm)',
                        style: TextStyle(
                          color: LabColors.teal,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'المواصفة المرجعية: ${cover.aciClause}',
                  style: TextStyle(color: LabColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: LabColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: LabColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '💡 ملخص الحالة والتوصيات:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text('• ${cover.summary}', style: const TextStyle(fontSize: 11, height: 1.4)),
                const SizedBox(height: 4),
                Text('• ${cover.recommendations}', style: const TextStyle(fontSize: 11, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateMetric(String label, String dateStr) => Container(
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
        Text(
          dateStr,
          style: TextStyle(
            color: LabColors.teal,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    String unit,
    String key,
  ) => SizedBox(
    width: 190,
    child: Directionality(
      textDirection: unit.isEmpty ? TextDirection.rtl : TextDirection.ltr,
      child: TextField(
        key: ValueKey(key),
        controller: controller,
        onChanged: (_) => setState(() {}),
        keyboardType: unit.isEmpty
            ? TextInputType.text
            : const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: unit.isEmpty
            ? null
            : [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit.isEmpty ? null : unit,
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

class _RebarSubResult {
  const _RebarSubResult({
    required this.origAs,
    required this.exactSpacing,
    required this.practicalSpacing,
    required this.newAs,
    required this.deltaAreaPercent,
  });

  final double origAs;
  final double exactSpacing;
  final double practicalSpacing;
  final double newAs;
  final double deltaAreaPercent;
}

class _CuringFormworkResult {
  const _CuringFormworkResult({
    required this.strippingDays,
    required this.formattedRemovalDate,
    required this.formatted7DayDate,
    required this.formatted14DayDate,
    required this.formatted28DayDate,
    required this.strippingNotes,
  });

  final int strippingDays;
  final String formattedRemovalDate;
  final String formatted7DayDate;
  final String formatted14DayDate;
  final String formatted28DayDate;
  final String strippingNotes;
}

class _ConcreteCoverResult {
  const _ConcreteCoverResult({
    required this.coverMm,
    required this.coverCm,
    required this.aciClause,
    required this.summary,
    required this.recommendations,
  });

  final int coverMm;
  final double coverCm;
  final String aciClause;
  final String summary;
  final String recommendations;
}
