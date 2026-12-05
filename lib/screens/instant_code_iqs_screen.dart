import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../utils/calculation_pdf.dart';
import '../utils/local_projects.dart';

enum CodeCategory { concrete, iqs, site }

class CodeReference {
  const CodeReference({
    required this.category,
    required this.titleAr,
    required this.titleEn,
    required this.reference,
    required this.detailAr,
    required this.detailEn,
  });

  final CodeCategory category;
  final String titleAr;
  final String titleEn;
  final String reference;
  final String detailAr;
  final String detailEn;
}

const instantCodeReferences = <CodeReference>[
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'الخرسانة المصبوبة مباشرة على التربة',
    titleEn: 'Concrete cast directly against soil',
    reference: 'ACI 318M-19 · Table 20.5.1.3.1',
    detailAr: 'غطاء خرساني صافٍ لا يقل عن 75 mm.',
    detailEn: 'Minimum clear cover is 75 mm.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'التعرض للطقس أو ملامسة التربة',
    titleEn: 'Weather or soil exposure',
    reference: 'ACI 318M-19 · Table 20.5.1.3.1',
    detailAr:
        'للقضبان #5 (16 mm) وما دون: 40 mm؛ للقضبان #6 (19 mm) إلى #18: 50 mm. تحقّق من فئة التعرض والتفاصيل.',
    detailEn:
        'For No. 5 (16 mm) and smaller bars: 40 mm; for No. 6 (19 mm) through No. 18: 50 mm. Confirm exposure and detailing.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'العتبات والأعمدة غير المعرضة للعوامل الجوية',
    titleEn: 'Beams and columns not exposed to weather or soil',
    reference: 'ACI 318M-19 · Table 20.5.1.3.1',
    detailAr: 'غطاء التسليح الرئيسي والكانات/الأطواق 40 mm.',
    detailEn:
        'Clear cover to primary reinforcement and ties/stirrups is 40 mm.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'البلاطات والجدران الداخلية',
    titleEn: 'Interior slabs and walls',
    reference: 'ACI 318M-19 · Table 20.5.1.3.1',
    detailAr: 'للقضبان #11 (36 mm) وما دون: غطاء صافٍ 20 mm.',
    detailEn: 'For No. 11 (36 mm) and smaller bars: 20 mm clear cover.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'تباعد كانات القص في العتبات',
    titleEn: 'Beam shear-stirrup spacing',
    reference: 'ACI 318M-19 · §9.7.6.2.2',
    detailAr:
        'عند تحقق شروط حد القص المطبقة: لا يتجاوز d/2 أو 600 mm، أيهما أصغر. توجد حدود أشد للحالات الأخرى.',
    detailEn:
        'When the applicable shear-limit conditions are met: not more than d/2 or 600 mm, whichever is smaller. More restrictive limits apply in other cases.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'أقصى تباعد أطواق العمود',
    titleEn: 'Maximum column-tie spacing',
    reference: 'ACI 318M-19 · §25.7.2.1',
    detailAr:
        'لا يتجاوز أصغر: 16 قطر السيخ الطولي، 48 قطر الطوق، أو أصغر بُعد للعمود.',
    detailEn:
        'Not greater than the least of 16 longitudinal-bar diameters, 48 tie diameters, or the column least dimension.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'نسبة التسليح الطولي للأعمدة',
    titleEn: 'Column longitudinal reinforcement ratio',
    reference: 'ACI 318M-19 · §10.6.1.1',
    detailAr:
        'للقضبان الطولية في الأعمدة: 0.01Ag إلى 0.08Ag؛ قيود التزاحم والتفاصيل قد تحكم عملياً.',
    detailEn:
        'Longitudinal column reinforcement: 0.01Ag to 0.08Ag; congestion and detailing limits may govern in practice.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'أقل تسليح انحناء للعتبات',
    titleEn: 'Minimum beam flexural reinforcement',
    reference: 'ACI 318M-19 · §9.6.1.2',
    detailAr:
        'للحالات التي تنطبق عليها الفقرة: As,min = الأكبر من (0.25√f′c/fy)bwd و(1.4/fy)bwd، بوحدات MPa وmm.',
    detailEn:
        'Where applicable: As,min is the greater of (0.25√f′c/fy)bwd and (1.4/fy)bwd, using MPa and mm.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'انكماش وحرارة البلاطات',
    titleEn: 'Slab shrinkage and temperature reinforcement',
    reference: 'ACI 318M-19 · Table 24.4.3.2',
    detailAr:
        'لحديد fy = 420 MPa تكون النسبة الشائعة 0.0018 من مساحة المقطع الإجمالية؛ راجع الجدول لنوع العنصر والدرجة.',
    detailEn:
        'For fy = 420 MPa, the commonly applicable ratio is 0.0018 of gross section area; check the table for member type and grade.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'طول التماسك لقضبان الشد',
    titleEn: 'Tension development length',
    reference: 'ACI 318M-19 · §25.4.2',
    detailAr:
        'يُحسب ld وفق معامل الغطاء والتباعد والحصر والطلاء والموضع والقطر؛ لا توجد قيمة واحدة صالحة لكل التفاصيل.',
    detailEn:
        'Calculate ld using cover, spacing, confinement, coating, position, and bar-size factors; one length does not suit every detail.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'وصلات الشد صنف A وB',
    titleEn: 'Class A and B tension lap splices',
    reference: 'ACI 318M-19 · §25.5.2',
    detailAr:
        'الصنف A = 1.0ld والصنف B = 1.3ld؛ الصنف A مشروط بتحقق شروط التسليح المتوفر ونسبة القضبان الموصولة، وإلا يُستخدم B.',
    detailEn:
        'Class A = 1.0ld and Class B = 1.3ld. Class A requires the specified excess-reinforcement and splice-percentage conditions; otherwise use Class B.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'وصلات الضغط',
    titleEn: 'Compression lap splices',
    reference: 'ACI 318M-19 · §25.5.5',
    detailAr:
        'الطول يعتمد على fy وقطر القضيب ومقاومة الخرسانة؛ الحد الأدنى والتخفيضات/الزيادات تُراجع في الفقرة المعتمدة للمشروع.',
    detailEn:
        'Length depends on fy, bar diameter, and concrete strength; verify the minimum and applicable increases/reductions in the project edition.',
  ),
  CodeReference(
    category: CodeCategory.concrete,
    titleAr: 'الخطافات القياسية وقطر الثني',
    titleEn: 'Standard hooks and bend diameter',
    reference: 'ACI 318M-19 · Table 25.3.1, §25.4.3',
    detailAr:
        'للقضبان 10–25 mm قطر الثني الداخلي الأدنى 6db؛ للقطر 32 mm يكون 8db. امتداد الذيل يتبع شكل الخطاف القياسي.',
    detailEn:
        'For 10–25 mm bars, minimum inside bend diameter is 6db; for a 32 mm bar it is 8db. Tail extension follows the standard hook geometry.',
  ),
  CodeReference(
    category: CodeCategory.site,
    titleAr: 'صب الخرسانة في الطقس الحار',
    titleEn: 'Hot-weather concreting',
    reference: 'ACI 305R-20 · project specification governs',
    detailAr:
        'خطط للظل والتبريد والنقل والصب والمعالجة؛ لا تُعامل 35°C كحد كودي عام ثابت، فالحد يُحدد في المواصفة وخطة الصب.',
    detailEn:
        'Plan for shade, cooling, transport, placement, and curing. 35°C is not a universal code limit; the project specification and placement plan govern.',
  ),
  CodeReference(
    category: CodeCategory.iqs,
    titleAr: 'كبريتات الركام SO₃',
    titleEn: 'Aggregate sulfate SO₃',
    reference: 'IQS No. 45 · edition and test method required',
    detailAr:
        'تُراجع حدود SO₃ وطريقة التعبير عن النتيجة في جدول الركام والطبعة المعتمدة؛ لا تخلطها بحدود الإسمنت أو التربة.',
    detailEn:
        'Check the aggregate table and adopted edition for the SO₃ limit and reporting basis; do not confuse it with cement or soil limits.',
  ),
  CodeReference(
    category: CodeCategory.iqs,
    titleAr: 'تدرج الرمل والحصى',
    titleEn: 'Fine- and coarse-aggregate grading',
    reference: 'IQS No. 45 · grading table',
    detailAr:
        'قارن نتائج الرمل والحصى بأغلفة التدرج المحددة للمادة والمقاس الاسمي في الطبعة المعتمدة؛ لا يوجد حد واحد لجميع المناخل.',
    detailEn:
        'Compare sand and gravel sieve results with the material and nominal-size grading envelopes in the adopted edition; each sieve has its own range.',
  ),
  CodeReference(
    category: CodeCategory.iqs,
    titleAr: 'مقاومة انضغاط الطابوق · الفئات أ، ب، ج',
    titleEn: 'Brick compressive strength · Classes A, B, C',
    reference: 'IQS No. 25 · class table',
    detailAr:
        'حدود القبول تختلف باختلاف الفئة وطريقة أخذ العينة؛ استخدم جدول المقاومة في الطبعة السارية ولا تستبدله بقيمة عامة.',
    detailEn:
        'Acceptance limits depend on class and sampling method; use the strength table in the current edition rather than a generic value.',
  ),
  CodeReference(
    category: CodeCategory.iqs,
    titleAr: 'التزهر في الطابوق',
    titleEn: 'Brick efflorescence',
    reference: 'IQS No. 25 · efflorescence test/classification',
    detailAr:
        'قيّم التزهر حسب تصنيف الاختبار وحدود الفئة في النسخة المعتمدة؛ سجّل وصف العينة ونتيجة الفحص.',
    detailEn:
        'Assess efflorescence using the test classification and class limits in the adopted edition; record the specimen and result.',
  ),
  CodeReference(
    category: CodeCategory.iqs,
    titleAr: 'امتصاص وأبعاد الطابوق',
    titleEn: 'Brick absorption and dimensions',
    reference: 'IQS No. 25 · physical requirements',
    detailAr:
        'تُراجع حدود الامتصاص والأبعاد والتفاوتات لكل فئة في جدول المتطلبات المادية.',
    detailEn:
        'Check absorption, dimensions, and tolerances against the physical-requirements table for the relevant class.',
  ),
  CodeReference(
    category: CodeCategory.iqs,
    titleAr: 'أنواع الإسمنت',
    titleEn: 'Cement types',
    reference: 'IQS No. 5 · cement types and requirements',
    detailAr:
        'طابق نوع الإسمنت وخواصه مع الاستخدام والطبعة المعتمدة؛ لا يُستعاض عن شهادة المطابقة بفحص موقعي بصري.',
    detailEn:
        'Match cement type and properties to the application and adopted edition; visual site checks do not replace conformity certification.',
  ),
  CodeReference(
    category: CodeCategory.iqs,
    titleAr: 'زمن الشك الابتدائي والنهائي',
    titleEn: 'Initial and final setting time',
    reference: 'IQS No. 5 · setting-time requirements',
    detailAr:
        'تُقبل النتائج وفق طريقة الاختبار وحدود النوع/الطبعة المعتمدة؛ سجّل زمن الشك الابتدائي والنهائي منفصلين.',
    detailEn:
        'Judge results against the test method and type/edition limits; record initial and final setting times separately.',
  ),
  CodeReference(
    category: CodeCategory.site,
    titleAr: 'فك جوانب الأعمدة والعتبات',
    titleEn: 'Stripping column and beam sides',
    reference: 'ACI 347R · guidance; approved method statement governs',
    detailAr:
        'قد تُفك الجوانب بعد 24–48 ساعة فقط إذا لم تتضرر الخرسانة؛ هذه مدة إرشادية وليست سماحاً ثابتاً لكل الظروف.',
    detailEn:
        'Side forms may often be removed after 24–48 hours only when concrete will not be damaged; this is guidance, not a universal fixed allowance.',
  ),
  CodeReference(
    category: CodeCategory.site,
    titleAr: 'دعم البلاطات والعتبات',
    titleEn: 'Slab and beam formwork/shoring',
    reference: 'ACI 347R · strength and reshoring plan',
    detailAr:
        'لا يُحدد الفك بالبحر وحده: يلزم تحقق المقاومة وتسلسل إعادة التدعيم والأحمال الإنشائية المؤقتة.',
    detailEn:
        'Removal is not determined by span alone: verify strength, reshoring sequence, and temporary construction loads.',
  ),
  CodeReference(
    category: CodeCategory.site,
    titleAr: 'فك قوالب الكوابيل',
    titleEn: 'Cantilever formwork removal',
    reference: 'ACI 347R · approved strength-based procedure',
    detailAr:
        'أبقِ الدعم حتى تحقق المقاومة المطلوبة وموافقة المهندس؛ لا تستخدم مدة عامة للكوابيل.',
    detailEn:
        'Keep supports until required strength is verified and the engineer approves; do not rely on a generic cantilever duration.',
  ),
  CodeReference(
    category: CodeCategory.site,
    titleAr: 'المعالجة بالماء',
    titleEn: 'Water curing',
    reference: 'ACI 308R · project specification governs',
    detailAr:
        'ابدأ المعالجة بعد التشطيب دون إتلاف السطح، وحافظ على الرطوبة والمدة المحددتين بالمواصفة وخطة المعالجة.',
    detailEn:
        'Begin curing after finishing without surface damage; maintain moisture and duration specified by the project and curing plan.',
  ),
];

