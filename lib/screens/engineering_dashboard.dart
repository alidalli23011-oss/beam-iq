import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../utils/local_projects.dart';

class EngineeringTool {
  const EngineeringTool({
    required this.id,
    required this.ar,
    required this.en,
    required this.icon,
    required this.stages,
    required this.descriptionAr,
    required this.descriptionEn,
    this.tags = '',
  });

  final int id;
  final String ar;
  final String en;
  final IconData icon;
  final Set<int> stages;
  final String descriptionAr;
  final String descriptionEn;
  final String tags;

  bool availableAt(int stage) =>
      stage == 0 || stages.isEmpty || stages.contains(stage);
}

const engineeringTools = <EngineeringTool>[
  EngineeringTool(
    id: 30,
    ar: 'مساعد بِيم الهندسي الذكي (BEAM AI)',
    en: 'BEAM AI Engineering Assistant',
    icon: Icons.auto_awesome_rounded,
    stages: {},
    descriptionAr: 'مساعد ذكي لحل وتصحيح المسائل الإنشائية وقراءة الصور',
    descriptionEn: 'AI assistant for structural engineering, problem solving & image analysis',
    tags: 'ai beam deepseek chat image photo correction solution assistant',
  ),
  EngineeringTool(
    id: 0,
    ar: 'محلل العتبات',
    en: 'Beam Solver',
    icon: Icons.show_chart_rounded,
    stages: {1, 5},
    descriptionAr: 'رسم مخططات القص والعزم وردود الأفعال',
    descriptionEn: 'Plot shear, moment, and support reactions',
    tags: 'beam reactions shear moment ΣF ΣM',
  ),
  EngineeringTool(
    id: 2,
    ar: 'خواص المقاطع',
    en: 'Section Properties',
    icon: Icons.view_quilt_rounded,
    stages: {1},
    descriptionAr: 'احسب المساحة ومركز الثقل وعزوم القصور',
    descriptionEn: 'Calculate area, centroid, and section moments',
    tags: 'centroid inertia Ix Iy',
  ),
  EngineeringTool(
    id: 6,
    ar: 'مصمم الخرسانة المسلحة ACI 318M',
    en: 'Reinforced Concrete Design · ACI 318M',
    icon: Icons.foundation_rounded,
    stages: {3, 4, 5},
    descriptionAr: 'صمم العتبات والأعمدة وفق ACI 318M',
    descriptionEn: 'Design beams and columns to ACI 318M',
    tags: 'concrete beam column slab flexure shear As ACI 318M',
  ),
  EngineeringTool(
    id: 7,
    ar: 'عارض الخرسانة والتسليح 3D',
    en: '3D Concrete & Reinforcement Viewer',
    icon: Icons.view_in_ar_rounded,
    stages: {4},
    descriptionAr: 'استعرض الخرسانة والتسليح بنموذج ثلاثي الأبعاد',
    descriptionEn: 'Inspect concrete and reinforcement in 3D',
    tags: '3d rebar concrete visualization',
  ),
  EngineeringTool(
    id: 14,
    ar: 'تصميم المنشآت الفولاذية AISC',
    en: 'Steel Design · AISC',
    icon: Icons.apartment_rounded,
    stages: {4},
    descriptionAr: 'تحقق من مقاومة المنشآت الفولاذية',
    descriptionEn: 'Check steel member strength and stability',
    tags: 'steel structural AISC',
  ),
  EngineeringTool(
    id: 19,
    ar: 'الميكانيك الهندسي والاستاتيكا',
    en: 'Engineering Statics',
    icon: Icons.architecture_rounded,
    stages: {1},
    descriptionAr: 'حلل الجملونات واتزان القوى والمقاطع',
    descriptionEn: 'Analyze trusses, force balance, and sections',
    tags: 'statics truss force moment',
  ),
  EngineeringTool(
    id: 20,
    ar: 'هندسة الأساسات',
    en: 'Foundation Engineering',
    icon: Icons.foundation_rounded,
    stages: {4},
    descriptionAr: 'احسب تحمل التربة وأبعاد الأساس',
    descriptionEn: 'Calculate soil capacity and footing dimensions',
    tags: 'soil bearing capacity punching shear',
  ),
  EngineeringTool(
    id: 1,
    ar: 'مختبر الرسم الهندسي الشامل (5 تبويبات + AutoCAD DXF)',
    en: 'Comprehensive Engineering Drawing Lab · AutoCAD DXF',
    icon: Icons.draw_rounded,
    stages: {1},
    descriptionAr: 'رسم هندسي 2D وتصدير مباشر بصيغة AutoCAD',
    descriptionEn: 'Draft engineering drawings and export AutoCAD DXF',
    tags: 'drawing CAD DXF isometric 2d 3d',
  ),
  EngineeringTool(
    id: 23,
    ar: 'تفاصيل التسليح القياسية',
    en: 'Standard Reinforcement Details',
    icon: Icons.architecture_rounded,
    stages: {},
    descriptionAr: 'تفاصيل تسليح إنشائية جاهزة للتصدير',
    descriptionEn: 'Structural reinforcement details, ready to export',
    tags: 'reinforcement DXF detailing',
  ),
  EngineeringTool(
    id: 3,
    ar: 'مختبر مواد البناء العملي',
    en: 'Construction Materials Lab',
    icon: Icons.science_rounded,
    stages: {1},
    descriptionAr: 'فحوصات الخرسانة والطابوق والركام ميدانياً',
    descriptionEn: 'Test concrete, bricks, and aggregates onsite',
    tags: 'IQS concrete slump cement brick sieve ASTM',
  ),
  EngineeringTool(
    id: 12,
    ar: 'مختبر الفحوصات والمواصفة العراقية IQS',
    en: 'Materials Testing · IQS',
    icon: Icons.fact_check_rounded,
    stages: {2, 3, 5},
    descriptionAr: 'فحوصات المواد وفق المواصفات العراقية IQS',
    descriptionEn: 'Test materials against Iraqi IQS standards',
    tags: 'IQS No. 5 IQS No. 25 IQS No. 45 ASTM tests field',
  ),
  EngineeringTool(
    id: 18,
    ar: 'تصنيف التربة ومنحنى الرص',
    en: 'Soil Classification & Compaction',
    icon: Icons.terrain_rounded,
    stages: {3, 5},
    descriptionAr: 'صنف التربة وحلل نتائج اختبار بروكتور',
    descriptionEn: 'Classify soils and analyze Proctor results',
    tags: 'soil proctor compaction sieve field',
  ),
  EngineeringTool(
    id: 24,
    ar: 'المساحة والجيوماتكس وحساب الكميات',
    en: 'Surveying, Geomatics & Earthwork',
    icon: Icons.map_rounded,
    stages: {2, 5},
    descriptionAr: 'احسب المناسيب والإحداثيات وكميات الحفر',
    descriptionEn:
        'Calculate elevations, coordinates, and earthwork quantities',
    tags: 'survey leveling traverse cut fill polygon earthwork',
  ),
  EngineeringTool(
    id: 13,
    ar: 'حاسبة الكميات الميدانية',
    en: 'Site Quantity Estimator',
    icon: Icons.construction_rounded,
    stages: {4, 5},
    descriptionAr: 'قدّر كميات الخرسانة والتسليح ميدانياً',
    descriptionEn: 'Estimate concrete and rebar quantities onsite',
    tags: 'quantity concrete masonry steel field',
  ),
  EngineeringTool(
    id: 25,
    ar: 'مُخمّن الكميات والتكاليف',
    en: 'BOQ & Cost Estimator',
    icon: Icons.request_quote_rounded,
    stages: {4, 5},
    descriptionAr: 'حساب الصب والطابوق والتسعير بالعرف العراقي',
    descriptionEn: 'Estimate concrete, brickwork, and local project costs',
    tags:
        'BOQ quantity estimate concrete rebar masonry Iraqi brick plaster cost IQD USD',
  ),
  EngineeringTool(
    id: 26,
    ar: 'مُولّد المذكرات وطلبات الاستلام',
    en: 'Site Reports & IR Generator',
    icon: Icons.assignment_turned_in_rounded,
    stages: {4, 5},
    descriptionAr: 'إنشاء تقارير الموقع وطلبات الاستلام بتوقيع رقمي',
    descriptionEn: 'Create site reports and signed inspection requests',
    tags:
        'IR RFI inspection request site report concrete material test IQS ACI digital signature',
  ),
  EngineeringTool(
    id: 27,
    ar: 'المساعد الفوري للأكواد والمواصفات',
    en: 'Instant Code & IQS Checker',
    icon: Icons.rule_folder_rounded,
    stages: {4, 5},
    descriptionAr: 'مرجع ACI 318M وIQS وحاسبة التراكب',
    descriptionEn: 'ACI 318M and IQS references with lap-splice calculator',
    tags:
        'ACI 318M IQS No. 5 IQS No. 25 IQS No. 45 cover lap splice hook development formwork field',
  ),
  EngineeringTool(
    id: 31,
    ar: 'الهندسة الإنشائية التراثية العراقية',
    en: 'Iraqi Heritage Structural Engineering',
    icon: Icons.account_balance_rounded,
    stages: {},
    descriptionAr: 'الزقورات، توزيع الأحمال، الأقواس والعقود، ومواصفات الآجر والقير',
    descriptionEn: 'Ziggurats, load distribution, arches & historical materials vs IQS',
    tags: 'heritage iraq ziggurat arch bitumen brick sargon ur babylon',
  ),
  EngineeringTool(
    id: 28,
    ar: 'تصميم الأسس المنفصلة والمشتركة',
    en: 'Footing Design · ACI 318M / SBC 304',
    icon: Icons.foundation_rounded,
    stages: {4},
    descriptionAr: 'صمم الأسس وافحص التحمل والقص والتسليح',
    descriptionEn:
        'Design isolated and combined footings; check bearing, shear, and steel',
    tags:
        'footing foundation isolated combined punching shear ACI 318M SBC 304',
  ),
  EngineeringTool(
    id: 29,
    ar: 'محلل الإطارات والجمالونات 2D',
    en: '2D Frame & Truss Analyzer (DSM)',
    icon: Icons.account_tree_rounded,
    stages: {2, 3, 4},
    descriptionAr: 'حلل الإطارات والجمالونات بطريقة الصلابة المباشرة',
    descriptionEn:
        'Analyze frames and trusses with the direct stiffness method',
    tags:
        'frame truss DSM stiffness direct analysis reactions shear moment displacement',
  ),
  EngineeringTool(
    id: 21,
    ar: 'حقيبة مهندس الموقع',
    en: 'Site Engineer Toolkit',
    icon: Icons.handyman_rounded,
    stages: {5},
    descriptionAr: 'أدوات حصر وتسليح وفحص الموقع',
    descriptionEn: 'Site tools for quantities, rebar, and inspections',
    tags: 'field site concrete BBS checklist',
  ),
  EngineeringTool(
    id: 4,
    ar: 'مقاومة المواد ودائرة مور',
    en: 'Mechanics of Materials & Mohr Circle',
    icon: Icons.scatter_plot_rounded,
    stages: {2},
    descriptionAr: 'حلل الإجهادات والانفعالات بدائرة مور',
    descriptionEn: 'Analyze stress and strain with Mohr’s circle',
    tags: 'stress strain σx σy τxy θp principal Mohr',
  ),
  EngineeringTool(
    id: 10,
    ar: 'بنك الاختبارات التفاعلي',
    en: 'Interactive Exam Bank',
    icon: Icons.quiz_rounded,
    stages: {},
    descriptionAr: 'تدرب على مسائل الهندسة مع حلولها',
    descriptionEn: 'Practice engineering problems with worked solutions',
    tags: 'exam equations quizzes curriculum',
  ),
  EngineeringTool(
    id: 9,
    ar: 'خارطة مناهج الهندسة المدنية',
    en: 'Civil Engineering Curriculum Map',
    icon: Icons.menu_book_rounded,
    stages: {},
    descriptionAr: 'استعرض المقررات الهندسية حسب المرحلة',
    descriptionEn: 'Browse engineering courses by academic stage',
    tags: 'curriculum stage IQS ACI',
  ),
  EngineeringTool(
    id: 8,
    ar: 'محول الوحدات الهندسي',
    en: 'Engineering Unit Converter',
    icon: Icons.swap_horiz_rounded,
    stages: {},
    descriptionAr: 'حوّل وحدات الأحمال والإجهاد والأطوال',
    descriptionEn: 'Convert load, stress, and length units',
    tags: 'units kN MPa m SI metric',
  ),
  EngineeringTool(
    id: 15,
    ar: 'مختبر الموائع والهيدروليك',
    en: 'Fluids & Hydraulics',
    icon: Icons.water_drop_rounded,
    stages: {2, 3, 5},
    descriptionAr: 'احسب تدفق الموائع وفواقد الأنابيب',
    descriptionEn: 'Calculate fluid flow and pipe losses',
    tags: 'fluid Reynolds Darcy Manning flow field',
  ),
  EngineeringTool(
    id: 16,
    ar: 'مختبر الطرق والمواصلات',
    en: 'Transportation Engineering',
    icon: Icons.add_road_rounded,
    stages: {4, 5},
    descriptionAr: 'احسب المنحنيات ومسافة التوقف الآمنة',
    descriptionEn: 'Calculate road curves and stopping sight distance',
    tags: 'roads transportation field',
  ),
  EngineeringTool(
    id: 17,
    ar: 'إدارة المشاريع CPM',
    en: 'Project Management · CPM',
    icon: Icons.schema_rounded,
    stages: {3},
    descriptionAr: 'حدد المسار الحرج ومدة المشروع',
    descriptionEn: 'Find the critical path and project duration',
    tags: 'project critical path float',
  ),
  EngineeringTool(
    id: 11,
    ar: 'عن المنصة والمراجع المعتمدة',
    en: 'About BEAM & Standards',
    icon: Icons.info_outline_rounded,
    stages: {},
    descriptionAr: 'تعرف على المنصة ومراجعها الهندسية',
    descriptionEn: 'Explore BEAM and its engineering references',
    tags: 'IQS ACI 318M ACI 305R ASTM standards references',
  ),
];