class LapSpliceResult {
  const LapSpliceResult({
    required this.developmentLengthMm,
    required this.classALapMm,
    required this.classBLapMm,
    required this.compressionLapMm,
    required this.hookDevelopmentMm,
    required this.insideBendDiameterMm,
    required this.hook90TailMm,
    required this.hook180TailMm,
  });

  final double developmentLengthMm;
  final double classALapMm;
  final double classBLapMm;
  final double compressionLapMm;
  final double hookDevelopmentMm;
  final double insideBendDiameterMm;
  final double hook90TailMm;
  final double hook180TailMm;
}

LapSpliceResult calculateLapSplice({
  required double barDiameterMm,
  required double concreteStrengthMpa,
  required double steelYieldMpa,
  required bool inTension,
  required bool topBar,
}) {
  if (!const [10, 12, 16, 20, 25, 32].contains(barDiameterMm)) {
    throw ArgumentError.value(barDiameterMm, 'barDiameterMm');
  }
  if (concreteStrengthMpa < 17 || concreteStrengthMpa > 100) {
    throw ArgumentError.value(concreteStrengthMpa, 'concreteStrengthMpa');
  }
  if (steelYieldMpa < 280 || steelYieldMpa > 690) {
    throw ArgumentError.value(steelYieldMpa, 'steelYieldMpa');
  }

  // Preliminary ACI 318M-19 estimate: normal-weight concrete, uncoated bars,
  // no confinement credit, and (cb + Ktr)/db = 0.5.
  final sizeFactor = barDiameterMm <= 19 ? 0.8 : 1.0;
  final topFactor = topBar ? 1.3 : 1.0;
  final gradeFactor = steelYieldMpa <= 420
      ? 1.0
      : steelYieldMpa <= 550
      ? 1.15
      : 1.3;
  final development = math.max(
    300.0,
    steelYieldMpa *
        topFactor *
        sizeFactor *
        gradeFactor *
        barDiameterMm /
        (1.1 * math.sqrt(concreteStrengthMpa) * 0.5),
  );
  final compression = math.max(
    300.0,
    steelYieldMpa <= 420
        ? 0.071 * steelYieldMpa * barDiameterMm
        : (0.13 * steelYieldMpa - 24) * barDiameterMm,
  );
  final adjustedCompression = concreteStrengthMpa < 21
      ? compression * 4 / 3
      : compression;
  final hook = math.max(
    math.max(8 * barDiameterMm, 150.0),
    0.24 * steelYieldMpa * barDiameterMm / math.sqrt(concreteStrengthMpa),
  );
  final bendDiameter = barDiameterMm <= 25
      ? 6 * barDiameterMm
      : 8 * barDiameterMm;

  return LapSpliceResult(
    developmentLengthMm: inTension ? development : 0,
    classALapMm: inTension ? development : 0,
    classBLapMm: inTension ? development * 1.3 : 0,
    compressionLapMm: adjustedCompression,
    hookDevelopmentMm: hook,
    insideBendDiameterMm: bendDiameter,
    hook90TailMm: 12 * barDiameterMm,
    hook180TailMm: math.max(4 * barDiameterMm, 65),
  );
}