const _categories = <_DashboardCategory>[
  _DashboardCategory(
    'التحليل الإنشائي وتصميم الخرسانة',
    'Structural Analysis & Concrete Design',
    Icons.account_tree_rounded,
    {0, 2, 6, 7, 14, 19, 20, 28, 29},
    'رسم العزوم والقص وتصميم المقاطع الخرسانية',
    'Plot shear and moment; design concrete sections',
    primaryToolId: 0,
  ),
  _DashboardCategory(
    'الرسم الهندسي واستوديو AutoCAD',
    'Engineering Drawing & AutoCAD Studio',
    Icons.draw_rounded,
    {1, 2, 7, 23},
    'رسم هندسي 2D وتصدير مباشر بصيغة AutoCAD',
    'Draft engineering drawings and export AutoCAD DXF',
    primaryToolId: 1,
  ),
  _DashboardCategory(
    'مواد البناء وفحوصات IQS الموقعية',
    'Construction Materials & IQS Field Tests',
    Icons.science_rounded,
    {3, 12, 18, 21, 26, 27, 31},
    'فحوصات الخرسانة والطابوق والتربة وفق IQS والهندسة التراثية',
    'Test concrete, bricks, soil & heritage engineering to IQS',
    primaryToolId: 3,
  ),
  _DashboardCategory(
    'المساحة والجيوماتكس وحساب الكميات',
    'Surveying, Geomatics & Quantity Estimation',
    Icons.map_rounded,
    {12, 13, 16, 21, 24, 25},
    'حساب المناسيب والإحداثيات وكميات الموقع',
    'Calculate elevations, coordinates, and site quantities',
    primaryToolId: 24,
  ),
  _DashboardCategory(
    'الميكانيك ومقاومة المواد والاختبارات',
    'Mechanics, Materials & Examinations',
    Icons.functions_rounded,
    {4, 8, 9, 10, 15, 17, 19, 30},
    'حل مسائل المواد والاستاتيكا والاختبارات',
    'Solve mechanics, statics, and exam problems',
    primaryToolId: 4,
  ),
];