class InstantCodeIqsScreen extends StatefulWidget {
  const InstantCodeIqsScreen({
    super.key,
    required this.isArabic,
    this.initialWorkspace,
  });

  final bool isArabic;
  final Map<String, dynamic>? initialWorkspace;

  @override
  State<InstantCodeIqsScreen> createState() => _InstantCodeIqsScreenState();
}

class _InstantCodeIqsScreenState extends State<InstantCodeIqsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final TextEditingController _search;
  late final TextEditingController _fc;
  late final TextEditingController _fy;
  CodeCategory? _category;
  double _diameter = 16;
  bool _tension = true;
  bool _topBar = false;
  final Set<int> _selectedReferences = {};

  bool get _ar => widget.isArabic;
  String _text(String ar, String en) => _ar ? ar : en;

  @override
  void initState() {
    super.initState();
    final workspace = widget.initialWorkspace ?? const <String, dynamic>{};
    _tabs = TabController(length: 2, vsync: this);
    _search = TextEditingController(text: workspace['query'] as String? ?? '');
    _fc = TextEditingController(text: '${workspace['fc'] ?? 30}');
    _fy = TextEditingController(text: '${workspace['fy'] ?? 420}');
    final diameter = workspace['diameter'];
    if (diameter is num &&
        const [10, 12, 16, 20, 25, 32].contains(diameter.toDouble())) {
      _diameter = diameter.toDouble();
    }
    _tension = workspace['tension'] is bool
        ? workspace['tension'] as bool
        : true;
    _topBar = workspace['topBar'] is bool ? workspace['topBar'] as bool : false;
    final selected = workspace['selectedReferences'];
    if (selected is List) {
      _selectedReferences.addAll(
        selected.whereType<int>().where((index) => index >= 0 && index < 25),
      );
    }
    _search.addListener(_refresh);
    _fc.addListener(_refresh);
    _fy.addListener(_refresh);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    _fc.dispose();
    _fy.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Map<String, Object?> _workspace() => {
    'query': _search.text,
    'diameter': _diameter,
    'fc': double.tryParse(_fc.text) ?? 30,
    'fy': double.tryParse(_fy.text) ?? 420,
    'tension': _tension,
    'topBar': _topBar,
    'selectedReferences': _selectedReferences.toList(),
  };

  LapSpliceResult? get _result {
    final fc = double.tryParse(_fc.text);
    final fy = double.tryParse(_fy.text);
    if (fc == null ||
        fy == null ||
        fc < 17 ||
        fc > 100 ||
        fy < 280 ||
        fy > 690) {
      return null;
    }
    return calculateLapSplice(
      barDiameterMm: _diameter,
      concreteStrengthMpa: fc,
      steelYieldMpa: fy,
      inTension: _tension,
      topBar: _topBar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final filtered = instantCodeReferences
        .where((item) {
          final categoryMatches =
              _category == null || item.category == _category;
          final query = _search.text.trim().toLowerCase();
          final searchable =
              '${item.titleAr} ${item.titleEn} ${item.reference} ${item.detailAr} ${item.detailEn}'
                  .toLowerCase();
          return categoryMatches &&
              (query.isEmpty || searchable.contains(query));
        })
        .toList(growable: false);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            width < 650 ? 12 : 24,
            16,
            width < 650 ? 12 : 24,
            8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _text(
                  'المساعد الفوري للأكواد والمواصفات',
                  'Instant Code & IQS Checker',
                ),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _text(
                  'بحث مرجعي وحساب أولي للتفاصيل وفق ACI 318M وIQS',
                  'Quick reference and preliminary detailing calculations for ACI 318M and IQS',
                ),
                style: TextStyle(color: LabColors.muted),
              ),
              const SizedBox(height: 12),
              TabBar(
                controller: _tabs,
                tabs: [
                  Tab(
                    key: const ValueKey('instant-code-tab-lookup'),
                    icon: const Icon(Icons.manage_search_rounded),
                    text: _text('البحث في الأكواد', 'Code & IQS Lookup'),
                  ),
                  Tab(
                    key: const ValueKey('instant-code-tab-calculator'),
                    icon: const Icon(Icons.calculate_rounded),
                    text: _text('التراكب والخطافات', 'Lap & Hook Calculator'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [_lookupTab(filtered, width), _calculatorTab(width)],
          ),
        ),
      ],
    );
  }

  Widget _lookupTab(List<CodeReference> references, double width) {
    final categories = <CodeCategory?>[null, ...CodeCategory.values];
    return ListView(
      padding: EdgeInsets.fromLTRB(
        width < 650 ? 12 : 24,
        8,
        width < 650 ? 12 : 24,
        24,
      ),
      children: [
        TextField(
          controller: _search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: _text(
              'ابحث في البنود والمراجع…',
              'Search clauses and references…',
            ),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: _text('مسح البحث', 'Clear search'),
                    onPressed: _search.clear,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final category in categories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(
                      category == null
                          ? _text('الكل', 'All')
                          : _categoryName(category),
                    ),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _text(
            '${references.length} بنداً مرجعياً',
            '${references.length} references',
          ),
          style: TextStyle(color: LabColors.muted),
        ),
        const SizedBox(height: 8),
        for (final item in references)
          _referenceCard(item, instantCodeReferences.indexOf(item)),
        if (references.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _text('لا توجد نتائج مطابقة.', 'No matching references.'),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: _exportReport,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(_text('تصدير تقرير PDF', 'Export PDF report')),
            ),
            OutlinedButton.icon(
              onPressed: _saveProject,
              icon: const Icon(Icons.bookmark_add_rounded),
              label: Text(_text('حفظ في مشاريعي', 'Save to My Projects')),
            ),
          ],
        ),
      ],
    );
  }

  Widget _referenceCard(CodeReference item, int index) => Card(
    margin: const EdgeInsets.symmetric(vertical: 5),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: _selectedReferences.contains(index),
            onChanged: (selected) => setState(() {
              if (selected == true) {
                _selectedReferences.add(index);
              } else {
                _selectedReferences.remove(index);
              }
            }),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _ar ? item.titleAr : item.titleEn,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    item.reference,
                    style: TextStyle(
                      color: LabColors.teal,
                      fontFamily: 'JetBrainsMono',
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    _ar ? item.detailAr : item.detailEn,
                    textAlign: _ar ? TextAlign.right : TextAlign.left,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _calculatorTab(double width) {
    final result = _result;
    final horizontal = width < 650 ? 12.0 : 24.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 24),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            SizedBox(
              width: width < 650 ? double.infinity : 210,
              child: DropdownButtonFormField<double>(
                initialValue: _diameter,
                decoration: InputDecoration(
                  labelText: _text('قطر السيخ (mm)', 'Bar diameter (mm)'),
                ),
                items: const [10, 12, 16, 20, 25, 32]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value.toDouble(),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text('$value mm'),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _diameter = value ?? 16),
              ),
            ),
            _numberField(
              _fc,
              _text("مقاومة الخرسانة f'c (MPa)", "Concrete strength f'c (MPa)"),
            ),
            _numberField(
              _fy,
              _text('إجهاد الخضوع fy (MPa)', 'Steel yield strength fy (MPa)'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<bool>(
          initialValue: _tension,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: _text('حالة الإجهاد', 'Stress condition'),
          ),
          items: [
            DropdownMenuItem(
              value: true,
              child: Text(_text('شد · Tension', 'Tension · شد')),
            ),
            DropdownMenuItem(
              value: false,
              child: Text(
                _text('انضغاط · Compression', 'Compression · انضغاط'),
              ),
            ),
          ],
          onChanged: (value) => setState(() => _tension = value ?? true),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _topBar,
          onChanged: (value) => setState(() => _topBar = value),
          title: Text(
            _text(
              'سيخ علوي مع أكثر من 300 mm خرسانة طازجة تحته',
              'Top bar with more than 300 mm fresh concrete below',
            ),
          ),
          subtitle: Text(
            _text(
              'يطبق معامل موضع السيخ العلوي',
              'Applies the top-bar position factor',
            ),
          ),
        ),
        if (result == null)
          Text(
            _text(
              'أدخل f′c بين 17 و100 MPa وfy بين 280 و690 MPa.',
              "Enter f'c from 17 to 100 MPa and fy from 280 to 690 MPa.",
            ),
            style: TextStyle(color: LabColors.red),
          )
        else ...[
          _assumptionNotice(),
          const SizedBox(height: 10),
          _resultsCard(result),
          const SizedBox(height: 10),
          _hookDiagram(result),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _exportReport,
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: Text(_text('تصدير تقرير PDF', 'Export PDF report')),
              ),
              OutlinedButton.icon(
                onPressed: _saveProject,
                icon: const Icon(Icons.bookmark_add_rounded),
                label: Text(_text('حفظ في مشاريعي', 'Save to My Projects')),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _numberField(TextEditingController controller, String label) =>
      SizedBox(
        width: 210,
        child: TextField(
          controller: controller,
          textDirection: TextDirection.ltr,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: const [],
          decoration: InputDecoration(labelText: label),
        ),
      );

  Widget _assumptionNotice() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: LabColors.amber.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: LabColors.amber.withValues(alpha: .45)),
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        _text(
          'حساب أولي وفق ACI 318M-19 بافتراض خرسانة عادية الوزن، قضبان غير مطلية، دون رصيد للحصر، وعامل تماسك (cb + Ktr)/db = 0.5. استُخدم معامل درجة الحديد الموافق لـ fy. لا يشمل غطاء/تباعد/تثبيتاً فعلياً؛ تحقّق من التفاصيل والطبعة المعتمدة قبل التنفيذ. الصنف A مشروط بتحقق متطلبات التسليح؛ وإلا فاعتمد الصنف B.',
          'Preliminary ACI 318M-19 estimate assuming normal-weight concrete, uncoated bars, no confinement credit, and a bond factor (cb + Ktr)/db = 0.5. The reinforcement-grade factor appropriate to fy is applied. Actual cover, spacing, and confinement are not modeled; verify project details and adopted edition before construction. Class A requires qualifying reinforcement conditions; otherwise use Class B.',
        ),
        textAlign: _ar ? TextAlign.right : TextAlign.left,
        style: TextStyle(color: LabColors.text, fontSize: 12, height: 1.5),
      ),
    ),
  );

  Widget _resultsCard(LapSpliceResult result) {
    final values = <(String, double)>[
      (
        _text('طول التماسك ld', 'Development length ld'),
        result.developmentLengthMm,
      ),
      (_text('تراكب الشد صنف A¹', 'Class A tension lap¹'), result.classALapMm),
      (_text('تراكب الشد صنف B', 'Class B tension lap'), result.classBLapMm),
      (_text('تراكب الانضغاط', 'Compression lap'), result.compressionLapMm),
      (
        _text('طول تماسك الخطاف ldh', 'Hook development ldh'),
        result.hookDevelopmentMm,
      ),
      (
        _text('قطر الثني الداخلي', 'Inside bend diameter'),
        result.insideBendDiameterMm,
      ),
      (_text('ذيل خطاف 90°', '90° hook tail'), result.hook90TailMm),
      (_text('ذيل خطاف 180°', '180° hook tail'), result.hook180TailMm),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _text('النتائج · mm', 'Results · mm'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final (label, value) in values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          label,
                          textAlign: _ar ? TextAlign.right : TextAlign.left,
                        ),
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${value.toStringAsFixed(0)} mm',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          color: LabColors.teal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              _text(
                '¹ الصنف A مشروط؛ تأكد من شروط §25.5.2.',
                '¹ Class A is conditional; confirm §25.5.2 requirements.',
              ),
              style: TextStyle(color: LabColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hookDiagram(LapSpliceResult result) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _text('أشكال الخطاف القياسي', 'Standard hook shapes'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 125,
            child: CustomPaint(
              painter: _HookDiagramPainter(
                color: LabColors.teal,
                muted: LabColors.muted,
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '90°: tail ${result.hook90TailMm.toStringAsFixed(0)} mm    ·    180°: tail ${result.hook180TailMm.toStringAsFixed(0)} mm',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        color: LabColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  String _categoryName(CodeCategory category) => switch (category) {
    CodeCategory.concrete => _text(
      'الخرسانة والتسليح · ACI 318M',
      'Concrete & reinforcement · ACI 318M',
    ),
    CodeCategory.iqs => _text(
      'مواد البناء العراقية · IQS',
      'Iraqi construction materials · IQS',
    ),
    CodeCategory.site => _text(
      'التنفيذ والقوالب بالموقع',
      'Site execution & formwork',
    ),
  };

  Future<void> _exportReport() async {
    final result = _result;
    final selected = _selectedReferences.toList()..sort();
    final references = selected.isEmpty
        ? instantCodeReferences
        : selected.map((index) => instantCodeReferences[index]).toList();
    final inputs = [
      '${_text('قطر السيخ', 'Bar diameter')}: ${_diameter.toStringAsFixed(0)} mm',
      "f'c: ${_fc.text} MPa",
      'fy: ${_fy.text} MPa',
      '${_text('الحالة', 'Condition')}: ${_tension ? 'Tension' : 'Compression'}',
      '${_text('سيخ علوي', 'Top bar')}: ${_topBar ? 'Yes' : 'No'}',
    ];
    final results = <String>[
      for (final reference in references)
        '${_ar ? reference.titleAr : reference.titleEn}: ${_ar ? reference.detailAr : reference.detailEn} · ${reference.reference}',
    ];
    if (result != null) {
      results.addAll([
        'ld: ${result.developmentLengthMm.toStringAsFixed(0)} mm',
        'Class A lap: ${result.classALapMm.toStringAsFixed(0)} mm',
        'Class B lap: ${result.classBLapMm.toStringAsFixed(0)} mm',
        'Compression lap: ${result.compressionLapMm.toStringAsFixed(0)} mm',
        'Hook ldh: ${result.hookDevelopmentMm.toStringAsFixed(0)} mm',
        'Inside bend diameter: ${result.insideBendDiameterMm.toStringAsFixed(0)} mm',
      ]);
    }
    try {
      await exportCalculationPdf(
        title: _text(
          'تقرير المساعد الفوري للأكواد والمواصفات',
          'Instant Code & IQS Checker Report',
        ),
        inputs: inputs,
        steps: [
          'ACI 318M-19 · §§25.4.2, 25.5.2, 25.5.5, 25.4.3',
          _text(
            'الحساب أولي ولا يغني عن مراجعة نسخة الكود المعتمدة ومهندس المشروع.',
            'Preliminary calculation; verify against the adopted code edition and project engineer.',
          ),
        ],
        results: results,
        isArabic: _ar,
      );
    } catch (error) {
      _showMessage(
        _text(
          'تعذر إنشاء التقرير: $error',
          'Could not generate report: $error',
        ),
      );
    }
  }

  Future<void> _saveProject() async {
    try {
      await saveLocalProject(
        name: _text('مساعد الأكواد والمواصفات', 'Instant Code & IQS Checker'),
        tool: 'instant_code_iqs',
        data: _workspace(),
      );
      _showMessage(_text('تم الحفظ في مشاريعي.', 'Saved to My Projects.'));
    } catch (error) {
      _showMessage(
        _text('تعذر حفظ المشروع: $error', 'Could not save project: $error'),
      );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _HookDiagramPainter extends CustomPainter {
  const _HookDiagramPainter({required this.color, required this.muted});

  final Color color;
  final Color muted;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final label = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    final baseline = size.height - 34;
    final left = size.width * .25;
    final right = size.width * .72;
    final radius = 20.0;
    canvas.drawLine(
      Offset(left - 48, baseline),
      Offset(left, baseline),
      stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(left, baseline - radius), radius: radius),
      math.pi / 2,
      math.pi / 2,
      false,
      stroke,
    );
    canvas.drawLine(
      Offset(left + radius, baseline - radius),
      Offset(left + radius, baseline - 48),
      stroke,
    );
    canvas.drawLine(
      Offset(right - 35, baseline),
      Offset(right, baseline),
      stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(right, baseline - radius), radius: radius),
      math.pi / 2,
      -math.pi,
      false,
      stroke,
    );
    canvas.drawLine(
      Offset(right, baseline - radius * 2),
      Offset(right, baseline - 48),
      stroke,
    );
    label.text = TextSpan(
      text: '90°',
      style: TextStyle(color: muted, fontSize: 12),
    );
    label.layout();
    label.paint(canvas, Offset(left - label.width / 2, 4));
    label.text = TextSpan(
      text: '180°',
      style: TextStyle(color: muted, fontSize: 12),
    );
    label.layout();
    label.paint(canvas, Offset(right - label.width / 2, 4));
  }

  @override
  bool shouldRepaint(covariant _HookDiagramPainter oldDelegate) =>
      color != oldDelegate.color || muted != oldDelegate.muted;
}