class _DashboardCategory {
  const _DashboardCategory(
    this.ar,
    this.en,
    this.icon,
    this.toolIds,
    this.descriptionAr,
    this.descriptionEn, {
    this.primaryToolId,
  });
  final String ar;
  final String en;
  final IconData icon;
  final Set<int> toolIds;
  final String descriptionAr;
  final String descriptionEn;
  final int? primaryToolId;
}

class EngineeringDashboard extends StatefulWidget {
  const EngineeringDashboard({
    super.key,
    required this.isArabic,
    required this.selectedStage,
    required this.onStageChanged,
    required this.onSelectTool,
    required this.onOpenProject,
    required this.onShowStandards,
  });

  final bool isArabic;
  final int selectedStage;
  final ValueChanged<int> onStageChanged;
  final ValueChanged<int> onSelectTool;
  final ValueChanged<SavedProject> onOpenProject;
  final VoidCallback onShowStandards;

  @override
  State<EngineeringDashboard> createState() => _EngineeringDashboardState();
}

class _EngineeringDashboardState extends State<EngineeringDashboard> {
  final _searchController = TextEditingController();
  late Future<List<SavedProject>> _projects;

  @override
  void initState() {
    super.initState();
    _projects = loadLocalProjects();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _text(String ar, String en) => widget.isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final tools = engineeringTools
        .where((tool) {
          final matchesStage = tool.availableAt(widget.selectedStage);
          final searchable = '${tool.ar} ${tool.en} ${tool.tags}'.toLowerCase();
          return matchesStage && (query.isEmpty || searchable.contains(query));
        })
        .toList(growable: false);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1150
        ? 3
        : width >= 750
        ? 2
        : 1;
    final pagePadding = width < 650 ? 14.0 : 26.0;

    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: BlueprintGridPainter())),
        SingleChildScrollView(
          physics: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(pagePadding, 22, pagePadding, 34),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hero(),
                  _beamAiBanner(),
                  const SizedBox(height: 18),
                  _searchField(),
                  if (query.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _searchResults(tools),
                  ] else ...[
                    const SizedBox(height: 22),
                    _stageFilters(),
                    const SizedBox(height: 26),
                    Text(
                      _text('مساحات العمل الهندسية', 'Engineering Workspaces'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final gap = 12.0;
                        final cardWidth =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final category in _categories)
                              SizedBox(
                                width: cardWidth,
                                child: _categoryCard(category),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    _toolDirectory(tools),
                    const SizedBox(height: 26),
                    _savedProjects(),
                    const SizedBox(height: 26),
                    _standardsPanel(),
                    const SizedBox(height: 24),
                    _footer(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hero() => Container(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 650 ? 20 : 30),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: LabColors.teal.withValues(alpha: .28)),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [
          LabColors.teal.withValues(alpha: .12),
          LabColors.surface,
          LabColors.amber.withValues(alpha: .05),
        ],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: LabColors.teal.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.architecture_rounded,
                color: LabColors.teal,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _text('بِيم | BEAM', 'BEAM | بِيم'),
                    style: TextStyle(
                      color: LabColors.teal,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _text(
                      'مساحة العمل الهندسية المتكاملة',
                      'All-in-One Engineering Workspace',
                    ),
                    style: TextStyle(color: LabColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          _text(
            'كل أدوات الهندسة المدنية في مساحة عمل واحدة',
            'Your complete civil engineering workspace',
          ),
          style: TextStyle(
            fontSize: MediaQuery.sizeOf(context).width < 650 ? 24 : 32,
            height: 1.18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _text(
            'أدوات هندسية ومراجع معتمدة لعملك اليومي.',
            'Practical engineering tools and trusted references.',
          ),
          maxLines: MediaQuery.sizeOf(context).width < 360 ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: LabColors.muted, height: 1.5, fontSize: 13),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 9,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => widget.onSelectTool(30),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(_text('مساعد بِيم الهندسي (BEAM AI)', 'BEAM AI Assistant')),
            ),
            OutlinedButton.icon(
              onPressed: () => widget.onSelectTool(0),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(_text('ابدأ التحليل الإنشائي', 'Start analyzing')),
            ),
            OutlinedButton.icon(
              onPressed: widget.onShowStandards,
              icon: const Icon(Icons.verified_outlined),
              label: Text(
                _text('المواصفات والمراجع', 'Standards & references'),
              ),
            ),
            _badge(_text('المواصفة العراقية IQS', 'IQS Standards')),
            _badge(_text('التسعير بالدينار IQD', 'IQD Pricing')),
            _badge(_text('التراث الإنشائي العراقي', 'Iraqi Architectural Heritage')),
            _badge(_text('يعمل أوفلاين • PWA', 'Offline-Ready • PWA')),
          ],
        ),
      ],
    ),
  );

  Widget _beamAiBanner() => Container(
    margin: const EdgeInsets.only(top: 18),
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 650 ? 16 : 22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: LabColors.teal, width: 1.5),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [
          LabColors.teal.withValues(alpha: .20),
          LabColors.surfaceRaised,
          LabColors.surface,
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: LabColors.teal.withValues(alpha: .08),
          blurRadius: 16,
          spreadRadius: 2,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: LabColors.teal.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: LabColors.teal,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _text(
                      'المساعد الهندسي الذكي (BEAM AI)',
                      'BEAM AI Smart Engineering Assistant',
                    ),
                    style: TextStyle(
                      color: LabColors.teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _text(
                      'ارفع صورة سؤال، مخطط، أو فحص موقعي واحصل على تحليل فوري وفق ACI 318M وIQS',
                      'Upload a question image, drawing, or test and get instant analysis per ACI 318M & IQS',
                    ),
                    style: TextStyle(
                      fontSize: MediaQuery.sizeOf(context).width < 650 ? 13 : 15,
                      fontWeight: FontWeight.w900,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _text(
            'حلول منهجية خطوة بخطوة لقراءة المخططات ورسومات المسائل والتقارير الموقعية، بالإضافة إلى أزرار أمثلة تحليليّة جاهزة للتجربة الفورية (Demo Presets).',
            'Step-by-step solutions for drawings, problems, and test reports, plus ready-to-run Demo Presets.',
          ),
          style: TextStyle(color: LabColors.muted, fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => widget.onSelectTool(30),
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(
                _text(
                  'دخول BEAM AI واعرض الأمثلة الجاهزة',
                  'Enter BEAM AI & View Presets',
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: LabColors.teal,
                foregroundColor: Colors.black,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => widget.onSelectTool(30),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: Text(
                _text('جرّب مثالاً تحليلياً جاهزاً', 'Try Demo Preset'),
              ),
            ),
            _badge('DeepSeek Vision · ACI 318M · IQS'),
          ],
        ),
      ],
    ),
  );

  Widget _searchField() => TextField(
    key: const ValueKey('dashboard-global-search'),
    controller: _searchController,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search_rounded),
      hintText: _text(
        'ابحث عن أداة أو مواصفة أو معادلة…',
        'Search tools, standards, or equations…',
      ),
      suffixIcon: _searchController.text.isEmpty
          ? null
          : IconButton(
              tooltip: _text('مسح البحث', 'Clear search'),
              onPressed: _searchController.clear,
              icon: const Icon(Icons.close_rounded),
            ),
    ),
  );

  Widget _stageFilters() {
    const stages = [0, 1, 2, 3, 4, 5];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final stage in stages)
          ChoiceChip(
            key: ValueKey('dashboard-stage-$stage'),
            selected: widget.selectedStage == stage,
            onSelected: (_) => widget.onStageChanged(stage),
            avatar: stage == 5
                ? const Icon(Icons.engineering_rounded, size: 16)
                : null,
            label: Text(switch (stage) {
              0 => _text('كل الأدوات', 'All tools'),
              1 => _text('المرحلة الأولى', 'Stage 1'),
              2 => _text('المرحلة الثانية', 'Stage 2'),
              3 => _text('المرحلة الثالثة', 'Stage 3'),
              4 => _text('المرحلة الرابعة', 'Stage 4'),
              _ => _text('المهندس الميداني', 'Field engineer'),
            }),
          ),
      ],
    );
  }

  void _openCategorySubTools(
    _DashboardCategory category,
    List<EngineeringTool> items,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LabColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(category.icon, color: LabColors.teal),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.isArabic ? category.ar : category.en,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(modalContext),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                Text(
                  _text(
                    'لا توجد أدوات متاحة في هذه المرحلة.',
                    'No tools available for this stage.',
                  ),
                  style: TextStyle(color: LabColors.muted),
                )
              else
                for (final tool in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(modalContext);
                        widget.onSelectTool(tool.id);
                      },
                      borderRadius: BorderRadius.circular(13),
                      child: IgnorePointer(
                        child: _toolTile(tool),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryCard(_DashboardCategory category) {
    final items = engineeringTools
        .where(
          (tool) =>
              category.toolIds.contains(tool.id) &&
              tool.availableAt(widget.selectedStage),
        )
        .toList(growable: false);
    final primaryToolAvailable =
        category.primaryToolId != null &&
        items.any((tool) => tool.id == category.primaryToolId);
    final primaryId = primaryToolAvailable ? category.primaryToolId : null;
    return Material(
      color: LabColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: primaryId != null
            ? () => widget.onSelectTool(primaryId)
            : () => _openCategorySubTools(category, items),
        child: Container(
          constraints: const BoxConstraints(minHeight: 128),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LabColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(category.icon, color: LabColors.teal, size: 22),
                  const Spacer(),
                  _badge('${items.length} ${_text('أدوات', 'tools')}'),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.isArabic ? category.ar : category.en,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                widget.isArabic
                    ? category.descriptionAr
                    : category.descriptionEn,
                maxLines: MediaQuery.sizeOf(context).width < 360 ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: LabColors.muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolDirectory(List<EngineeringTool> tools) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              _text('الأدوات الهندسية', 'Engineering Tools'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          _badge('${tools.length} ${_text('أداة', 'tools')}'),
        ],
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 9,
        runSpacing: 9,
        children: [
          for (final tool in tools)
            SizedBox(
              width: MediaQuery.sizeOf(context).width < 650
                  ? double.infinity
                  : 270,
              child: _toolTile(tool),
            ),
        ],
      ),
    ],
  );

  Widget _searchResults(List<EngineeringTool> results) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _text(
          'نتائج البحث (${results.length})',
          'Search results (${results.length})',
        ),
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      if (results.isEmpty)
        Text(
          _text('لا توجد نتائج مطابقة.', 'No matching results.'),
          style: TextStyle(color: LabColors.muted),
        )
      else
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final tool in results)
              SizedBox(
                width: MediaQuery.sizeOf(context).width < 650
                    ? double.infinity
                    : 300,
                child: _toolTile(tool),
              ),
          ],
        ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: widget.onShowStandards,
        icon: const Icon(Icons.menu_book_rounded),
        label: Text(_text('عرض المراجع المعتمدة', 'Browse standards')),
      ),
    ],
  );

  Widget _toolTile(EngineeringTool tool) => Material(
    color: LabColors.surface,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      onTap: () => widget.onSelectTool(tool.id),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: LabColors.border),
        ),
        child: Row(
          children: [
            Icon(tool.icon, color: LabColors.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isArabic ? tool.ar : tool.en,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.isArabic ? tool.descriptionAr : tool.descriptionEn,
                    maxLines: MediaQuery.sizeOf(context).width < 360 ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: LabColors.muted, fontSize: 10),
                  ),
                  const SizedBox(height: 5),
                  _badge(_toolBadge(tool.id)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.arrow_forward_rounded, size: 16, color: LabColors.muted),
          ],
        ),
      ),
    ),
  );

  String _toolBadge(int id) => switch (id) {
    30 => 'DeepSeek AI · Vision',
    31 => 'IQS · Heritage · Arch',
    6 || 27 => 'ACI 318M · IQS · SI',
    25 => 'IQD · CSV · PDF',
    0 || 2 || 4 || 7 || 14 || 19 || 20 => 'SI · kN · m · MPa',
    1 || 23 => 'DXF · PDF',
    3 || 12 || 18 => 'IQS · ASTM',
    10 => 'PDF · Practice',
    _ => 'SI · PDF',
  };

  Widget _savedProjects() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _text('مشاريعي والحسابات الأخيرة', 'My Projects & Recent Calculations'),
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(
        _text(
          'تُحفظ المشاريع على هذا الجهاز فقط، دون الحاجة إلى حساب.',
          'Projects are stored on this device; no account is required.',
        ),
        style: TextStyle(color: LabColors.muted, fontSize: 11),
      ),
      const SizedBox(height: 10),
      FutureBuilder<List<SavedProject>>(
        future: _projects,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(
              _text(
                'تعذر تحميل المشاريع المحفوظة: ${snapshot.error}',
                'Could not load saved projects: ${snapshot.error}',
              ),
              style: TextStyle(color: LabColors.red),
            );
          }
          if (!snapshot.hasData) {
            return const LinearProgressIndicator();
          }
          final projects = snapshot.data!;
          if (projects.isEmpty) {
            return LabCard(
              child: Row(
                children: [
                  Icon(Icons.folder_open_rounded, color: LabColors.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _text(
                        'ستظهر مشاريعك هنا بعد اختيار «حفظ في مشاريعي» من أي أداة.',
                        'Saved work will appear here after choosing “Save to My Projects” in a tool.',
                      ),
                      style: TextStyle(color: LabColors.muted),
                    ),
                  ),
                ],
              ),
            );
          }
          return Column(
            children: [
              for (final project in projects.take(8))
                Card(
                  margin: const EdgeInsets.only(bottom: 7),
                  child: ListTile(
                    leading: Icon(
                      _toolForSavedProject(project.tool)?.icon ??
                          Icons.folder_rounded,
                      color: LabColors.teal,
                    ),
                    title: Text(project.name),
                    subtitle: Text(
                      '${_toolName(project.tool)} · ${project.savedAt.toLocal().toString().substring(0, 16)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => widget.onOpenProject(project),
                    trailing: IconButton(
                      tooltip: _text('حذف المشروع', 'Delete project'),
                      onPressed: () async {
                        await deleteLocalProject(project.id);
                        if (mounted) {
                          setState(() => _projects = loadLocalProjects());
                        }
                      },
                      icon: Icon(Icons.delete_outline, color: LabColors.muted),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );

  EngineeringTool? _toolForSavedProject(String tool) {
    final id = switch (tool) {
      'beam_solver' => 0,
      'aci_design' => 6,
      'survey_soil' => 24,
      'construction_materials' => 3,
      'site_reports' => 26,
      _ => -1,
    };
    for (final item in engineeringTools) {
      if (item.id == id) return item;
    }
    return null;
  }

  String _toolName(String key) {
    final tool = _toolForSavedProject(key);
    return tool == null ? key : (widget.isArabic ? tool.ar : tool.en);
  }

  Widget _standardsPanel() => LabCard(
    child: Row(
      children: [
        Icon(Icons.verified_rounded, color: LabColors.amber, size: 25),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _text(
                  'مراجع ومعايير هندسية',
                  'Engineering Standards & References',
                ),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                'IQS No. 5 · IQS No. 25 · IQS No. 45 · ACI 318M · ACI 305R · ASTM',
                style: TextStyle(color: LabColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: _text('عرض التفاصيل', 'View details'),
          onPressed: widget.onShowStandards,
          icon: const Icon(Icons.open_in_new_rounded),
        ),
      ],
    ),
  );

  Widget _footer() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      children: [
        Text(
          'BEAM CIVIL LAB · SI Metric · Free for everyone',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
        Wrap(
          spacing: 2,
          children: [
            TextButton(
              onPressed: () => widget.onStageChanged(0),
              child: Text(_text('مساحات العمل', 'Workspaces')),
            ),
            TextButton(
              onPressed: () => widget.onSelectTool(0),
              child: Text(_text('الأدوات', 'Tools')),
            ),
            TextButton(
              onPressed: widget.onShowStandards,
              child: Text(_text('المراجع', 'References')),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _badge(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: LabColors.teal.withValues(alpha: .09),
      border: Border.all(color: LabColors.teal.withValues(alpha: .2)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: LabColors.teal,
        fontSize: 9,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
